// Versión original del ejercicio, construida en Excel con Power Query.
// Lee las tablas del propio libro. La misma lógica está en SQL en la carpeta sql/.

section Section1;

shared Empleados = let
    Origen = Excel.CurrentWorkbook(){[Name="Empleados"]}[Content],
    #"Tipo cambiado" = Table.TransformColumnTypes(Origen,{{"ID_Empleado", Int64.Type}, {"Nombre", type text}, {"Apellido", type text}, {"Documento", Int64.Type}, {"Cargo", type text}, {"Area", type text}, {"Ciudad", type text}, {"Fecha_Ingreso", type datetime}, {"Jefe", type text}, {"Tipo_Contrato", type text}, {"Estado", type text}, {"Fecha_Retiro", type datetime}}),
    #"Duplicados quitados" = Table.Distinct(#"Tipo cambiado", {"ID_Empleado"}),
    #"Tipo cambiado1" = Table.TransformColumnTypes(#"Duplicados quitados",{{"ID_Empleado", Int64.Type}}),
    #"Texto recortado" = Table.TransformColumns(#"Tipo cambiado1",{{"Nombre", Text.Trim, type text}, {"Apellido", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra" = Table.TransformColumns(#"Texto recortado",{{"Nombre", Text.Proper, type text}, {"Apellido", Text.Proper, type text}}),
    #"Texto recortado1" = Table.TransformColumns(#"Poner En Mayúsculas Cada Palabra",{{"Cargo", Text.Trim, type text}, {"Area", Text.Trim, type text}, {"Ciudad", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra1" = Table.TransformColumns(#"Texto recortado1",{{"Cargo", Text.Proper, type text}, {"Area", Text.Proper, type text}, {"Ciudad", Text.Proper, type text}}),
    #"Tipo cambiado2" = Table.TransformColumnTypes(#"Poner En Mayúsculas Cada Palabra1",{{"Fecha_Ingreso", type date}}),
    #"Texto recortado2" = Table.TransformColumns(#"Tipo cambiado2",{{"Jefe", Text.Trim, type text}, {"Tipo_Contrato", Text.Trim, type text}, {"Estado", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra2" = Table.TransformColumns(#"Texto recortado2",{{"Jefe", Text.Proper, type text}, {"Tipo_Contrato", Text.Proper, type text}, {"Estado", Text.Proper, type text}}),
    #"Tipo cambiado3" = Table.TransformColumnTypes(#"Poner En Mayúsculas Cada Palabra2",{{"Fecha_Retiro", type date}})
in
    #"Tipo cambiado3";

shared Cursos = let
    Origen = Excel.CurrentWorkbook(){[Name="Cursos"]}[Content],
    #"Tipo cambiado" = Table.TransformColumnTypes(Origen,{{"Cargo", type text}, {"Curso", type text}, {"Categoria", type text}, {"Vigencia_Meses", Int64.Type}, {"Criticidad", type text}}),
    #"Texto recortado" = Table.TransformColumns(#"Tipo cambiado",{{"Cargo", Text.Trim, type text}}),
    #"Texto recortado1" = Table.TransformColumns(#"Texto recortado",{{"Cargo", Text.Trim, type text}, {"Curso", Text.Trim, type text}, {"Categoria", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra" = Table.TransformColumns(#"Texto recortado1",{{"Cargo", Text.Proper, type text}, {"Curso", Text.Proper, type text}, {"Categoria", Text.Proper, type text}}),
    #"Texto recortado2" = Table.TransformColumns(#"Poner En Mayúsculas Cada Palabra",{{"Criticidad", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra1" = Table.TransformColumns(#"Texto recortado2",{{"Criticidad", Text.Proper, type text}})
in
    #"Poner En Mayúsculas Cada Palabra1";

shared Estructura = let
    Origen = Excel.CurrentWorkbook(){[Name="Estructura"]}[Content],
    #"Tipo cambiado" = Table.TransformColumnTypes(Origen,{{"Area", type text}, {"Gerencia", type text}}),
    #"Texto recortado" = Table.TransformColumns(#"Tipo cambiado",{{"Area", Text.Trim, type text}, {"Gerencia", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra" = Table.TransformColumns(#"Texto recortado",{{"Area", Text.Proper, type text}, {"Gerencia", Text.Proper, type text}})
in
    #"Poner En Mayúsculas Cada Palabra";

shared Certificaciones = let
    Origen = Excel.CurrentWorkbook(){[Name="Certificaciones"]}[Content],
    #"Tipo cambiado" = Table.TransformColumnTypes(Origen,{{"ID_Empleado", Int64.Type}, {"Curso", type text}, {"Fecha_Certificacion", type datetime}, {"Proveedor", type text}, {"Ciudad_Capacitacion", type text}}),
    #"Texto recortado" = Table.TransformColumns(#"Tipo cambiado",{{"Curso", Text.Trim, type text}}),
    #"Poner En Mayúsculas Cada Palabra" = Table.TransformColumns(#"Texto recortado",{{"Curso", Text.Proper, type text}}),
    #"Valor reemplazado" = Table.ReplaceValue(#"Poner En Mayúsculas Cada Palabra","Pbi","Power Bi",Replacer.ReplaceText,{"Curso"}),
    #"Valor reemplazado1" = Table.ReplaceValue(#"Valor reemplazado","Powerbi","Power Bi",Replacer.ReplaceText,{"Curso"}),
    #"Tipo cambiado1" = Table.TransformColumnTypes(#"Valor reemplazado1",{{"Fecha_Certificacion", type date}}),
    #"Texto recortado1" = Table.TransformColumns(#"Tipo cambiado1",{{"Proveedor", Text.Trim, type text}, {"Ciudad_Capacitacion", Text.Trim, type text}}),
    #"Filas agrupadas" = Table.Group(#"Texto recortado1", {"ID_Empleado", "Curso"}, {{"Fecha_Certificacion", each List.Max([Fecha_Certificacion]), type nullable date}})
in
    #"Filas agrupadas";

shared Consolidado = let
    Origen = Empleados,
    #"Columna condicional agregada" = Table.AddColumn(Origen, "Evaluado", each if [Estado] = "Activo" then "Si" else "No"),
    #"Consultas combinadas" = Table.NestedJoin(#"Columna condicional agregada", {"Area"}, Estructura, {"Area"}, "Estructura", JoinKind.LeftOuter),
    #"Tipo cambiado" = Table.TransformColumnTypes(#"Consultas combinadas",{{"Evaluado", type text}}),
    #"Se expandió Estructura" = Table.ExpandTableColumn(#"Tipo cambiado", "Estructura", {"Gerencia"}, {"Estructura.Gerencia"}),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Se expandió Estructura",{{"Estructura.Gerencia", "Gerencia"}}),
    #"Consultas combinadas1" = Table.NestedJoin(#"Columnas con nombre cambiado", {"Cargo"}, Cursos, {"Cargo"}, "Cursos", JoinKind.Inner),
    #"Se expandió Cursos" = Table.ExpandTableColumn(#"Consultas combinadas1", "Cursos", {"Curso", "Categoria", "Vigencia_Meses", "Criticidad"}, {"Cursos.Curso", "Cursos.Categoria", "Cursos.Vigencia_Meses", "Cursos.Criticidad"}),
    #"Columnas con nombre cambiado1" = Table.RenameColumns(#"Se expandió Cursos",{{"Cursos.Curso", "Curso"}, {"Cursos.Categoria", "Categoria"}, {"Cursos.Vigencia_Meses", "Vigencia_Meses"}, {"Cursos.Criticidad", "Criticidad"}}),
    #"Consultas combinadas2" = Table.NestedJoin(#"Columnas con nombre cambiado1", {"ID_Empleado", "Curso"}, Certificaciones, {"ID_Empleado", "Curso"}, "Certificaciones", JoinKind.LeftOuter),
    #"Se expandió Certificaciones" = Table.ExpandTableColumn(#"Consultas combinadas2", "Certificaciones", {"Curso", "Fecha_Certificacion"}, {"Certificaciones.Curso", "Certificaciones.Fecha_Certificacion"}),
    #"Columnas quitadas" = Table.RemoveColumns(#"Se expandió Certificaciones",{"Certificaciones.Curso"}),
    #"Columnas con nombre cambiado2" = Table.RenameColumns(#"Columnas quitadas",{{"Certificaciones.Fecha_Certificacion", "Fecha_Certificacion"}}),
    #"Personalizada agregada" = Table.AddColumn(#"Columnas con nombre cambiado2", "Fecha_Vencimiento", each if [Fecha_Certificacion] = null then null else Date.AddMonths([Fecha_Certificacion], [Vigencia_Meses])),
    #"Tipo cambiado1" = Table.TransformColumnTypes(#"Personalizada agregada",{{"Fecha_Vencimiento", type date}}),
    #"Personalizada agregada1" = Table.AddColumn(#"Tipo cambiado1", "Estado_Curso", each if [Fecha_Certificacion] = null then "No Certificado" else if [Fecha_Vencimiento] >= FechaCorte then "Vigente" else "Vencido"),
    #"Tipo cambiado2" = Table.TransformColumnTypes(#"Personalizada agregada1",{{"Estado_Curso", type text}}),
    #"Personalizada agregada2" = Table.AddColumn(#"Tipo cambiado2", "Vigente_Flag", each if [Estado_Curso] = "Vigente" then 1 else 0),
    #"Personalizada agregada3" = Table.AddColumn(#"Personalizada agregada2", "Vencido_Flag", each if [Estado_Curso] = "Vencido" then 1 else 0),
    #"Personalizada agregada4" = Table.AddColumn(#"Personalizada agregada3", "Faltante_Flag", each if [Estado_Curso] = "No Certificado" then 1 else 0),
    #"Valor reemplazado" = Table.ReplaceValue(#"Personalizada agregada4","Hseq","HSEQ",Replacer.ReplaceText,{"Area"}),
    #"Valor reemplazado1" = Table.ReplaceValue(#"Valor reemplazado","Rrhh","RRHH",Replacer.ReplaceText,{"Area"}),
    #"Valor reemplazado2" = Table.ReplaceValue(#"Valor reemplazado1","Ti","TI",Replacer.ReplaceValue,{"Area"}),
    #"Valor reemplazado3" = Table.ReplaceValue(#"Valor reemplazado2","Uso De Epp","Uso de EPP",Replacer.ReplaceValue,{"Area"}),
    #"Valor reemplazado4" = Table.ReplaceValue(#"Valor reemplazado3","Profesional Rrhh","Profesional RRHH",Replacer.ReplaceText,{"Cargo"}),
    #"Valor reemplazado5" = Table.ReplaceValue(#"Valor reemplazado4","Uso De Epp","Uso de EPP",Replacer.ReplaceText,{"Curso"}),
    #"Filas ordenadas" = Table.Sort(#"Valor reemplazado5",{{"ID_Empleado", Order.Ascending}, {"Curso", Order.Ascending}}),
    #"Valor reemplazado6" = Table.ReplaceValue(#"Filas ordenadas","Sap Básico","SAP Básico",Replacer.ReplaceText,{"Curso"}),
    #"Tipo cambiado3" = Table.TransformColumnTypes(#"Valor reemplazado6",{{"Vigente_Flag", Int64.Type}, {"Vencido_Flag", Int64.Type}, {"Faltante_Flag", Int64.Type}})
in
    #"Tipo cambiado3";

shared FechaCorte = #date(2026, 9, 29) meta [IsParameterQuery=true, Type="Date", IsParameterQueryRequired=true];