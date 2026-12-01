using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Argentina.Entidades;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public partial class Solicitud : PaginaBase
    {
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                Solo("Alumno");
                if (!IsPostBack)
                {
                    var periodo = bll.Periodo(Cuenta.Id);
                    if (periodo.Rows.Count == 1)
                    {
                        var prev = bll.Bandeja(Cuenta.Id, new Filtro());
                        foreach (DataRow row in prev.Rows)
                            if ((int)row["PeriodoId"] == (int)periodo.Rows[0]["Id"])
                            {
                                Response.Redirect("Expediente.aspx?id=" + row["Id"], false);
                                Context.ApplicationInstance.CompleteRequest();
                                Asistente.Visible = false;
                                return;
                            }
                    }

                    var t = bll.Perfil(Cuenta.Id);
                    AcademicoBLL.Exigir(t.Rows.Count == 1, "Perfil no disponible.");
                    var x = t.Rows[0];
                    PerfilTexto.Text = "<p>" + E(x["Nombre"]) + " · DNI " + E(x["Dni"]) + "</p><p>" + E(x["Carrera"]) + " · Ciclo " + E(x["Ciclo"]) + " · " + E(x["Seccion"]) + " · " + E(x["Turno"]) + "</p>";
                }
            }
            catch (Exception ex)
            {
                Asistente.Visible = false;
                Avisar(Mensaje, ex);
            }
        }

        protected void Presentar(object s, WizardNavigationEventArgs e)
        {
            try
            {
                int id = bll.Crear(Cuenta.Id, Leer(Boleta), Consentimiento.Checked);
                Response.Redirect("Expediente.aspx?id=" + id, false);
                Context.ApplicationInstance.CompleteRequest();
                Asistente.Visible = false;
            }
            catch (Exception ex)
            {
                e.Cancel = true;
                Avisar(Mensaje, ex);
            }
        }
    }
}
