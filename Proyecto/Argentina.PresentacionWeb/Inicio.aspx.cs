using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Argentina.Entidades;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public partial class Inicio : PaginaBase
    {
        protected DropDownList EstadoFiltro;
        protected TextBox Buscar;
        void Filtros()
        {
            Carrera.DataSource = bll.Carreras(Cuenta.Id);
            Carrera.DataTextField = "Nombre";
            Carrera.DataValueField = "Id";
            Carrera.DataBind();
            Carrera.Items.Insert(0, new ListItem("Todas", "0"));
            Anio.Text = "";
            EstadoFiltro.Items.Clear();
            EstadoFiltro.Items.Add(new ListItem("Todos los estados permitidos", ""));
            string[] estados = Cuenta.Rol == "Secretaria" ? new[]
            {
                "En revisión de Secretaría",
                "Matrícula habilitada",
                "Observado por Secretaría",
                "Matriculado",
                "Rechazado"
            }

            : new[]
            {
                "En revisión de Tesorería",
                "Pendiente de voucher",
                "Observado por Tesorería",
                "Matrícula habilitada",
                "En revisión de Secretaría",
                "Observado por Secretaría",
                "Matriculado",
                "Rechazado"
            };
            foreach (string estado in estados)
                EstadoFiltro.Items.Add(estado);
            if (Cuenta.Rol == "Tesoreria")
                EstadoFiltro.SelectedValue = "En revisión de Tesorería";
            if (Cuenta.Rol == "Secretaria")
                EstadoFiltro.SelectedValue = "En revisión de Secretaría";
        }

        Filtro F()
        {
            if (Cuenta.Rol == "Alumno")
                return new Filtro();
            int anio;
            AcademicoBLL.Exigir((Anio.Text.Trim() == "" ? (anio = 0) == 0 : int.TryParse(Anio.Text, out anio) && anio >= 2000 && anio <= 2100), "Indica un año válido.");
            return new Filtro
            {
                Carrera = int.Parse(Carrera.SelectedValue),
                Turno = Turno.SelectedValue,
                Ciclo = int.Parse(Ciclo.SelectedValue),
                Seccion = Seccion.Text.Trim(),
                Anio = anio
            };
        }

        protected void Page_Load(object s, EventArgs e)
        {
            if (Cuenta.Rol == "Administrador" || Cuenta.Rol == "Soporte")
            {
                Response.Redirect("Panel");
                return;
            }

            FiltrosPersonal.Visible = Cuenta.Rol != "Alumno";
            TituloRol.Text = Cuenta.Rol == "Tesoreria" ? "Validación de pagos" : Cuenta.Rol == "Secretaria" ? "Revisión de matrículas" : Cuenta.Rol == "Direccion" ? "Supervisión de matrículas" : Cuenta.Rol == "Administracion" ? "Seguimiento de expedientes" : "Mis expedientes";
            AccionRol.Text = Cuenta.Rol == "Tesoreria" ? "Revisa el voucher y la boleta de notas" : Cuenta.Rol == "Secretaria" ? "Verifica los documentos y la fotografía" : "Tu trámite, paso a paso";
            if (!IsPostBack)
                try
                {
                    Filtros();
                    var guardado = Session["FiltroMatricula_" + Cuenta.Id] as Filtro;
                    if (guardado != null)
                    {
                        Carrera.SelectedValue = guardado.Carrera.ToString();
                        Turno.SelectedValue = guardado.Turno;
                        Ciclo.SelectedValue = guardado.Ciclo.ToString();
                        Seccion.Text = guardado.Seccion;
                        Anio.Text = guardado.Anio == 0 ? "" : guardado.Anio.ToString();
                    }

                    Cargar();
                }
                catch (Exception ex)
                {
                    Avisar(Mensaje, ex);
                }
        }

        void Cargar()
        {
            var filtro = F();
            if (Cuenta.Rol != "Alumno")
                Session["FiltroMatricula_" + Cuenta.Id] = filtro;
            var t = bll.Bandeja(Cuenta.Id, filtro);
            if (Cuenta.Rol != "Alumno")
            {
                var filas = t.AsEnumerable().Where(r => (EstadoFiltro.SelectedValue == "" || (string)r["Estado"] == EstadoFiltro.SelectedValue) && (Buscar.Text.Trim() == "" || Convert.ToString(r["Nombre"]).IndexOf(Buscar.Text.Trim(), StringComparison.OrdinalIgnoreCase) >= 0 || Convert.ToString(r["Dni"]).Contains(Buscar.Text.Trim())));
                t = filas.Any() ? filas.CopyToDataTable() : t.Clone();
            }

            foreach (DataRow row in t.Rows)
                row["EntradaCola"] = ((DateTime)row["EntradaCola"]).AddHours(-5);
            Grilla.DataSource = t;
            Grilla.DataBind();
            Resumen.Text = t.Rows.Count + " expediente(s)";
        }

        protected void Limpiar_Click(object s, EventArgs e)
        {
            Session.Remove("FiltroMatricula_" + Cuenta.Id);
            Response.Redirect("Inicio.aspx");
        }

        protected void Filtrar_Click(object s, EventArgs e)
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
