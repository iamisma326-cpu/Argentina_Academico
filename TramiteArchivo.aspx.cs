using System;

namespace Argentina.PresentacionWeb
{
    public class TramiteArchivo : PaginaBase
    {
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                int a;
                if (!int.TryParse(Request.QueryString["archivo"], out a) || a <= 0)
                    throw new Exception();
                var f = bll.DescargarTramite(Cuenta.Id, IdExp, a);
                Enviar(f.Contenido, f.Mime, f.Nombre, true);
            }
            catch
            {
                Response.StatusCode = 404;
                Response.Write("Documento no disponible.");
                Descarga = true;
            }
        }
    }
}
