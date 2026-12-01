using System;
using System.Data;
using System.Linq;
using System.Text;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
using Argentina.Entidades;

namespace Argentina.PresentacionWeb
{
    public partial class Clave : PaginaBase
    {
        protected global::System.Web.UI.WebControls.Label Mensaje;
        protected global::System.Web.UI.WebControls.TextBox Anterior, NuevaClave, Confirmar;
        protected void Guardar(object s, EventArgs e)
        {
            try
            {
                AcademicoBLL.Exigir(NuevaClave.Text == Confirmar.Text, "Las contraseñas no coinciden.");
                bll.CambiarClave(Cuenta.Id, Anterior.Text, NuevaClave.Text);
                Mensaje.Text = "Contraseña guardada y comprobada. Entra en Mi panel para continuar. En el próximo inicio de sesión usa tu contraseña nueva.";
                Anterior.Text = NuevaClave.Text = Confirmar.Text = "";
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }
    }
}
