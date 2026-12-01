# Matrícula y Tesorería - IESTP Argentina

Solución académica C# / .NET Framework 4.8: Web Forms por capas y panel MVC 5.3.
Mantiene ADO.NET y GridView, Repeater, DataList y Wizard de las semanas 6 y 7.

## Ejecutar desde Visual Studio

1. Extraer la carpeta. Instalar la carga ASP.NET y web, IIS Express y el targeting pack .NET Framework 4.8.
2. En SSMS conectar a `(localdb)\MSSQLLocalDB` y ejecutar **todo** `BaseDeDatos/Instalar.sql`.
3. Si se usa otra instancia, copiar su nombre exacto en `Data Source` de `Argentina.PresentacionWeb/Web.config`.
4. Abrir `Argentina.WebForms.sln`. Proyecto de inicio: Argentina.PresentacionWeb. Debug, IIS Express, F5.
5. Iniciar con `admin` y `Argentina2026!`; cambiar contraseña. La base nueva es **ArgentinaAcademico**.

No ejecutar los scripts antiguos 01/02/04. Esta instalación no migra ni borra ArgentinaWebForms.
El ZIP incluye dependencias MVC. Desde un clon de Git, restaurar paquetes NuGet en Visual Studio (requiere Internet).

## Roles

Alumno: sus solicitudes. Tesorería: pagos. Secretaría: matrícula y fotos.
Dirección: becas, plazos y supervisión. Administración: reportes sin archivos personales.
Soporte: incidencias. Administrador: cuentas, importación, claves, calendario y periodo.
OTIS se integra en Administrador.

Usuarios de práctica: admin, tesoreria, secretaria, direccion, administracion, soporte,
alumno, regular, valeria, diego, camila, mateo, fernanda y gabriel. Todos son ficticios.
Clave inicial: Argentina2026!; cambio obligatorio para cada cuenta.

## Alcance y comprobaciones

El panel `/Panel` es MVC; los trámites ASPX son Web Forms y comparten negocio/ADO.NET.
No hay pagos en línea, Google login, carga automática a Drive ni envío externo por correo/WhatsApp.
Las fotos están en SQL Server y Secretaría las consulta/exporta. Las alertas se actualizan al consultar seguimiento.

Código C# compilado, eventos ASPX y vista MVC comprobados, sintaxis SQL analizada.
Falta validar la ejecución completa en Windows con SQL Server e IIS Express. No se promete compatibilidad sin requisitos previos.
`Verificar_Flujo.sql` es una prueba opcional para SSMS, no un parche; revierte los datos que crea.

Leer `../Documentacion/Guia_Entrega.pdf` para instalación, arquitectura, roles, límites y pruebas de aceptación.
Los planes de estudio y vacantes incluidos son ilustrativos. Confirmarlos antes de un uso real.

## Repositorio

Crear el repositorio desde Git > Crear repositorio de Git en Visual Studio y revisar los archivos antes de Push.
No subir bases, respaldos, documentos personales ni Accesos_temporales.csv. Cada equipo tiene su propia base.
