using System;
using System.Data;
using System.Linq;
using System.Text;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
using Argentina.Entidades;

namespace Argentina.PresentacionWeb
{
    public partial class Gestion : PaginaBase
    {
        protected global::System.Web.UI.WebControls.Literal Titulo;
        protected global::System.Web.UI.WebControls.Label Mensaje;
        protected global::System.Web.UI.WebControls.Panel Admin, Calendario, Seguimiento, Atender, Audit;
        protected global::System.Web.UI.WebControls.FileUpload Csv;
        protected global::System.Web.UI.WebControls.GridView Vista, Usuarios, Alertas, Incidencias, Auditoria;
        protected global::System.Web.UI.WebControls.Button Confirmar, Credenciales;
        protected global::System.Web.UI.WebControls.DropDownList AccionCuenta;
        protected global::System.Web.UI.WebControls.TextBox UsuarioId, Codigo, Dia, DescripcionDia, Asunto, Detalle, IncidenciaId, Respuesta;
        protected System.Web.UI.WebControls.Panel Reportes;
        protected GridView Reporte, FechasCatalogo;
        protected DropDownList AnioReporte, CarreraReporte, TurnoReporte, EstadoIncidencia;
        protected void Page_Load(object s, EventArgs e)
        {
            Titulo.Text = Cuenta.Rol == "Administrador" ? "Administración de accesos" : Cuenta.Rol == "Soporte" ? "Mesa de soporte" : Cuenta.Rol == "Direccion" ? "Supervisión y alertas" : "Seguimiento y soporte";
            Admin.Visible = Cuenta.Rol == "Administrador";
            Reportes.Visible = Cuenta.Rol == "Administracion" || Cuenta.Rol == "Direccion";
            Calendario.Visible = Admin.Visible;
            Seguimiento.Visible = Cuenta.Rol == "Secretaria" || Cuenta.Rol == "Direccion";
            Atender.Visible = Cuenta.Rol == "Soporte";
            Audit.Visible = Admin.Visible || Cuenta.Rol == "Direccion";
            if (!IsPostBack)
                try
                {
                    if (Reportes.Visible)
                    {
                        var datos = bll.Panel(Cuenta.Id, "Reporte");
                        AnioReporte.Items.Add(new ListItem("Todos", ""));
                        foreach (var anio in datos.AsEnumerable().Select(r => r["Anio"].ToString()).Distinct())
                            AnioReporte.Items.Add(anio);
                        CarreraReporte.Items.Add(new ListItem("Todas", ""));
                        foreach (var carrera in bll.Carreras(Cuenta.Id))
                            CarreraReporte.Items.Add(new ListItem(carrera.Nombre, carrera.Nombre));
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
            if (Admin.Visible)
            {
                FechasCatalogo.DataSource = bll.Panel(Cuenta.Id, "Calendario");
                FechasCatalogo.DataBind();
                Usuarios.DataSource = bll.Panel(Cuenta.Id, "Usuarios");
                Usuarios.DataBind();
            }

            if (Seguimiento.Visible)
            {
                Alertas.DataSource = bll.Panel(Cuenta.Id, "Alertas");
                Alertas.DataBind();
            }

            if (Audit.Visible)
            {
                Auditoria.DataSource = bll.Panel(Cuenta.Id, "Auditoria");
                Auditoria.DataBind();
            }

            if (Reportes.Visible)
            {
                Reporte.DataSource = DatosReporte();
                Reporte.DataBind();
            }

            var incidencias = bll.Panel(Cuenta.Id, "Incidencias");
            incidencias.DefaultView.RowFilter = EstadoIncidencia.SelectedValue == "" ? "" : "Estado='" + EstadoIncidencia.SelectedValue + "'";
            Incidencias.DataSource = incidencias.DefaultView;
            Incidencias.DataBind();
        }

        DataTable DatosReporte()
        {
            var datos = bll.Panel(Cuenta.Id, "Reporte");
            var filas = datos.AsEnumerable().Where(r => (AnioReporte.SelectedValue == "" || r["Anio"].ToString() == AnioReporte.SelectedValue) && (CarreraReporte.SelectedValue == "" || r["Carrera"].ToString() == CarreraReporte.SelectedValue) && (TurnoReporte.SelectedValue == "" || r["Turno"].ToString() == TurnoReporte.SelectedValue));
            return filas.Any() ? filas.CopyToDataTable() : datos.Clone();
        }

        protected void FiltrarGestion(object sender, EventArgs e)
        {
            try
            {
                Incidencias.PageIndex = 0;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void ExportarReporte(object sender, EventArgs e)
        {
            try
            {
                Solo("Direccion", "Administracion");
                var tabla = DatosReporte();
                var texto = new StringBuilder("Año;Carrera;Turno;Estado;Cantidad;Pago directo validado;Saldo fraccionado\r\n");
                foreach (DataRow fila in tabla.Rows)
                    texto.AppendLine(string.Join(";", fila.ItemArray.Select(v => "\"" + Convert.ToString(v).Replace("\"", "\"\"") + "\"")));
                Enviar(new UTF8Encoding(true).GetPreamble().Concat(Encoding.UTF8.GetBytes(texto.ToString())).ToArray(), "text/csv", "Reporte_matriculas.csv");
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void ElegirUsuario(object sender, EventArgs e)
        {
            UsuarioId.Text = Usuarios.SelectedDataKey.Value.ToString();
        }

        protected void ElegirIncidencia(object sender, EventArgs e)
        {
            IncidenciaId.Text = Incidencias.SelectedDataKey.Value.ToString();
        }

        protected void Previsualizar(object s, EventArgs e)
        {
            try
            {
                AcademicoBLL.Exigir(Csv.HasFile && Csv.FileBytes.Length <= 1024 * 1024 && System.IO.Path.GetExtension(Csv.FileName).Equals(".csv", StringComparison.OrdinalIgnoreCase), "Adjunta un CSV de hasta 1 MB.");
                Session["Importacion"] = null;
                Confirmar.Visible = false;
                var t = bll.PrevisualizarCsv(Cuenta.Id, Encoding.UTF8.GetString(Csv.FileBytes));
                Session["Importacion"] = t;
                Vista.Visible = true;
                Vista.DataSource = t;
                Vista.DataBind();
                Confirmar.Visible = true;
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Importar(object s, EventArgs e)
        {
            try
            {
                var t = Session["Importacion"] as DataTable;
                var claves = bll.ImportarCsv(Cuenta.Id, t);
                Session.Remove("Importacion");
                Session["Accesos"] = claves;
                Confirmar.Visible = false;
                Vista.Visible = false;
                Credenciales.Visible = true;
                Mensaje.Text = "Cuentas creadas. Descarga y entrega los accesos de forma privada.";
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Descargar(object s, EventArgs e)
        {
            try
            {
                Solo("Administrador");
                var t = Session["Accesos"] as DataTable;
                AcademicoBLL.Exigir(t != null, "No hay accesos pendientes de descargar.");
                var b = new StringBuilder("Usuario;ClaveTemporal\r\n");
                foreach (DataRow row in t.Rows)
                    b.Append(row[0] + ";" + row[1] + "\r\n");
                Session.Remove("Accesos");
                Enviar(Encoding.UTF8.GetBytes(b.ToString()), "text/csv", "Accesos_temporales.csv");
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Restablecer(object sender, EventArgs e)
        {
            try
            {
                Solo("Administrador");
                int id;
                AcademicoBLL.Exigir(int.TryParse(UsuarioId.Text, out id), "Selecciona una cuenta en la tabla.");
                Session["Accesos"] = bll.RestablecerClave(Cuenta.Id, id);
                Credenciales.Visible = true;
                Mensaje.Text = "Contraseña temporal emitida. Descarga el acceso y entrégalo de forma privada.";
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void CuentaCambiar(object s, EventArgs e)
        {
            try
            {
                int id;
                AcademicoBLL.Exigir(int.TryParse(UsuarioId.Text, out id), "Selecciona una cuenta en la tabla.");
                bll.Panel(Cuenta.Id, "Cuenta", id, AccionCuenta.SelectedValue);
                Cargar();
                Mensaje.Text = "Cuenta actualizada.";
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void GuardarFecha(object s, EventArgs e)
        {
            try
            {
                bll.Calendario(Cuenta.Id, Codigo.Text.Trim(), Fecha(Dia.Text), DescripcionDia.Text);
                Mensaje.Text = "Fecha registrada.";
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Incidencia(object s, EventArgs e)
        {
            try
            {
                bll.Panel(Cuenta.Id, "IncidenciaCrear", texto: Detalle.Text, dato: Asunto.Text);
                Asunto.Text = Detalle.Text = "";
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Cerrar(object s, EventArgs e)
        {
            try
            {
                int id;
                AcademicoBLL.Exigir(int.TryParse(IncidenciaId.Text, out id), "Selecciona una incidencia en la tabla.");
                bll.Panel(Cuenta.Id, "IncidenciaResolver", id, Respuesta.Text);
                Respuesta.Text = IncidenciaId.Text = "";
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void PaginarUsuarios(object s, GridViewPageEventArgs e)
        {
            try
            {
                Usuarios.PageIndex = e.NewPageIndex;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void PaginarAlertas(object s, GridViewPageEventArgs e)
        {
            try
            {
                Alertas.PageIndex = e.NewPageIndex;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void PaginarIncidencias(object s, GridViewPageEventArgs e)
        {
            try
            {
                Incidencias.PageIndex = e.NewPageIndex;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void PaginarAuditoria(object s, GridViewPageEventArgs e)
        {
            try
            {
                Auditoria.PageIndex = e.NewPageIndex;
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }
    }
}
