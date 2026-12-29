# Diccionario del consolidado

Una fila = un curso obligatorio de una persona.

| Campo | Significado |
|---|---|
| ID_Empleado, Nombre, Apellido, Documento | Identificación ficticia |
| Cargo, Area, Gerencia, Ciudad, Jefe | Ubicación en la organización |
| Fecha_Ingreso, Tipo_Contrato, Estado, Fecha_Retiro | Datos del contrato |
| Evaluado | "Si" cuando la persona está activa; el tablero filtra por este valor |
| Curso, Categoria, Criticidad | Curso exigido por el cargo |
| Vigencia_Meses | Meses que dura la certificación |
| Fecha_Certificacion | Certificación más reciente; vacía si no existe |
| Fecha_Vencimiento | Certificación más vigencia |
| Estado_Curso | Vigente, Vencido o No Certificado |
| Vigente_Flag, Vencido_Flag, Faltante_Flag | 1 o 0, para sumar en Power BI |
