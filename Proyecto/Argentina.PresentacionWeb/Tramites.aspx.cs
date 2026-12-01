using System;
using System.Data;
using System.Linq;
using System.Text;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
using Argentina.Entidades;

namespace Argentina.PresentacionWeb
{
    public partial class Tramites : PaginaBase
    {
        protected global::System.Web.UI.WebControls.Label Mensaje;
        protected global::System.Web.UI.WebControls.Panel Nuevo;
        protected global::System.Web.UI.WebControls.DropDownList Concepto;
        protected global::System.Web.UI.WebControls.Literal Requisitos;
        protected global::System.Web.UI.WebControls.FileUpload Adjunto;
        protected global::System.Web.UI.WebControls.CheckBox Declaracion;
        protected global::System.Web.UI.WebControls.Button Crear;
        protected global::System.Web.UI.WebControls.GridView Grilla;
        protected DropDownList Estado;
        protected TextBox Buscar;
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                Solo("Alumno", "Tesoreria", "Secretaria", "Direccion");
                Nuevo.Visible = Cuenta.Rol == "Alumno";
                if (!IsPostBack)
                {
                    if (Nuevo.Visible)
                    {
                        Concepto.DataSource = bll.Panel(Cuenta.Id, "Catalogo");
                        Concepto.DataTextField = "Nombre";
                        Concepto.DataValueField = "Codigo";
                        Concepto.DataBind();
                        Elegir(null, null);
                    }

                    Estado.Items.Add(new ListItem("Todos", ""));
                    foreach (var estado in bll.ListaTramites(Cuenta.Id).AsEnumerable().Select(r => r["Estado"].ToString()).Distinct())
                        Estado.Items.Add(estado);
                    Cargar();
                }
            }
            catch (Exception ex)
            {
                Nuevo.Visible = false;
                Avisar(Mensaje, ex);
            }
        }

        void Cargar()
        {
            var datos = bll.ListaTramites(Cuenta.Id);
            var filas = datos.AsEnumerable().Where(r => (Estado.SelectedValue == "" || r["Estado"].ToString() == Estado.SelectedValue) && (Buscar.Text.Trim() == "" || (r["Concepto"] + " " + r["Nombre"]).IndexOf(Buscar.Text.Trim(), StringComparison.OrdinalIgnoreCase) >= 0));
            datos = filas.Any() ? filas.CopyToDataTable() : datos.Clone();
            foreach (DataRow fila in datos.Rows)
                fila["Entrada"] = ((DateTime)fila["Entrada"]).AddHours(-5);
            Grilla.DataSource = datos;
            Grilla.DataBind();
        }

        protected void Filtrar(object sender, EventArgs e)
        {
            try
            {
                Grilla.PageIndex = 0;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Elegir(object s, EventArgs e)
        {
            var rows = bll.Panel(Cuenta.Id, "Catalogo").Select("Codigo='" + Concepto.SelectedValue.Replace("'", "''") + "'");
            if (rows.Length == 0)
                return;
            var x = rows[0];
            bool habil = x["Dias"] != DBNull.Value || (x["Limite"] != DBNull.Value && (DateTime)x["Limite"] >= DateTime.Today);
            Requisitos.Text = "<p>" + E(x["Requisitos"]) + "</p><p>Importe: S/ " + E(x["Importe"]) + " · Responsable: " + E(x["Oficina"]) + "</p><p>" + (x["Dias"] == DBNull.Value ? "Según cronograma institucional" : E(x["Dias"]) + " días hábiles") + "</p>" + (habil ? "" : "<p class='message'>Pendiente de configurar el cronograma.</p>");
            Crear.Enabled = habil;
        }

        protected void Presentar(object s, EventArgs e)
        {
            try
            {
                int id = bll.NuevoTramite(Cuenta.Id, Concepto.SelectedValue, Leer(Adjunto), Declaracion.Checked);
                Response.Redirect("Tramite.aspx?id=" + id, false);
                Context.ApplicationInstance.CompleteRequest();
                Nuevo.Visible = false;
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Paginar(object s, GridViewPageEventArgs e)
        {
            try
            {
                Grilla.PageIndex = e.NewPageIndex;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }
    }
}
