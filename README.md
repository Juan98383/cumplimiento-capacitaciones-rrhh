# Cumplimiento de capacitaciones obligatorias | People Analytics

**Power BI · Power Query · Excel · SQL · Python**

¿Qué empleados no tienen al día sus cursos obligatorios, qué riesgo implica y por dónde conviene empezar?

![Tablero de cumplimiento en Power BI](powerbi/tablero.png)

> Datos ficticios de un ejercicio técnico. Los hallazgos muestran el método de análisis; no describen una empresa real.

## Hallazgos (corte: 29 de septiembre de 2026)

| Empleados activos | Cursos requeridos | Vigentes | Vencidos | Sin certificar | Cumplimiento |
|---:|---:|---:|---:|---:|---:|
| 703 | 4.921 | 1.502 | 2.642 | 777 | **30,5 %** |

1. **El cumplimiento es bajo en toda la organización.** Solo 2 de 703 empleados tienen todos sus cursos al día.
2. **El problema principal es renovar.** El 53,7 % de los cursos requeridos está vencido; el 15,8 % nunca se certificó.
3. **La diferencia está en el cargo y el curso, no en la ciudad.** Entre ciudades hay 4,5 puntos de diferencia; entre cargos, 15: de Ingeniero (23,0 %) a Técnico (38,0 %).

**Recomendación:** alertar a 90, 60 y 30 días del vencimiento y renovar primero los cursos de criticidad alta. En los 90 días siguientes al corte vencen otros 182 cursos vigentes.

Análisis completo: [docs/analisis_ejecutivo.md](docs/analisis_ejecutivo.md).

## Cómo se resolvió

```text
4 fuentes → limpieza en Power Query → consolidado (1 fila por persona y curso) → tablero en Power BI
                                                   ↑
                                     comprobado con SQL y pandas
```

| Problema en los datos | Tratamiento |
|---|---|
| 40 empleados repetidos | Se conserva un registro por persona |
| Espacios sobrantes y variantes como "PBI" o "PowerBI" | Se unifican los nombres |
| 270 certificaciones repetidas del mismo curso | Se usa la más reciente |
| Cursos sin certificación | Se conservan; son justamente los faltantes |

**Regla de estado:** un curso está vigente si vence en la fecha de corte o después, vencido si venció antes y no certificado si no hay registro.

**Control de calidad:** el consolidado de Power Query se repitió en SQL y en pandas. Las tres versiones coinciden en las 5.600 filas.

## Contenido

| Carpeta | Contenido |
|---|---|
| `powerbi/` | Tablero (`.pbix`), imagen y medidas DAX |
| `powerquery/` | Código M de la limpieza y el consolidado |
| `sql/` | La misma lógica en SQL, más los indicadores |
| `src/` | Carga de datos y comprobación |
| `datos/fuentes/` | Datos ficticios de entrada |
| `docs/` | Análisis ejecutivo y diccionario de datos |

Para repetir la comprobación: `pip install -r requirements.txt` y `python src/construir_base.py`.

## Origen y límites

- El planteamiento y los datos ficticios provienen de una prueba técnica de selección.
- El tablero, Power Query y el análisis son trabajo propio. La comprobación en SQL y Python se desarrolló con asistencia de IA.
- El cumplimiento da el mismo peso a todos los cursos, sin ponderar por criticidad.

## Autor

**Juan David Soto D'Alleman** · Administrador de Empresas, especialista en Ciencia de Datos y Analítica
[LinkedIn](https://www.linkedin.com/in/juan-david-soto-dalleman-56049a171/)
