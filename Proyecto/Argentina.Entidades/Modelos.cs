using System;

namespace Argentina.Entidades
{
    [Serializable]
    public class Usuario
    {
        public int Id { get; set; }
        public string Login { get; set; }
        public string Nombre { get; set; }
        public string Rol { get; set; }
        public string Clave { get; set; }
        public bool Activo { get; set; }
        public DateTime? Bloqueo { get; set; }
    }

    public class Carrera
    {
        public int Id { get; set; }
        public string Nombre { get; set; }
        public bool AdmiteIngresantes { get; set; }
    }

    [Serializable]
    public class Filtro
    {
        public int Carrera { get; set; }
        public int Ciclo { get; set; }
        public int Anio { get; set; }
        public string Turno { get; set; } = "";
        public string Seccion { get; set; } = "";
    }

    public class Archivo
    {
        public string Nombre { get; set; }
        public string Mime { get; set; }
        public byte[] Contenido { get; set; }
    }

    public class ReglaException : Exception
    {
        public ReglaException(string mensaje) : base(mensaje)
        {
        }
    }
}
