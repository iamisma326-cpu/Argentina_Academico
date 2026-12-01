# Matrícula y Tesorería — sesiones 6 a 11

Abre **LEEME_PRIMERO.html**: instrucciones gráficas para Visual Studio 2026 Insiders y SSMS. No requiere CMD ni BAT.

Solución existente adaptada: Web Forms ASPX + C# 7.3, .NET Framework 4.8, cuatro capas ADO.NET, panel MVC 5.3, Enterprise Library 6, LINQ to SQL, Forms Authentication y controles Login.

- Solución: Proyecto/Argentina.WebForms.sln. Proyecto de inicio: Argentina.PresentacionWeb. Ejecutar: IIS Express / F5.
- BD existente ArgentinaAcademico: copia de seguridad y Actualizar_Sesiones_08_11.sql en SSMS.
- BD nueva: Instalar.sql (ya incluye todo). No borres tu BD actual.
- Cuenta nueva de demostración: admin / Argentina2026!; cambio obligatorio. Una actualización conserva tu contraseña.
- Guía actual: Documentacion/Guia_Sesiones_06_11.html. Informes anteriores en Documentacion/Historico.
- Compilación de cuatro proyectos y precompilación ASPX correctas; sintaxis SQL y DBML comprobadas. SQL Server real, navegación autenticada y SMTP externo pendientes de prueba en tu instancia.
- Correo en modo Archivo por defecto: genera .eml privados. SMTP requiere configuración manual.
- Alcance: Matrícula y Tesorería con roles de apoyo. Sin pagos en línea ni nuevas integraciones WhatsApp/Drive/Google.

Las bibliotecas NuGet se incluyen para facilitar la ejecución. Mantén secretos SMTP, bases de datos, documentos de alumnos y archivos .eml fuera de cualquier repositorio público.
