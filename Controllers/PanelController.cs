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
                        Agregar(modelo, "Trámites y beneficios", "Solicita fraccionamiento, media beca y otros trámites del catálogo TUPA.", "Tramites.aspx");
                        Agregar(modelo, "Mi cuenta", "Cambia tu contraseña o actualiza el correo de notificaciones.", "Clave.aspx");
                        break;
                    case "Tesoreria":
                        modelo.Titulo = "Validación de pagos";
                        modelo.Descripcion = "Coteja vouchers del Banco de la Nación y habilita el siguiente paso del expediente.";
                        Agregar(modelo, "Cola de pagos de matrícula", "Revisa boletas y vouchers; valida o observa el pago.", "Inicio.aspx");
                        Agregar(modelo, "Fraccionamientos TUPA", "Atiende solicitudes de fraccionamiento asignadas a Tesorería.", "Tramites.aspx");
                        Agregar(modelo, "Mi cuenta", "Cambia tu contraseña o actualiza el correo.", "Clave.aspx");
                        break;
                    case "Secretaria":
                        modelo.Titulo = "Secretaría académica";
                        modelo.Descripcion = "Confirma matrículas, revisa fotografías de carné y resuelve trámites académicos.";
                        Agregar(modelo, "Bandeja de matrículas", "Confirma, observa o rechaza solicitudes con pago validado.", "Inicio.aspx");
                        Agregar(modelo, "Fotografías para carné", "Revisa y descarga las fotos presentadas por los alumnos.", "Fotos.aspx");
                        Agregar(modelo, "Trámites académicos", "Atiende constancias, traslados y demás procedimientos TUPA.", "Tramites.aspx");
                        Agregar(modelo, "Padrón de estudiantes", "Consulta por carrera, turno o DNI.", "Estudiantes.aspx");
                        Agregar(modelo, "Mi cuenta", "Cambia tu contraseña o actualiza el correo.", "Clave.aspx");
                        break;
                    case "Direccion":
                        modelo.Titulo = "Dirección";
                        modelo.Descripcion = "Evalúa becas y trámites que requieren resolución administrativa.";
                        Agregar(modelo, "Becas y resoluciones", "Evalúa requisitos y adjunta la resolución correspondiente.", "Tramites.aspx");
                        Agregar(modelo, "Seguimiento de matrículas", "Consulta estados sin modificar pagos ni decisiones de Secretaría.", "Inicio.aspx");
                        break;
                    case "Administracion":
                        modelo.Titulo = "Administración";
                        modelo.Descripcion = "Consulta reportes de matrícula y avance de expedientes.";
                        Agregar(modelo, "Reportes de matrícula", "Filtra por año, carrera y turno, y exporta el resultado.", "Gestion.aspx");
                        Agregar(modelo, "Seguimiento de expedientes", "Consulta el avance general.", "Inicio.aspx");
                        break;
                    case "Administrador":
                        modelo.Titulo = "Administración del sistema";
                        modelo.Descripcion = "Gestiona cuentas, importa alumnos y configura el calendario institucional.";
                        Agregar(modelo, "Cuentas e importaciones", "Previsualiza listas de alumnos y administra accesos.", "Gestion.aspx");
                        Agregar(modelo, "Periodo y tarifa", "Configura las fechas del periodo activo y la tarifa base.", "Configuracion.aspx");
                        Agregar(modelo, "Padrón de estudiantes", "Consulta por carrera, turno o DNI.", "Estudiantes.aspx");
                        break;
                    case "Soporte":
                        modelo.Titulo = "Mesa de soporte";
                        modelo.Descripcion = "Atiende incidencias técnicas sin acceso a documentos académicos.";
                        Agregar(modelo, "Atender incidencias", "Consulta los casos abiertos y registra la respuesta.", "Gestion.aspx");
                        break;
                    default:
                        modelo.Titulo = "Panel";
                        modelo.Descripcion = "Accesos disponibles para tu cuenta.";
                        break;
                }

                modelo.Resumen = negocio.Panel(id, "Resumen");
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
