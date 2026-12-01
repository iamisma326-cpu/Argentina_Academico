using System;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
namespace Argentina.PresentacionWeb
{
 public partial class Login : Page
 {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            // Conserva la sesión entre la apertura y el envío del formulario.
            if (Session["SesionInicializada"] == null)
            {
                Session["SesionInicializada"] = true;
            }

            ViewStateUserKey = Session.SessionID;
        }
        protected void Autenticar(object sender, AuthenticateEventArgs e)
  {
   var bll = new AcademicoBLL();
   try
   {
    var u = bll.Ingresar(Acceso.UserName, Acceso.Password);
    // El proyecto identifica al usuario por Id en su cookie, no por el texto del formulario.
    Acceso.UserName = u.Id.ToString();
    Acceso.RememberMeSet = false;
    Acceso.DestinationPageUrl = bll.ClavePendiente(u.Id) ? "~/Clave.aspx" : "~/Panel";
    e.Authenticated = true;
    new ServicioCorreoBLL().NotificarAcceso(u.Id);
   }
   catch (Exception ex) { e.Authenticated = false; Acceso.FailureText = Server.HtmlEncode(bll.Mensaje(ex)); }
  }
  protected void Ingresado(object sender, EventArgs e)
  {
   Session.Clear(); Session.Abandon();
  }
 }
}
