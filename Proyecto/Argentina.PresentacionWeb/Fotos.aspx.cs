using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Argentina.Entidades;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public partial class Fotos : PaginaBase
    {
        void Filtros()
        {
            Carrera.DataSource = bll.Carreras(Cuenta.Id);
            Carrera.DataTextField = "Nombre";
            Carrera.DataValueField = "Id";
            Carrera.DataBind();
            Carrera.Items.Insert(0, new ListItem("Todas", "0"));
            Anio.Text = DateTime.Today.Year.ToString();
        }

        Filtro F()
        {
            int anio;
            AcademicoBLL.Exigir(int.TryParse(Anio.Text, out anio) && anio >= 2000 && anio <= 2100, "Indica un año válido.");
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
            try
            {
                Solo("Secretaria");
                if (!IsPostBack)
                {
                    Filtros();
                    Cargar();
                }
            }
            catch (Exception ex)
            {
                Lote.Visible = false;
                Avisar(Mensaje, ex);
            }
        }

        void Cargar()
        {
            Galeria.DataSource = bll.Fotos(Cuenta.Id, F());
            Galeria.DataBind();
        }

        protected void Filtrar_Click(object s, EventArgs e)
        {
            try
            {
                Cargar();
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }

        protected void Lote_Click(object s, EventArgs e)
        {
            try
            {
                var t = bll.Fotos(Cuenta.Id, F());
                using (var ms = new System.IO.MemoryStream())
                {
                    using (var zip = new System.IO.Compression.ZipArchive(ms, System.IO.Compression.ZipArchiveMode.Create, true))
                    {
                        foreach (DataRow x in t.Rows)
                        {
                            if ((string)x["Estado"] != "Matriculado" || !(bool)x["FotoValidada"])
                                continue;
                            var f = bll.Descargar(Cuenta.Id, (int)x["ArchivoId"]);
                            string nombre = x["Anio"] + "/" + System.Text.RegularExpressions.Regex.Replace(x["Carrera"].ToString(), @"[^\p{L}\p{N} -]", "") + "/" + x["Turno"] + "/Ciclo-" + x["Ciclo"] + "/Seccion-" + System.Text.RegularExpressions.Regex.Replace(x["Seccion"].ToString(), @"[^\p{L}\p{N}-]", "") + "/" + x["Dni"] + "-EXP-" + x["Id"] + System.IO.Path.GetExtension(f.Nombre);
                            using (var st = zip.CreateEntry(nombre).Open())
                                st.Write(f.Contenido, 0, f.Contenido.Length);
                        }
                    }

                    Enviar(ms.ToArray(), "application/zip", "Fotografias-validadas.zip");
                }
            }
            catch (Exception ex)
            {
                Avisar(Mensaje, ex);
            }
        }
    }
}
