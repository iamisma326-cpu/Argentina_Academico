using System;
using System.Web.Security;
using System.Web.UI;

namespace Argentina.PresentacionWeb
{
    public partial class Sitio : MasterPage
    {
        protected System.Web.UI.WebControls.HyperLink BandejaLink;
        protected void Page_Load(object s, EventArgs e)
        {
            var u = ((PaginaBase)Page).Cuenta;
            Nueva.Visible = u.Rol == "Alumno";
            BandejaLink.Visible = u.Rol != "Administrador" && u.Rol != "Soporte";
            TramitesLink.Visible = u.Rol == "Alumno" || u.Rol == "Tesoreria" || u.Rol == "Secretaria" || u.Rol == "Direccion";
            Galeria.Visible = u.Rol == "Secretaria";
            Config.Visible = u.Rol == "Administrador";
            Identidad.Text = Server.HtmlEncode(u.Nombre + " · " + u.Rol);
        }

        protected void CerrarSesion(object s, System.Web.UI.WebControls.LoginCancelEventArgs e)
        {
            FormsAuthentication.SignOut();
            Session.Clear();
            Session.Abandon();

        }
    }
}
