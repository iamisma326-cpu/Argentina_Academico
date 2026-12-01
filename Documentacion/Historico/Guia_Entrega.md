IESTP Argentina | Edición revisada: 25 de octubre de 2026

Aplicación académica para registrar documentos de pago y gestionar matrículas. Las funciones de cuentas, soporte, dirección y reportes apoyan estos dos módulos.

| Aspecto | Entrega |
| --- | --- |
| Tecnología | C# 7.3, .NET Framework 4.8, ASP.NET Web Forms y un panel ASP.NET MVC 5.3. |
| Datos | SQL Server con ADO.NET y procedimientos almacenados. Base: ArgentinaAcademico. |
| Inicio | Abrir Argentina.WebForms.sln en Visual Studio y ejecutar con IIS Express. Sin CMD. |
| Demostración | 8 alumnos y 6 trabajadores ficticios. Sin solicitudes ni pagos precargados. |
| Verificación | Código C# compilado y sintaxis SQL revisada. La ejecución integral en Windows/SQL Server está pendiente. |

Esta entrega sustituye los scripts de instalación anteriores para una instalación nueva. No migra ni borra ArgentinaWebForms. No ejecutar los antiguos 01/02/04 sobre la base nueva.


---

# 1. Abrir y ejecutar sin consola

## Preparación del equipo

En Visual Studio Installer, comprueba la carga «Desarrollo de ASP.NET y web», IIS Express y el paquete de desarrollo/compatibilidad de .NET Framework 4.8. Para usar la conexión incluida, instala también SQL Server Express LocalDB. SSMS es la herramienta de administración; necesita conectarse a una instancia de SQL Server.

## Instalar la base

1. Extrae el ZIP en una carpeta local. No abras la solución desde dentro del archivo comprimido.

2. En SSMS, conecta con autenticación de Windows al servidor (localdb)\MSSQLLocalDB. Esta es la instancia configurada en la aplicación.

3. Abre Proyecto/BaseDeDatos/Instalar.sql. Ejecuta todo con F5, sin seleccionar fragmentos. Busca «Instalación completada: ArgentinaAcademico» y revisa que no existan mensajes rojos anteriores.

4. Si usas tu instancia habitual, por ejemplo EQUIPO\SQLEXPRESS, instala allí la base y copia exactamente ese nombre en Data Source de Argentina.PresentacionWeb/Web.config. Mantén Initial Catalog=ArgentinaAcademico. La instancia de SSMS y la conexión de la web deben coincidir.

## Abrir la solución

5. Abre Proyecto/Argentina.WebForms.sln. Selecciona Argentina.PresentacionWeb como proyecto de inicio si Visual Studio lo solicita. Elige Debug e IIS Express y pulsa F5.

6. El ZIP incluye las dependencias MVC. Si llegas desde un repositorio, usa el menú de la solución «Restaurar paquetes NuGet»; necesitarás Internet la primera vez. No hay que ejecutar comandos.

7. Inicia con admin y Argentina2026!. Cambia la contraseña cuando se solicite. Repite con la cuenta de cada rol que vayas a demostrar.

No se incluye una conexión con contraseña ni un nombre de equipo particular. Cambiar Data Source en cada equipo, cuando no se usa LocalDB, es una configuración necesaria.


---

# 2. Roles que tienen una función concreta

| Rol | Responsabilidad y límite |
| --- | --- |
| Alumno | Presentar boleta y voucher; corregir observaciones; seleccionar unidades y subir foto tras validar el pago; consultar sus trámites. |
| Tesorería | Cotejar pago y boleta; observar o validar; atender fraccionamientos y pagos TUPA. No confirmar matrículas ni validar fotos. |
| Secretaría | Revisar matrículas pagadas; validar documentos/foto; confirmar o rechazar; consultar galería y exportar fotos validadas. |
| Dirección | Resolver becas asignadas, consultar vencimientos, auditoría y reportes. No suplantar a tesorería ni secretaría. |
| Administración | Consultar estados y reportes agregados por año, carrera y turno; exportar CSV. Sin acceso a vouchers o fotografías. |
| Soporte | Ver incidencias, seleccionar un caso y registrar una solución. El autor consulta la respuesta. Sin acceso a expedientes/documentos. |
| Administrador | Importar alumnos, activar/desactivar cuentas, asignar roles al personal, restablecer claves y configurar calendario/periodo. |

OTIS se integra en Administrador. Administrador gestiona accesos; Administración consulta información administrativa. Son permisos diferentes, no dos nombres para la misma cuenta.

El panel MVC muestra acciones específicas por rol. Los permisos se vuelven a comprobar en la capa de negocio y/o en los procedimientos, no solo ocultando botones.


---

# 3. Matrícula: documentos y estados

La foto se habilita después del pago validado. Se almacena en Archivos, dentro de SQL Server, junto al expediente; no se pierde por cerrar el navegador. Secretaría accede desde el expediente y «Fotografías para carné».

Los formularios se muestran según el estado. Después de una acción correcta se redirige al detalle actualizado o a la bandeja. Corregir la boleta observada por Tesorería mantiene la observación hasta reenviar el voucher, permitiendo completar ambas correcciones. Para Secretaría, guarda todos los documentos corregidos y pulsa «Enviar correcciones a Secretaría».

Secretaría verifica manualmente identidad, nitidez y condiciones de la foto. La aplicación controla extensión, firma y tamaño: foto hasta 2 MB; documentos PDF hasta 5 MB. El ZIP de fotografías solo incluye matrículas confirmadas con foto validada.


---

# 4. Trámites, colas y filtros

Se conserva el catálogo implementado a partir del TUPA proporcionado: 17 conceptos y una segunda cuota interna. No representa todo el TUPA institucional. Los requisitos se adjuntan como un único PDF consolidado y el personal realiza el cotejo.

Fraccionamiento o media beca se solicitan antes de abrir la matrícula. Un beneficio resuelto y pagado se vincula al expediente para evitar cobrar nuevamente la tarifa completa. El fraccionamiento genera una segunda cuota; su vencimiento de demostración es el cierre del periodo.

Las colas se atienden por fecha/hora de entrada y, en empate, por ID. Matrícula y TUPA tienen colas separadas. Filtrar no autoriza saltar solicitudes más antiguas. «Limpiar filtros» muestra todos los años de la cola de matrícula.

| Pantalla | Filtros |
| --- | --- |
| Matrículas del personal | Carrera, turno, ciclo, sección, año opcional, estado y alumno/DNI. Tesorería y Secretaría abren su revisión pendiente. |
| Trámites TUPA | Estado y búsqueda por concepto/solicitante dentro de los permisos del rol. |
| Reporte administrativo | Año, carrera y turno. Agrupación por estado; exportación CSV. |
| Soporte | Abiertas, resueltas o todas. Los usuarios solo consultan sus propias incidencias. |


---

# 5. Calendario, reportes y límites

Las alertas registran vencimientos para Secretaría y Dirección. Se actualizan al consultar el seguimiento y se muestran solo etapas todavía pendientes. El plazo de matrícula de demostración es un día hábil de revisión por oficina. Los trámites usan sus días hábiles o el cronograma configurado.

Administrador registra cronogramas de los conceptos sin plazo fijo y días no laborables con el código FERIADO. Se excluyen sábados y domingos; los feriados oficiales no están precargados. Las becas y otros conceptos por cronograma permanecen bloqueados hasta configurar una fecha vigente.

El reporte muestra cantidades, pagos directos de matrícula validados y saldos de fraccionamiento. Los pagos TUPA están en su propia tabla y no se suman como si fueran pagos directos. No es un cierre contable ni una conciliación bancaria automática.

| Función | Situación real |
| --- | --- |
| Pagos en línea | No existen. Solo presentación de documentos y validación manual. |
| Drive | No hay carga automática. Secretaría puede descargar el ZIP y subirlo manualmente a una carpeta institucional. |
| Correo y WhatsApp | No hay envío implementado. Configurar una cuenta externa por sí solo no lo activará. |
| Ingreso Google | No implementado. El login utiliza cuentas locales y cambio de contraseña obligatorio. |
| Alertas sin usuarios conectados | No hay un servicio en segundo plano incluido. Para ello se necesita un trabajo SQL Agent o un servicio programado. |
| Cambios académicos por TUPA | La resolución documental no modifica automáticamente carrera, turno, notas ni convalidaciones. Su aplicación académica sigue siendo manual. |

Antes de uso institucional: validar TUPA vigente, tarifas, plan de estudios, periodos, vacantes, política de plazos, conservación documental, HTTPS y copias de seguridad. La entrega es un avance académico funcional, no una plataforma certificada de producción.


---

# 6. Datos y cuentas de demostración

Todos los nombres, DNI y cuentas de esta sección son ficticios. No representan alumnos ni trabajadores reales. La contraseña inicial es Argentina2026! y debe cambiarse al ingresar. Volver a ejecutar el instalador no restablece las contraseñas cambiadas.

| Usuario | Rol / perfil |
| --- | --- |
| admin | Administrador |
| tesoreria | Tesorería |
| secretaria | Secretaría |
| direccion | Dirección |
| administracion | Administración |
| soporte | Soporte |
| alumno | Ana Quispe Flores - Sistemas, ciclo 1, diurno |
| regular | Luis Ramos Castillo - Sistemas, ciclo 2, nocturno |
| valeria / diego | Contabilidad - ciclos 1 / 2 |
| camila / mateo | Gestión Administrativa - ciclos 1 / 2 |
| fernanda / gabriel | Computación e Informática - ciclos 5 / 6 |

Hay cuatro carreras, dos turnos y 72 unidades ilustrativas con nombres comprensibles. Computación e Informática no admite nuevos ingresantes. Las vacantes de práctica son 30 por combinación de periodo, carrera, ciclo y turno; la sección organiza la bandeja, pero no tiene cupo independiente.

## Importación de alumnos

Administrador descarga la plantilla, completa DNI, Nombre, Carrera, Ciclo, Seccion, Turno, Ingresante y Correo opcional. Usa CSV UTF-8 separado por punto y coma. Carrera: 1 Sistemas, 2 Contabilidad, 3 Gestión Administrativa, 4 Computación. Ingresante: 1 sí, 0 no.

Se previsualizan hasta 500 filas antes de confirmar. Se rechazan duplicados sin importar parcialmente. El usuario será a + DNI y tendrá una clave temporal individual. Descarga los accesos y entrégalos de forma privada; no subas ese CSV al repositorio. El administrador puede emitir otra clave temporal si se pierde.


---

# 7. Arquitectura y semanas 6 y 7

Esta solución es híbrida. El panel /Panel implementa ASP.NET MVC real: PanelController, PanelModelo y Views/Panel/Index.aspx. Los trámites conservan Web Forms: páginas ASPX, eventos y controles con postback. No se denomina MVC al code-behind de Web Forms.

Argentina.Entidades contiene Usuario, Carrera, Filtro y Archivo, compartidos por las capas. No se utiliza Entity Framework, inyección de dependencias ni un framework adicional de arquitectura.

| Tema | Dónde demostrarlo |
| --- | --- |
| Sesión 6: capas y ADO.NET | Los cuatro proyectos de la solución; Repositorio.cs abre y cierra conexiones con using y utiliza parámetros SQL. |
| Sesión 7: N capas | Presentación llama a negocio; negocio llama al repositorio; el repositorio ejecuta procedimientos. |
| GridView | Bandejas, usuarios, incidencias y reportes. |
| Repeater | Documentos e historial del expediente. |
| DataList | Galería de fotografías en Fotos.aspx. |
| Wizard | Pasos iniciales de matrícula en Solicitud.aspx. |


---

# 8. Explicar el código y compartirlo

## Guion breve para sustentación

1. Inicia como alumno. Explica que el formulario recoge datos, pero no abre conexiones SQL. Un evento llama a AcademicoBLL para comprobar requisitos y permisos.

2. Abre Repositorio.cs. Explica SqlConnection, SqlCommand, CommandType.StoredProcedure y SqlParameter. Los valores se envían como parámetros y las conexiones se cierran con using.

3. Abre ValidarPago en Instalar.sql. Explica la validación del rol, el estado esperado y la transacción. Si la acción falla, no debe quedar una actualización a medias.

4. Abre PanelController, PanelModelo e Index.aspx. Explica controlador, modelo y vista. Luego contrástalo con el evento de un botón Web Forms: son dos formas de presentación que comparten negocio y datos.

5. Muestra el cambio de bandeja: Tesorería valida; el alumno completa matrícula/foto; Secretaría recibe la revisión. La base conserva el historial de responsables y estados.

## Subirlo a GitHub desde Visual Studio

Abre la solución. Usa Git > Crear repositorio de Git, selecciona GitHub y la carpeta de la entrega como ruta local. Revisa los cambios y confirma. Si ya existe un repositorio, abre Git Changes, registra los cambios y usa Push. No necesitas CMD.

Incluye código, solución, paquetes.config, NuGet.Config, Instalar.sql y documentación. .gitignore excluye bin, obj, .vs, bases locales, respaldos, paquetes descargables y accesos temporales. Las dependencias se restauran desde Visual Studio en un clon nuevo.

Cada integrante usa su propia base local y configura Data Source. El repositorio comparte el código y el instalador; no comparte automáticamente los registros guardados en SQL Server. No publiques documentos de alumnos ni contraseñas reales.

Antes de publicar una web real: cambia debug a false, configura HTTPS, usa cuentas individuales y elimina o desactiva las cuentas de práctica. El ZIP está configurado para depuración local con F5.


---

# 9. Verificación y prueba de aceptación

Realizado en esta revisión: compilación de los cuatro proyectos con Roslyn y referencias .NET Framework 4.8; comprobación de enlaces de eventos ASPX y expresiones de la vista MVC; análisis de sintaxis con Microsoft ScriptDom; comprobación de archivos incluidos y referencias relativas.

No realizado aquí: instalación en un motor SQL Server, arranque con IIS Express, precompilación completa ASP.NET ni navegación autenticada de extremo a extremo. La compilación no sustituye estas pruebas. No se garantiza ausencia absoluta de errores en cualquier equipo.

| Paso de prueba en Windows | Resultado esperado |
| --- | --- |
| Instalar.sql completo | Base ArgentinaAcademico creada, sin errores rojos. |
| Verificar_Flujo.sql opcional | Recorre los procedimientos de matrícula y revierte sus datos. Requiere base recién instalada sin solicitudes. |
| F5 y cambio de contraseña | Login y panel del rol correctos; sin petición de habilitar debug. |
| Alumno: boleta y voucher PDF | Se oculta el paso enviado; queda en revisión de Tesorería. |
| Tesorería: validar | Se habilita selección de unidades y foto para el alumno. |
| Secretaría: confirmar | Foto visible; matrícula confirmada; vacante descontada; cargo disponible. |
| Soporte | Un alumno crea incidencia; soporte responde; el alumno ve la respuesta. |
| Administración y Dirección | Reportes y seguimiento accesibles; permisos de modificación limitados al rol. |
| Dos solicitudes pendientes | La más reciente no puede adelantarse a la anterior en la misma cola. |
| Clon nuevo del repositorio | Restaurar NuGet, instalar la base, configurar servidor y ejecutar F5. |

Si falla la conexión, comprueba primero el nombre de servidor y de base en Web.config. Si falta un ensamblado MVC, restaura NuGet. Si falta .NET Framework 4.8, instala su paquete de desarrollo. No vuelvas a aplicar parches antiguos sobre ArgentinaAcademico.

## Referencias técnicas

Microsoft Learn: What is Web Forms; Compatibility of ASP.NET Web Forms and ASP.NET MVC. NuGet: Microsoft.AspNet.Mvc 5.3.0. El TUPA de referencia se conserva en Documentacion/TUPA_Proporcionado.pdf.
