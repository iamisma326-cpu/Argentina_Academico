using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Argentina.Entidades;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public partial class Expediente : PaginaBase
    {
        protected Button Reenviar;
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                Cargar();
            }
            catch (Exception ex)
            {
                Ficha.Visible = false;
                Avisar(Mensaje, ex);
            }
        }

        void Cargar()
        {
            var x = bll.Ver(Cuenta.Id, IdExp);
            string estado = (string)x["Estado"];
            bool alumno = Cuenta.Rol == "Alumno", tes = Cuenta.Rol == "Tesoreria", sec = Cuenta.Rol == "Secretaria";
            PagoForm.Visible = alumno && (estado == "Pendiente de voucher" || estado == "Observado por Tesorería");
            TesForm.Visible = tes && estado == "En revisión de Tesorería";
            MatForm.Visible = alumno && estado == "Matrícula habilitada";
            SecForm.Visible = sec && estado == "En revisión de Secretaría";
            CorregirForm.Visible = alumno && (estado == "Observado por Secretaría" || estado == "Observado por Tesorería");
            Reenviar.Visible = alumno && estado == "Observado por Secretaría";
            ClaseCorreccion.Items.FindByValue("Foto").Enabled = estado == "Observado por Secretaría";
            Cierre.Visible = estado == "Matriculado" && (alumno || sec);
            ReferenciaForm.Visible = sec && estado == "Matriculado" && x["Referencia"] == DBNull.Value;
            Cargo.NavigateUrl = "Cargo.aspx?id=" + IdExp;
            Cabecera.Text = "<p><strong>EXP-" + IdExp.ToString("00000") + " · " + E(x["Nombre"]) + "</strong></p><p>" + E(x["Carrera"]) + " · Ciclo " + E(x["Ciclo"]) + " · " + E(x["Seccion"]) + " · " + E(x["Turno"]) + "</p><p class='badge'>" + E(estado) + "</p><p>Importe del pago directo: S/ " + ((decimal)x["Monto"]).ToString("N2") + " · Operación: " + E(x["Operacion"]) + "</p>";
            if ((decimal)x["SaldoFraccionado"] > 0)
                Cabecera.Text += "<p class='message'>Saldo de matrícula: S/ " + E(x["SaldoFraccionado"]) + ". Presenta el segundo pago en <a href='Tramites.aspx'>Trámites TUPA</a>.</p>";
            if (!string.IsNullOrEmpty((string)x["Motivo"]))
                Cabecera.Text += "<p class='message'>" + E(x["Motivo"]) + "</p>";
            if (alumno && estado.StartsWith("En revisión"))
                Cabecera.Text += "<p>Envío recibido. Espera la revisión de la oficina responsable.</p>";
            if (Cuenta.Rol != "Administracion" && Cuenta.Rol != "Direccion")
            {
                var docs = bll.Archivos(Cuenta.Id, IdExp);
                Documentos.DataSource = docs;
                Documentos.DataBind();
                Visores.Text = "";
                VistaFoto.Text = "";
                foreach (DataRow f in docs.Rows)
                {
                    if (tes && (string)f["Clase"] != "Foto")
                        Visores.Text += "<details><summary>" + E(f["Clase"]) + "</summary><iframe title='Documento PDF' src='Archivo.aspx?id=" + f["Id"] + "'></iframe></details>";
                    if ((string)f["Clase"] == "Foto")
                        VistaFoto.Text = "<p><img class='foto' alt='Fotografía presentada' src='Archivo.aspx?id=" + f["Id"] + "'/></p><p>" + ((bool)x["FotoValidada"] ? "Foto validada" : "Foto pendiente de revisión") + "</p>";
                }
            }

            Seleccion.DataSource = bll.Seleccion(Cuenta.Id, IdExp);
            Seleccion.DataBind();
            Historial.DataSource = bll.Historial(Cuenta.Id, IdExp);
            Historial.DataBind();
            if (!IsPostBack)
            {
                Monto.Text = ((decimal)x["Monto"]).ToString("0.00", System.Globalization.CultureInfo.InvariantCulture);
                if (MatForm.Visible)
                {
                    foreach (DataRow u in bll.Oferta(Cuenta.Id, IdExp).Rows)
                        Unidades.Items.Add(new ListItem((string)u["Nombre"] + " · " + u["Creditos"] + " créditos", u["Id"].ToString()));
                }
            }
        }

        protected void Voucher_Click(object s, EventArgs e)
        {
            try
            {
                bll.Voucher(Cuenta.Id, IdExp, Operacion.Text, Fecha(FechaDeposito.Text), Importe(Monto.Text), Canal.SelectedValue, Leer(VoucherPdf));
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Validar_Click(object s, EventArgs e)
        {
            try
            {
                bll.Validar(Cuenta.Id, IdExp, ((Button)s).CommandArgument == "1", MotivoPago.Text, Cotejo.Checked, BoletaRevisada.Checked);
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Matricula_Click(object s, EventArgs e)
        {
            try
            {
                bll.Completar(Cuenta.Id, IdExp, Unidades.Items.Cast<ListItem>().Where(i => i.Selected).Select(i => int.Parse(i.Value)).ToArray(), Leer(Foto));
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Resolver_Click(object s, EventArgs e)
        {
            try
            {
                bll.Resolver(Cuenta.Id, IdExp, ((Button)s).CommandArgument, MotivoAcademico.Text, DocumentosOk.Checked, FotoOk.Checked, AcademicoOk.Checked);
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Corregir_Click(object s, EventArgs e)
        {
            try
            {
                bll.Corregir(Cuenta.Id, IdExp, ClaseCorreccion.SelectedValue, Leer(Correccion));
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Reenviar_Click(object sender, EventArgs e)
        {
            try
            {
                bll.ReenviarCorrecciones(Cuenta.Id, IdExp);
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Referencia_Click(object s, EventArgs e)
        {
            try
            {
                bll.Referencia(Cuenta.Id, IdExp, Referencia.Text);
                VolverDetalle();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }
    }
}
