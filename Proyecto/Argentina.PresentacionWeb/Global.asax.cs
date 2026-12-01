using System;
using System.Web;
using System.Web.Mvc;
using System.Web.Routing;

namespace Argentina.PresentacionWeb
{
    public class Aplicacion : HttpApplication
    {
        protected void Application_PostAuthenticateRequest(object sender, EventArgs e)
        {
            int id;
            if (Context.User == null || !Context.User.Identity.IsAuthenticated) return;
            if (!int.TryParse(Context.User.Identity.Name, out id))
            {
                System.Web.Security.FormsAuthentication.SignOut();
                Context.User = new System.Security.Principal.GenericPrincipal(new System.Security.Principal.GenericIdentity(""), new string[0]);
                return;
            }
            try
            {
                var cuenta = new Argentina.LogicaNegocio.AcademicoBLL().Actual(id);
                Context.User = new System.Security.Principal.GenericPrincipal(Context.User.Identity, new[] { cuenta.Rol });
                System.Threading.Thread.CurrentPrincipal = Context.User;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError("No se pudo validar la sesión: " + ex.GetType().Name);
                System.Web.Security.FormsAuthentication.SignOut();
                Context.User = new System.Security.Principal.GenericPrincipal(new System.Security.Principal.GenericIdentity(""), new string[0]);
            }
        }

        protected void Application_Start(object sender, EventArgs e)
        {
            RouteTable.Routes.IgnoreRoute("{resource}.axd/{*pathInfo}");
            // Una sola ruta MVC; las páginas ASPX existentes conservan su ciclo de vida.
            RouteTable.Routes.MapRoute("Panel", "Panel", new { controller = "Panel", action = "Index" });
        }
    }
}
