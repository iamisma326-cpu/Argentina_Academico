using System;
using System.Data;
using System.Globalization;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Argentina.Entidades;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public class PaginaBase : Page
    {
        protected readonly AcademicoBLL bll = new AcademicoBLL();
        public Usuario Cuenta { get; private set; }

        protected bool Descarga;
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            ViewStateUserKey = Session.SessionID + User.Identity.Name;
            int id;
            if (!User.Identity.IsAuthenticated || !int.TryParse(User.Identity.Name, out id))
            {
                Response.Redirect("Login.aspx");
                return;
            }

            try
            {
                Cuenta = bll.Actual(id);
            }
            catch (ReglaException)
            {
                System.Web.Security.FormsAuthentication.SignOut();
                Response.Redirect("Login.aspx");
                return;
            }

            if (!Request.Path.EndsWith("Clave.aspx", StringComparison.OrdinalIgnoreCase) && bll.ClavePendiente(id))
                Response.Redirect("Clave.aspx");
        }

        protected void Solo(params string[] roles)
        {
            AcademicoBLL.Exigir(Array.IndexOf(roles, Cuenta.Rol) >= 0, "No tiene acceso a esta página.");
        }

        protected string E(object x)
        {
            return HttpUtility.HtmlEncode(Convert.ToString(x));
        }

        protected void Avisar(Label label, Exception ex)
        {
            label.Text = E(bll.Mensaje(ex));
        }

        protected int IdExp
        {
            get
            {
                int id;
                AcademicoBLL.Exigir(int.TryParse(Request.QueryString["id"], out id) && id > 0, "Expediente inválido.");
                return id;
            }
        }

        protected Archivo Leer(FileUpload f)
        {
            return !f.HasFile ? null : new Archivo
            {
                Nombre = f.FileName,
                Contenido = f.FileBytes
            };
        }

        protected DateTime Fecha(string s)
        {
            DateTime d;
            AcademicoBLL.Exigir(DateTime.TryParseExact(s, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out d), "Verifica la fecha.");
            return d;
        }

        protected decimal Importe(string s)
        {
            decimal d;
            AcademicoBLL.Exigir(decimal.TryParse(s.Replace(',', '.'), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out d), "Verifica el importe.");
            return d;
        }

        protected void VolverDetalle()
        {
            Response.Redirect(Cuenta.Rol == "Alumno" ? "Expediente.aspx?id=" + IdExp : "Inicio.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void Enviar(byte[] bytes, string mime, string nombre, bool inline = false)
        {
            Response.Clear();
            Response.ContentType = mime;
            Response.AddHeader("Content-Disposition", (inline ? "inline" : "attachment") + "; filename=\"" + System.IO.Path.GetFileName(nombre).Replace("\"", "") + "\"");
            Response.BinaryWrite(bytes);
            Descarga = true;
            Context.ApplicationInstance.CompleteRequest();
        }

        protected override void Render(HtmlTextWriter writer)
        {
            if (!Descarga)
                base.Render(writer);
        }
    }
}
