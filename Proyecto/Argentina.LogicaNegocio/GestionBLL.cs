using System;
using System.Data;
using System.Linq;
using System.Text;
using System.Security.Cryptography;
using System.Xml.Linq;
using Argentina.Entidades;

namespace Argentina.LogicaNegocio
{
    public partial class AcademicoBLL
    {
        public DataTable Panel(int user, string op, int id = 0, string texto = "", string dato = "")
        {
            Actual(user);
            Exigir(texto.Length <= 1000 && dato.Length <= 300, "Texto demasiado extenso.");
            return dal.Panel(user, op, id, texto, dato);
        }

        public bool ClavePendiente(int user)
        {
            return (bool)Panel(user, "ClavePendiente").Rows[0][0];
        }

        public static string CrearHash(string clave)
        {
            byte[] salt = new byte[16];
            using (var rng = RandomNumberGenerator.Create())
                rng.GetBytes(salt);
            using (var pb = new Rfc2898DeriveBytes(clave, salt, 100000, HashAlgorithmName.SHA256))
                return "100000:" + Convert.ToBase64String(salt) + ":" + Convert.ToBase64String(pb.GetBytes(32));
        }

        public void CambiarClave(int user, string anterior, string nueva)
        {
            string guardada = Actual(user).Clave;
            Exigir(VerificarClave(anterior, guardada), "La contraseña actual no coincide.");
            Exigir(nueva != anterior && nueva.Length >= 12 && nueva.Length <= 100 && nueva.Any(char.IsLetter) && nueva.Any(char.IsDigit), "Usa una clave distinta con 12 o más caracteres, letras y números.");
            string hash = CrearHash(nueva);
            new Argentina.AccesoDatos.SeguridadDAL().Clave(user, guardada, hash);
            Exigir(VerificarClave(nueva, Actual(user).Clave) && !ClavePendiente(user),
                "El cambio no quedo guardado. No cierres esta pantalla y consulta al administrador.");
        }

        public DataTable RestablecerClave(int usuario, int destino)
        {
            Rol(usuario, "Administrador");
            string temporal = "Aa1!" + Guid.NewGuid().ToString("N").Substring(0, 12);
            var cuenta = Panel(usuario, "Restablecer", destino, dato: CrearHash(temporal));
            var acceso = new DataTable();
            acceso.Columns.Add("Usuario");
            acceso.Columns.Add("ClaveTemporal");
            acceso.Rows.Add(cuenta.Rows[0]["Login"], temporal);
            return acceso;
        }

        public DataTable PrevisualizarCsv(int user, string csv)
        {
            Rol(user, "Administrador");
            var t = new DataTable();
            foreach (string c in new[]
            {
                "Dni",
                "Nombre",
                "Carrera",
                "Ciclo",
                "Seccion",
                "Turno",
                "Ingresante",
                "Correo"
            }

            )
                t.Columns.Add(c);
            var lines = csv.TrimStart('\uFEFF').Split(new[] { "\r\n", "\n" }, StringSplitOptions.RemoveEmptyEntries);
            Exigir(lines.Length >= 2 && lines.Length <= 501, "El archivo debe tener encabezado y hasta 500 alumnos.");
            Exigir((lines[0].Trim() == "Dni;Nombre;Carrera;Ciclo;Seccion;Turno;Ingresante" || lines[0].Trim() == "Dni;Nombre;Carrera;Ciclo;Seccion;Turno;Ingresante;Correo"), "Usa la plantilla CSV separada por punto y coma.");
            var carreras = Carreras(user);
            for (int i = 1; i < lines.Length; i++)
            {
                var x = lines[i].Split(';').Select(v => v.Trim()).ToArray();
                int ca, ci;
                if (x.Length == 7)
                    x = x.Concat(new[] { "" }).ToArray();
                if (x.Length == 8 && x[7].Length > 0)
                {
                    try
                    {
                        var mail = new System.Net.Mail.MailAddress(x[7]);
                        Exigir(mail.Address == x[7] && x[7].Length <= 254, "Correo inválido.");
                    }
                    catch
                    {
                        throw new ReglaException("Correo inválido en fila " + (i + 1));
                    }
                }

                Exigir((x.Length == 7 || x.Length == 8), "Fila " + (i + 1) + ": se requieren siete u ocho columnas según la plantilla.");
                Exigir(x[0].Length == 8 && x[0].All(char.IsDigit) && x[1].Length >= 3 && x[1].Length <= 150, "Fila " + (i + 1) + ": DNI o nombre inválido.");
                Exigir(int.TryParse(x[2], out ca) && carreras.Any(c => c.Id == ca) && int.TryParse(x[3], out ci), "Carrera o ciclo inválido.");
                ci = int.Parse(x[3]);
                Exigir(ci >= 1 && ci <= 6 && x[4].Length > 0 && x[4].Length <= 10 && (x[5] == "Diurno" || x[5] == "Nocturno") && (x[6] == "0" || x[6] == "1"), "Fila " + (i + 1) + ": verifica el perfil académico.");
                Exigir(x[6] != "1" || carreras.Single(c => c.Id == ca).AdmiteIngresantes, "La carrera solo admite continuidad.");
                Exigir(!t.AsEnumerable().Any(z => (string)z["Dni"] == x[0]), "DNI duplicado dentro del archivo.");
                t.Rows.Add(x);
            }

            return t;
        }

        public DataTable ImportarCsv(int user, DataTable tabla)
        {
            Rol(user, "Administrador");
            Exigir(tabla != null && tabla.Rows.Count > 0, "Previsualiza primero el archivo.");
            var xml = new XElement("filas");
            var accesos = new DataTable();
            accesos.Columns.Add("Usuario");
            accesos.Columns.Add("ClaveTemporal");
            foreach (DataRow x in tabla.Rows)
            {
                string login = "a" + x["Dni"], clave = "Aa1!" + Guid.NewGuid().ToString("N").Substring(0, 12);
                xml.Add(new XElement("f", new XAttribute("login", login), new XAttribute("nombre", x["Nombre"]), new XAttribute("dni", x["Dni"]), new XAttribute("carrera", x["Carrera"]), new XAttribute("ciclo", x["Ciclo"]), new XAttribute("seccion", x["Seccion"]), new XAttribute("turno", x["Turno"]), new XAttribute("ingresante", x["Ingresante"]), new XAttribute("clave", CrearHash(clave)), new XAttribute("correo", x["Correo"])));
                accesos.Rows.Add(login, clave);
            }

            dal.Importar(user, xml.ToString());
            return accesos;
        }

        public DataTable ListaTramites(int user)
        {
            Actual(user);
            return dal.Tramites(user);
        }

        public DataRow VerTramite(int user, int id)
        {
            Actual(user);
            var t = dal.Detalle("TramiteVer", user, id);
            Exigir(t.Rows.Count == 1, "Trámite no disponible.");
            return t.Rows[0];
        }

        public DataTable DocumentosTramite(int user, int id)
        {
            VerTramite(user, id);
            return dal.TramiteArchivos(user, id);
        }

        public DataTable HistoriaTramite(int user, int id)
        {
            VerTramite(user, id);
            return dal.Detalle("TramiteHistorial", user, id);
        }

        public Archivo DescargarTramite(int user, int id, int archivo)
        {
            VerTramite(user, id);
            var t = dal.TramiteArchivos(user, id, archivo);
            Exigir(t.Rows.Count == 1, "Archivo no disponible.");
            return new Archivo
            {
                Nombre = (string)t.Rows[0]["Nombre"],
                Contenido = (byte[])t.Rows[0]["Contenido"],
                Mime = "application/pdf"
            };
        }

        public int NuevoTramite(int user, string codigo, Archivo f, bool declaracion)
        {
            Rol(user, "Alumno");
            Exigir(declaracion, "Confirma que adjuntas los requisitos indicados.");
            ValidarArchivo(f, false);
            return dal.NuevoTramite(user, codigo, f);
        }

        public void AccionTramite(int user, int id, string accion, string texto, string operacion, DateTime? fecha, decimal monto, Archivo f)
        {
            Actual(user);
            Exigir(texto.Length <= 1000 && (operacion == null || operacion.Length <= 40), "Texto demasiado extenso.");
            if (f != null)
                ValidarArchivo(f, false);
            if (accion == "Voucher" || accion == "Corregir")
                Exigir(f != null, "Adjunta el PDF.");
            dal.TramiteAccion(user, id, accion, texto, operacion, fecha, monto, f);
        }

        public void Calendario(int user, string codigo, DateTime fecha, string texto)
        {
            Rol(user, "Administrador");
            Exigir(texto.Length <= 100, "Máximo 100 caracteres.");
            dal.Calendario(user, codigo, fecha, texto);
        }
    }
}
