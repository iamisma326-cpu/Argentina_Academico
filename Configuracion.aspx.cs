using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Argentina.Entidades;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public partial class Configuracion : PaginaBase
    {
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                Solo("Administrador");
                if (!IsPostBack)
                {
                    var t = bll.Periodo(Cuenta.Id);
                    AcademicoBLL.Exigir(t.Rows.Count == 1, "No hay periodo activo.");
                    var x = t.Rows[0];
                    Inicio.Text = ((DateTime)x["Inicio"]).ToString("yyyy-MM-dd");
                    Fin.Text = ((DateTime)x["Fin"]).ToString("yyyy-MM-dd");
                    Tarifa.Text = ((decimal)x["Tarifa"]).ToString("0.00", System.Globalization.CultureInfo.InvariantCulture);
                }
            }
            catch (Exception ex)
            {
                Guardar.Visible = false;
                Avisar(Mensaje, ex);
            }
        }

        protected void Guardar_Click(object s, EventArgs e)
        {
            try
            {
                bll.Configurar(Cuenta.Id, Fecha(Inicio.Text), Fecha(Fin.Text), Importe(Tarifa.Text));
                Mensaje.Text = "Periodo actualizado.";
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }
    }
}
