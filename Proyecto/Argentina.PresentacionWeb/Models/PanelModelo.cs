using System.Collections.Generic;
using System.Data;

namespace Argentina.PresentacionWeb.Models
{
    public class PanelModelo
    {
        public string Nombre { get; set; }
        public string Rol { get; set; }
        public string Titulo { get; set; }
        public string Descripcion { get; set; }
        public string Mensaje { get; set; }
        public DataTable Resumen { get; set; }
        public List<AccesoPanel> Accesos { get; set; } = new List<AccesoPanel>();
    }

    public class AccesoPanel
    {
        public string Nombre { get; set; }
        public string Descripcion { get; set; }
        public string Pagina { get; set; }
    }
}
