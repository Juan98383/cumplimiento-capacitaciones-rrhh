"""Carga las fuentes en SQLite, ejecuta el SQL y comprueba el resultado con pandas.

Uso:  python src/construir_base.py            (requiere pandas)
"""
from pathlib import Path
import sqlite3
import pandas as pd

RAIZ = Path(__file__).resolve().parents[1]
FUENTES = RAIZ / "datos" / "fuentes"
FECHA_CORTE = "2026-09-29"


def comprobar(con_sql):
    """Repite el cálculo con pandas, sin usar las vistas SQL, y exige el mismo estado en cada fila."""
    e, c, t = (pd.read_csv(FUENTES / f"{n}.csv") for n in ("empleados", "cursos", "certificaciones"))
    t["Curso"] = t.Curso.str.strip()
    t["Curso"] = t.Curso.where(~t.Curso.str.lower().str.replace(" ", "").isin(["pbi", "powerbi"]), "Power BI")
    t["Fecha_Certificacion"] = pd.to_datetime(t.Fecha_Certificacion)
    t = t.groupby(["ID_Empleado", "Curso"], as_index=False).Fecha_Certificacion.max()
    p = e.drop_duplicates("ID_Empleado").merge(c, on="Cargo").merge(t, on=["ID_Empleado", "Curso"], how="left")
    vence = [f + pd.DateOffset(months=m) if pd.notna(f) else pd.NaT for f, m in zip(p.Fecha_Certificacion, p.Vigencia_Meses)]
    p["esperado"] = ["No Certificado" if pd.isna(v) else "Vigente" if v >= pd.Timestamp(FECHA_CORTE) else "Vencido" for v in vence]
    m = con_sql.merge(p[["ID_Empleado", "Curso", "esperado"]], on=["ID_Empleado", "Curso"], how="outer")
    assert len(m) == len(con_sql) == len(p) and (m.Estado_Curso == m.esperado).all(), "SQL y pandas no coinciden"
    print(f"Comprobación: SQL y pandas coinciden en {len(m):,} filas")


def main():
    base = RAIZ / "datos" / "capacitaciones.db"
    base.unlink(missing_ok=True)
    con = sqlite3.connect(base)
    for n in ("empleados", "cursos", "certificaciones", "estructura"):
        pd.read_csv(FUENTES / f"{n}.csv").to_sql(f"{n}_fuente", con, index=False)
    con.execute("CREATE TABLE parametros (fecha_corte TEXT)")
    con.execute("INSERT INTO parametros VALUES (?)", (FECHA_CORTE,))
    for f in ("01_limpieza.sql", "02_consolidado.sql"):
        con.executescript((RAIZ / "sql" / f).read_text(encoding="utf-8"))
    cons = pd.read_sql("SELECT * FROM v_consolidado ORDER BY ID_Empleado, Curso", con)
    comprobar(cons)
    for bloque in (RAIZ / "sql" / "03_indicadores.sql").read_text(encoding="utf-8").split("-- @consulta ")[1:]:
        nombre, sql = bloque.split("\n", 1)
        r = pd.read_sql(sql, con)
        print(f"\n== {nombre.strip()} ({len(r)} filas)\n{r.head(15).to_string(index=False)}")
    con.commit(); con.close()


if __name__ == "__main__":
    main()
