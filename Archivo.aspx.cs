using System;

namespace Argentina.PresentacionWeb
{
    public class ArchivoPagina : PaginaBase
    {
        protected void Page_Load(object s, EventArgs e)
        {
            try
            {
                var f = bll.Descargar(Cuenta.Id, IdExp);
                Enviar(f.Contenido, f.Mime, f.Nombre, Request.QueryString["descargar"] != "1");
            }
            catch (Exception)
            {
                Response.StatusCode = 403;
                Response.Write("Archivo no disponible.");
                Descarga = true;
            }
        }
    }
}
