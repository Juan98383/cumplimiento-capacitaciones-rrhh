-- INDICADORES (solo empleados activos)

-- @consulta resumen
SELECT COUNT(DISTINCT ID_Empleado) AS empleados, COUNT(*) AS requeridos, SUM(Vigente_Flag) AS vigentes, SUM(Vencido_Flag) AS vencidos,
       SUM(Faltante_Flag) AS faltantes, ROUND(100.0 * SUM(Vigente_Flag) / COUNT(*), 1) AS cumplimiento_pct
FROM v_consolidado WHERE Evaluado = 'Si';

-- @consulta por_cargo
SELECT Cargo, COUNT(*) AS requeridos, SUM(Vencido_Flag) AS vencidos, SUM(Faltante_Flag) AS faltantes,
       ROUND(100.0 * SUM(Vigente_Flag) / COUNT(*), 1) AS cumplimiento_pct
FROM v_consolidado WHERE Evaluado = 'Si' GROUP BY Cargo ORDER BY cumplimiento_pct;

-- @consulta por_curso
-- La criticidad de un curso cambia según el cargo; por eso no se agrupa por ella aquí.
-- La última columna dice qué parte de todos los pendientes explica cada curso (función de ventana).
SELECT Curso, COUNT(*) AS requeridos, SUM(Vencido_Flag + Faltante_Flag) AS pendientes,
       ROUND(100.0 * SUM(Vigente_Flag) / COUNT(*), 1) AS cumplimiento_pct,
       ROUND(100.0 * SUM(Vencido_Flag + Faltante_Flag) / SUM(SUM(Vencido_Flag + Faltante_Flag)) OVER (), 1) AS peso_pendientes_pct
FROM v_consolidado WHERE Evaluado = 'Si' GROUP BY Curso ORDER BY pendientes DESC;

-- @consulta por_area
SELECT Gerencia, Area, COUNT(*) AS requeridos, ROUND(100.0 * SUM(Vigente_Flag) / COUNT(*), 1) AS cumplimiento_pct
FROM v_consolidado WHERE Evaluado = 'Si' GROUP BY Gerencia, Area ORDER BY cumplimiento_pct;

-- @consulta por_ciudad
SELECT Ciudad, COUNT(*) AS requeridos, ROUND(100.0 * SUM(Vigente_Flag) / COUNT(*), 1) AS cumplimiento_pct
FROM v_consolidado WHERE Evaluado = 'Si' GROUP BY Ciudad ORDER BY cumplimiento_pct;

-- @consulta por_criticidad
SELECT Criticidad, COUNT(*) AS requeridos, SUM(Vencido_Flag) AS vencidos, SUM(Faltante_Flag) AS faltantes,
       ROUND(100.0 * SUM(Vigente_Flag) / COUNT(*), 1) AS cumplimiento_pct
FROM v_consolidado WHERE Evaluado = 'Si' GROUP BY Criticidad ORDER BY cumplimiento_pct;

-- @consulta proximos_90_dias
-- Lo que hoy está vigente y vence en los siguientes 90 días: permite actuar antes.
SELECT Curso, COUNT(*) AS vencen_90_dias
FROM v_consolidado CROSS JOIN parametros
WHERE Evaluado = 'Si' AND Estado_Curso = 'Vigente' AND Fecha_Vencimiento <= date(fecha_corte, '+90 days')
GROUP BY Curso ORDER BY vencen_90_dias DESC;

-- @consulta personas_en_riesgo
-- Personas con dos o más cursos de criticidad alta pendientes.
SELECT ID_Empleado, Cargo, Area, Ciudad, Jefe, SUM(Vencido_Flag + Faltante_Flag) AS criticos_pendientes
FROM v_consolidado WHERE Evaluado = 'Si' AND Criticidad = 'Alta'
GROUP BY ID_Empleado, Cargo, Area, Ciudad, Jefe HAVING criticos_pendientes >= 2
ORDER BY criticos_pendientes DESC, ID_Empleado;
