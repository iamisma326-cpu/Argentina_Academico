using System;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using Argentina.LogicaNegocio;
using Argentina.PresentacionWeb.Models;

namespace Argentina.PresentacionWeb.Controllers
{
    // MVC coordina la pantalla. Las reglas y consultas siguen en las capas comunes.
    [Authorize]
    public class PanelController : Controller
    {
        public ActionResult Index()
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            int id;
            if (!int.TryParse(User.Identity.Name, out id))
            {
                FormsAuthentication.SignOut();
                return Redirect("~/Login.aspx");
            }

            var negocio = new AcademicoBLL();
            var modelo = new PanelModelo();
            try
            {
                var cuenta = negocio.Actual(id);
                if (negocio.ClavePendiente(id))
                    return Redirect("~/Clave.aspx");
                modelo.Nombre = cuenta.Nombre;
                modelo.Rol = cuenta.Rol;
                switch (cuenta.Rol)
                {
                    case "Alumno":
                        modelo.Titulo = "Mi matrícula y mis trámites";
                        modelo.Descripcion = "Consulta tus envíos y continúa el paso que tienes pendiente.";
                        Agregar(modelo, "Mi matrícula", "Consulta el estado, corrige observaciones y presenta tu foto cuando se habilite.", "Inicio.aspx");
                        Agregar(modelo, "Iniciar matrícula", "Presenta tu boleta de notas o documento de ingreso.", "Solicitud.aspx");
                        Agregar(modelo, "Trámites y beneficios", "Solicita fraccionamiento, media beca y otros trámites del catálogo.", "Tramites.aspx");
                        break;
                    case "Tesoreria":
                        modelo.Titulo = "Validación de pagos";
                        modelo.Descripcion = "Coteja vouchers y boletas, y atiende primero la solicitud más antigua de cada cola.";
                        Agregar(modelo, "Pagos de matrícula", "Revisa documentos y habilita la matrícula después de validar el pago.", "Inicio.aspx");
                        Agregar(modelo, "Pagos y fraccionamientos", "Atiende las solicitudes TUPA asignadas a Tesorería.", "Tramites.aspx");
                        break;
                    case "Secretaria":
                        modelo.Titulo = "Secretaría académica";
                        modelo.Descripcion = "Revisa matrículas pagadas, documentos académicos y fotografías.";
                        Agregar(modelo, "Matrículas", "Confirma u observa las solicitudes pendientes y consulta las terminadas.", "Inicio.aspx");
                        Agregar(modelo, "Fotografías para carné", "Visualiza, filtra y descarga las fotografías recibidas.", "Fotos.aspx");
                        Agregar(modelo, "Trámites académicos", "Atiende los procedimientos asignados a Secretaría.", "Tramites.aspx");
                        Agregar(modelo, "Solicitudes vencidas", "Consulta las alertas que aún requieren atención.", "Gestion.aspx");
                        break;
                    case "Direccion":
                        modelo.Titulo = "Dirección y supervisión";
                        modelo.Descripcion = "Supervisa plazos y resuelve las solicitudes de beca asignadas a Dirección.";
                        Agregar(modelo, "Becas y trámites", "Evalúa los requisitos y adjunta la resolución correspondiente.", "Tramites.aspx");
                        Agregar(modelo, "Alertas y auditoría", "Consulta solicitudes vencidas y cambios administrativos.", "Gestion.aspx");
                        Agregar(modelo, "Seguimiento de matrículas", "Consulta estados sin modificar pagos ni decisiones de Secretaría.", "Inicio.aspx");
                        break;
                    case "Administracion":
                        modelo.Titulo = "Control administrativo";
                        modelo.Descripcion = "Consulta cantidades, pagos directos validados y saldos de fraccionamiento.";
                        Agregar(modelo, "Reportes de matrícula", "Filtra por año, carrera y turno, y exporta el resultado.", "Gestion.aspx");
                        Agregar(modelo, "Seguimiento de expedientes", "Consulta el avance sin acceso a fotografías ni vouchers.", "Inicio.aspx");
                        break;
                    case "Administrador":
                        modelo.Titulo = "Administración del sistema";
                        modelo.Descripcion = "Gestiona cuentas, importa alumnos y configura el calendario institucional.";
                        Agregar(modelo, "Cuentas e importaciones", "Previsualiza listas de alumnos y administra accesos.", "Gestion.aspx");
                        Agregar(modelo, "Periodo y tarifa", "Configura las fechas del periodo activo y la tarifa base.", "Configuracion.aspx");
                        break;
                    case "Soporte":
                        modelo.Titulo = "Mesa de soporte";
                        modelo.Descripcion = "Atiende incidencias técnicas y registra la solución, sin acceso a documentos académicos.";
                        Agregar(modelo, "Atender incidencias", "Consulta los casos abiertos y registra la respuesta para su autor.", "Gestion.aspx");
                        break;
                }

                if (cuenta.Rol == "Administrador" || cuenta.Rol == "Secretaria")
                    Agregar(modelo, "Padrón de estudiantes", "Consulta por carrera, turno o DNI.", "Estudiantes.aspx");
                Agregar(modelo, "Correo de mi cuenta", "Configura tu dirección y comprueba las notificaciones.", "Correo.aspx");
                modelo.Resumen = negocio.Panel(id, "Resumen");
                Agregar(modelo, "Mi cuenta y ayuda", "Cambia tu contraseña o registra una incidencia técnica.", "Gestion.aspx");
            }
            catch (Exception ex)
            {
                modelo.Mensaje = negocio.Mensaje(ex);
            }

            return View(modelo);
        }

        private static void Agregar(PanelModelo modelo, string nombre, string descripcion, string pagina)
        {
            modelo.Accesos.Add(new AccesoPanel { Nombre = nombre, Descripcion = descripcion, Pagina = pagina });
        }
    }
}
