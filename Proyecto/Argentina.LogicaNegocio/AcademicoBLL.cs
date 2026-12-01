using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using Argentina.AccesoDatos;
using Argentina.Entidades;

namespace Argentina.LogicaNegocio
{
    public partial class AcademicoBLL
    {
        readonly Repositorio dal = new Repositorio();
        public static void Exigir(bool condicion, string mensaje)
        {
            if (!condicion)
                throw new ReglaException(mensaje);
        }

        public Usuario Actual(int id)
        {
            var u = dal.Usuario(null, id);
            Exigir(u != null && u.Activo, "La cuenta no está habilitada.");
            return u;
        }

        void Rol(int id, params string[] roles)
        {
            Exigir(roles.Contains(Actual(id).Rol), "No tiene permiso para esta acción.");
        }

        public Usuario Ingresar(string login, string clave)
        {
            Exigir(!string.IsNullOrWhiteSpace(login) && login.Length <= 80 && clave != null && clave.Length <= 200, "Verifica usuario y contraseña.");
            var u = dal.Usuario(login.Trim());
            Exigir(u != null && u.Activo && (!u.Bloqueo.HasValue || u.Bloqueo.Value <= DateTime.UtcNow), "Credenciales no válidas o cuenta bloqueada temporalmente.");
            bool ok = VerificarClave(clave, u.Clave);
            dal.LoginResultado(u.Id, ok);
            Exigir(ok, "Credenciales no válidas o cuenta bloqueada temporalmente.");
            return u;
        }

        public static bool VerificarClave(string clave, string guardada)
        {
            try
            {
                var p = guardada.Split(':');
                int it = int.Parse(p[0]);
                if (it < 100000 || it > 1000000)
                    return false;
                byte[] esperado = Convert.FromBase64String(p[2]);
                using (var k = new Rfc2898DeriveBytes(clave, Convert.FromBase64String(p[1]), it, HashAlgorithmName.SHA256))
                {
                    var real = k.GetBytes(32);
                    if (esperado.Length != real.Length)
                        return false;
                    int diff = 0;
                    for (int i = 0; i < real.Length; i++)
                        diff |= real[i] ^ esperado[i];
                    return diff == 0;
                }
            }
            catch
            {
                return false;
            }
        }

        public List<Carrera> Carreras(int user)
        {
            Actual(user);
            return dal.Carreras();
        }

        public DataTable Perfil(int user)
        {
            Rol(user, "Alumno");
            return dal.Perfil(user);
        }

        public DataTable Periodo(int user)
        {
            Actual(user);
            return dal.Periodo();
        }

        public DataTable Bandeja(int user, Filtro f)
        {
            Actual(user);
            return dal.Lista("Bandeja", user, f);
        }

        public DataRow Ver(int user, int id)
        {
            Actual(user);
            var t = dal.Detalle("Ver", user, id);
            Exigir(t.Rows.Count == 1, "Expediente no disponible.");
            return t.Rows[0];
        }

        public DataTable Archivos(int user, int id)
        {
            Ver(user, id);
            return dal.Detalle("ArchivosListar", user, id);
        }

        public DataTable Historial(int user, int id)
        {
            Ver(user, id);
            return dal.Detalle("Historial", user, id);
        }

        public DataTable Seleccion(int user, int id)
        {
            Ver(user, id);
            return dal.Detalle("SeleccionListar", user, id);
        }

        public DataTable Oferta(int user, int id)
        {
            Rol(user, "Alumno");
            return dal.Detalle("Oferta", user, id);
        }

        public DataTable Fotos(int user, Filtro f)
        {
            Rol(user, "Secretaria");
            return dal.Lista("Fotos", user, f);
        }

        public Archivo Descargar(int user, int archivo)
        {
            Actual(user);
            var t = dal.Archivo(user, archivo);
            Exigir(t.Rows.Count == 1, "Archivo no disponible o acceso denegado.");
            var x = t.Rows[0];
            return new Archivo
            {
                Nombre = (string)x["Nombre"],
                Mime = (string)x["Mime"],
                Contenido = (byte[])x["Contenido"]
            };
        }

        public static Archivo ValidarArchivo(Archivo f, bool foto)
        {
            Exigir(f != null && f.Contenido != null && f.Contenido.Length > 0, "Selecciona un archivo.");
            Exigir(f.Contenido.Length <= (foto ? 2 : 5) * 1024 * 1024, "El archivo supera el tamaño permitido.");
            string ext = Path.GetExtension(f.Nombre ?? "").ToLowerInvariant();
            byte[] b = f.Contenido;
            if (foto)
            {
                bool png = b.Length >= 8 && b.Take(8).SequenceEqual(new byte[] { 137, 80, 78, 71, 13, 10, 26, 10 });
                bool jpg = b.Length >= 3 && b[0] == 255 && b[1] == 216 && b[2] == 255;
                Exigir((png && ext == ".png") || (jpg && (ext == ".jpg" || ext == ".jpeg")), "La fotografía debe ser JPG o PNG válido.");
                f.Mime = png ? "image/png" : "image/jpeg";
            }
            else
            {
                Exigir(ext == ".pdf" && b.Length >= 5 && System.Text.Encoding.ASCII.GetString(b, 0, 5) == "%PDF-", "Adjunta un PDF válido.");
                f.Mime = "application/pdf";
            }

            f.Nombre = Regex.Replace(Path.GetFileName(f.Nombre), @"[^\p{L}\p{N}._-]", "_");
            Exigir(f.Nombre.Length <= 150, "El nombre del archivo es demasiado largo.");
            return f;
        }

        public int Crear(int user, Archivo boleta, bool acepta)
        {
            Rol(user, "Alumno");
            Exigir(acepta, "Acepta el uso de tus documentos para este trámite.");
            return dal.Crear(user, ValidarArchivo(boleta, false));
        }

        public void Voucher(int user, int id, string op, DateTime fecha, decimal monto, string canal, Archivo f)
        {
            Rol(user, "Alumno");
            op = (op ?? "").Trim().ToUpperInvariant();
            Exigir(Regex.IsMatch(op, @"^[A-Z0-9-]{5,40}$"), "Operación: de 5 a 40 letras, números o guiones.");
            Exigir(canal == "Banco de la Nación" || canal == "Agente MultiRed", "Selecciona un canal válido.");
            Exigir(monto > 0 && monto < 1000000, "Importe inválido.");
            dal.Voucher(user, id, op, fecha, monto, canal, ValidarArchivo(f, false));
        }

        public void Validar(int user, int id, bool ok, string motivo, bool cotejo, bool boleta)
        {
            Rol(user, "Tesoreria");
            Exigir(!ok || (cotejo && boleta), "Confirma el cotejo bancario y la revisión de la boleta.");
            Exigir((ok || !string.IsNullOrWhiteSpace(motivo)) && (motivo ?? "").Length <= 1000, "Indica un motivo de hasta 1000 caracteres.");
            dal.Validar(user, id, ok, ok ? "" : motivo.Trim());
        }

        public void Completar(int user, int id, int[] unidades, Archivo foto)
        {
            Rol(user, "Alumno");
            Exigir(unidades != null && unidades.Length > 0 && unidades.Distinct().Count() == unidades.Length, "Selecciona unidades sin duplicados.");
            dal.Completar(user, id, unidades, ValidarArchivo(foto, true));
        }

        public void Resolver(int user, int id, string accion, string motivo, bool documentos, bool foto, bool academico)
        {
            Rol(user, "Secretaria");
            Exigir(new[] { "Confirmar", "Observar", "Rechazar" }.Contains(accion), "Acción no válida.");
            Exigir(accion != "Confirmar" || (documentos && foto && academico), "Confirma documentos, fotografía y requisitos académicos.");
            Exigir((accion == "Confirmar" || !string.IsNullOrWhiteSpace(motivo)) && (motivo ?? "").Length <= 1000, "Indica un motivo de hasta 1000 caracteres.");
            dal.Resolver(user, id, accion, accion == "Confirmar" ? "" : motivo.Trim());
        }

        public void Corregir(int user, int id, string clase, Archivo f)
        {
            Rol(user, "Alumno");
            Exigir(clase == "Foto" || clase == "Boleta", "Documento no admitido.");
            dal.Corregir(user, id, clase, ValidarArchivo(f, clase == "Foto"));
        }

        public void ReenviarCorrecciones(int usuario, int expediente)
        {
            Rol(usuario, "Alumno");
            dal.ReenviarCorrecciones(usuario, expediente);
        }

        public void Referencia(int user, int id, string texto)
        {
            Rol(user, "Secretaria");
            Exigir(!string.IsNullOrWhiteSpace(texto) && texto.Length <= 150, "Indica una referencia de hasta 150 caracteres.");
            dal.Referencia(user, id, texto.Trim());
        }

        public void Configurar(int user, DateTime inicio, DateTime fin, decimal tarifa)
        {
            Rol(user, "Administrador");
            Exigir(fin >= inicio && tarifa > 0 && tarifa < 1000000, "Verifica calendario y tarifa.");
            dal.Configurar(user, inicio, fin, tarifa);
        }

        public string Mensaje(Exception ex)
        {
            var sql = ex as SqlException;
            if (sql != null)
            {
                if (sql.Number == 51000)
                    return sql.Message;
                if (sql.Number == 2601 || sql.Number == 2627)
                    return "El registro ya existe. Actualiza la página.";
            }

            if (ex is ReglaException)
                return ex.Message;
            return "No se pudo completar la operación. Revisa la conexión o consulta al responsable.";
        }
    }
}
