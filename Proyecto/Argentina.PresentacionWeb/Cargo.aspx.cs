using System;
using System.Collections.Generic;
using System.Data;
using Argentina.LogicaNegocio;

namespace Argentina.PresentacionWeb
{
    public class CargoPagina : PaginaBase
    {
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                Solo("Alumno", "Secretaria");
                var x = bll.Ver(Cuenta.Id, IdExp);
                AcademicoBLL.Exigir((string)x["Estado"] == "Matriculado", "La matrícula aún no está confirmada.");
                var lines = new List<string>
                {
                    "EXP-" + IdExp.ToString("00000"),
                    Convert.ToString(x["Nombre"]),
                    "DNI: " + x["Dni"],
                    "Programa: " + x["Carrera"],
                    "Periodo: " + x["Periodo"],
                    "Ciclo: " + x["Ciclo"] + " / Sección: " + x["Seccion"] + " / Turno: " + x["Turno"],
                    "Pago validado. Importe: S/ " + x["Monto"],
                    "Confirmada: " + x["Confirmado"],
                    "Unidades:"
                };
                foreach (DataRow u in bll.Seleccion(Cuenta.Id, IdExp).Rows)
                    lines.Add(u["Nombre"] + " - " + u["Creditos"] + " créditos");
                lines.Add("Cargo interno. REGISTRA y emisión de carné son externos.");
                Enviar(PdfSimple.Documento("Cargo de matrícula", lines), "application/pdf", "Cargo-" + IdExp + ".pdf");
            }
            catch (Exception ex)
            {
                Response.StatusCode = 403;
                Response.Write(E(bll.Mensaje(ex)));
                Descarga = true;
            }
        }
    }
}
