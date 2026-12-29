-- LIMPIEZA. Las tablas *_fuente se cargan tal como llegan.
DROP VIEW IF EXISTS v_empleados;
CREATE VIEW v_empleados AS
SELECT DISTINCT ID_Empleado, TRIM(Nombre) AS Nombre, TRIM(Apellido) AS Apellido, Documento, TRIM(Cargo) AS Cargo, TRIM(Area) AS Area,
       TRIM(Ciudad) AS Ciudad, Fecha_Ingreso, TRIM(Jefe) AS Jefe, TRIM(Tipo_Contrato) AS Tipo_Contrato, TRIM(Estado) AS Estado, Fecha_Retiro,
       CASE WHEN TRIM(Estado) = 'Activo' THEN 'Si' ELSE 'No' END AS Evaluado
FROM empleados_fuente;

-- Un curso puede venir escrito de varias formas: se unifica antes de cruzar.
-- Luego se conserva la certificación más reciente por persona y curso.
DROP VIEW IF EXISTS v_certificaciones;
CREATE VIEW v_certificaciones AS
SELECT ID_Empleado, Curso, MAX(Fecha_Certificacion) AS Fecha_Certificacion
FROM (SELECT ID_Empleado, Fecha_Certificacion,
             CASE WHEN LOWER(REPLACE(Curso, ' ', '')) IN ('pbi', 'powerbi') THEN 'Power BI' ELSE TRIM(Curso) END AS Curso
      FROM certificaciones_fuente)
GROUP BY ID_Empleado, Curso;
