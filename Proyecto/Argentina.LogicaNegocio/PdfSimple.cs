using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Collections.Generic;

namespace Argentina.LogicaNegocio
{
    public static class PdfSimple
    {
        public static byte[] Documento(string titulo, IEnumerable<string> contenido)
        {
            var enc = Encoding.GetEncoding(1252);
            string Esc(string x) => x.Replace("\\", "\\\\").Replace("(", "\\(").Replace(")", "\\)");
            var lineas = new List<string>
            {
                "IESTP ARGENTINA",
                titulo,
                ""
            };
            foreach (var texto in contenido)
            {
                string restante = texto;
                while (restante.Length > 88)
                {
                    int corte = restante.LastIndexOf(' ', 88);
                    if (corte < 1)
                        corte = 88;
                    lineas.Add(restante.Substring(0, corte));
                    restante = restante.Substring(corte).TrimStart();
                }

                lineas.Add(restante);
            }

            var paginas = lineas.Select((x, i) => new { x, i }).GroupBy(x => x.i / 42).Select(g => g.Select(x => x.x).ToArray()).ToList();
            var objetos = new List<string>
            {
                "<< /Type /Catalog /Pages 2 0 R >>",
                "",
                "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>"
            };
            var kids = new List<string>();
            foreach (var pagina in paginas)
            {
                int id = objetos.Count + 1;
                kids.Add($"{id} 0 R");
                objetos.Add($"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R >> >> /Contents {id + 1} 0 R >>");
                var sb = new StringBuilder("BT /F1 11 Tf 48 790 Td 17 TL\n");
                foreach (var l in pagina)
                    sb.Append($"({Esc(l)}) Tj T*\n");
                sb.Append("ET");
                string stream = sb.ToString();
                objetos.Add($"<< /Length {enc.GetByteCount(stream)} >>\nstream\n{stream}\nendstream");
            }

            objetos[1] = $"<< /Type /Pages /Count {paginas.Count} /Kids [{string.Join(" ", kids)}] >>";
            using (var ms = new MemoryStream())
            {
                Action<string> W = s =>
                {
                    var b = enc.GetBytes(s);
                    ms.Write(b, 0, b.Length);
                };
                W("%PDF-1.4\n");
                var offsets = new List<long>
                {
                    0
                };
                for (int i = 0; i < objetos.Count; i++)
                {
                    offsets.Add(ms.Position);
                    W($"{i + 1} 0 obj\n{objetos[i]}\nendobj\n");
                }

                long xref = ms.Position;
                W($"xref\n0 {objetos.Count + 1}\n0000000000 65535 f \n");
                foreach (var o in offsets.Skip(1))
                    W($"{o:0000000000} 00000 n \n");
                W($"trailer\n<< /Size {objetos.Count + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF");
                return ms.ToArray();
            }
        }
    }
}
