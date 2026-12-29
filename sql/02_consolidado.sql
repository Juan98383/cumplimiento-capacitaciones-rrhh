-- CONSOLIDADO: una fila por cada curso obligatorio de cada persona, según su cargo.
-- LEFT JOIN con certificaciones: si no hay registro la fila se conserva, y así aparece lo que falta.
DROP VIEW IF EXISTS v_consolidado;
CREATE VIEW v_consolidado AS
WITH base AS (
  SELECT e.*, s.Gerencia, c.Curso, c.Categoria, c.Vigencia_Meses, c.Criticidad, t.Fecha_Certificacion,
         date(t.Fecha_Certificacion, '+' || c.Vigencia_Meses || ' months') AS vence
  FROM v_empleados e
  JOIN cursos_fuente c            ON c.Cargo = e.Cargo
  LEFT JOIN estructura_fuente s   ON s.Area = e.Area
  LEFT JOIN v_certificaciones t   ON t.ID_Empleado = e.ID_Empleado AND t.Curso = c.Curso),
fechas AS (
  -- Un 29 de febrero + 12 meses debe vencer el 28, no el 1 de marzo (igual que Date.AddMonths en Power Query).
  SELECT *, CASE WHEN strftime('%d', vence) <> strftime('%d', Fecha_Certificacion)
                 THEN date(vence, 'start of month', '-1 day') ELSE vence END AS Fecha_Vencimiento
  FROM base),
estados AS (
  SELECT f.*, CASE WHEN Fecha_Certificacion IS NULL THEN 'No Certificado'
                   WHEN Fecha_Vencimiento >= p.fecha_corte THEN 'Vigente' ELSE 'Vencido' END AS Estado_Curso
  FROM fechas f CROSS JOIN parametros p)
SELECT ID_Empleado, Nombre, Apellido, Documento, Cargo, Area, Ciudad, Fecha_Ingreso, Jefe, Tipo_Contrato, Estado, Fecha_Retiro, Evaluado,
       Gerencia, Curso, Categoria, Vigencia_Meses, Criticidad, Fecha_Certificacion, Fecha_Vencimiento, Estado_Curso,
       (Estado_Curso = 'Vigente') AS Vigente_Flag, (Estado_Curso = 'Vencido') AS Vencido_Flag, (Estado_Curso = 'No Certificado') AS Faltante_Flag
FROM estados;
