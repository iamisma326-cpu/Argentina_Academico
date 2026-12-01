using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using Argentina.Entidades;

namespace Argentina.AccesoDatos
{
    // Acceso ADO.NET mediante Enterprise Library; las consultas de usuarios usan LINQ to SQL.
    public class Repositorio
    {
        public static string Cadena
        {
            get
            {
                return ConfigurationManager.ConnectionStrings["Academico"].ConnectionString;
            }
        }

        public static SqlParameter P(string n, SqlDbType t, object v, int size = 0)
        {
            var p = new SqlParameter(n, t);
            if (size != 0)
                p.Size = size;
            p.Value = v ?? DBNull.Value;
            return p;
        }

        public DataTable Consultar(string procedimiento, params SqlParameter[] parametros)
        {
            return SqlHelper.Consultar(Cadena, procedimiento, parametros);
        }
        public void Ejecutar(string procedimiento, params SqlParameter[] parametros)
        {
            SqlHelper.Ejecutar(Cadena, procedimiento, parametros);
        }

        public void ReenviarCorrecciones(int usuario, int expediente)
        {
            Ejecutar("ReenviarCorrecciones", P("@UsuarioId", SqlDbType.Int, usuario), P("@Id", SqlDbType.Int, expediente));
        }

        public Usuario Usuario(string login, int id = 0)
        {
            return new EstudianteLinqDAL().Usuario(login, id);
        }

        public void LoginResultado(int id, bool ok)
        {
            Ejecutar("LoginResultado", P("@Id", SqlDbType.Int, id), P("@Exito", SqlDbType.Bit, ok));
        }

        public List<Carrera> Carreras()
        {
            var lista = new List<Carrera>();
            using (var cn = new SqlConnection(Cadena))
            using (var cmd = new SqlCommand("CarrerasListar", cn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cn.Open();
                using (SqlDataReader dr = cmd.ExecuteReader())
                    while (dr.Read())
                        lista.Add(new Carrera { Id = dr.GetInt32(0), Nombre = dr.GetString(1), AdmiteIngresantes = dr.GetBoolean(2) });
            }

            return lista;
        }

        public DataTable Periodo()
        {
            return Consultar("PeriodoActual");
        }

        public DataTable Perfil(int user)
        {
            return Consultar("Perfil", P("@UsuarioId", SqlDbType.Int, user));
        }

        public DataTable Lista(string proc, int user, Filtro f)
        {
            return Consultar(proc, P("@UsuarioId", SqlDbType.Int, user), P("@Carrera", SqlDbType.Int, f.Carrera), P("@Turno", SqlDbType.NVarChar, f.Turno, 20), P("@Ciclo", SqlDbType.Int, f.Ciclo), P("@Seccion", SqlDbType.NVarChar, f.Seccion, 10), P("@Anio", SqlDbType.Int, f.Anio));
        }

        public DataTable Detalle(string proc, int user, int id)
        {
            return Consultar(proc, P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id));
        }

        public DataTable Archivo(int user, int id)
        {
            return Consultar("ArchivoLeer", P("@UsuarioId", SqlDbType.Int, user), P("@ArchivoId", SqlDbType.Int, id));
        }

        SqlParameter[] Adjuntos(Archivo f)
        {
            return new[]
            {
                P("@Nombre", SqlDbType.NVarChar, f.Nombre, 150),
                P("@Mime", SqlDbType.VarChar, f.Mime, 50),
                P("@Contenido", SqlDbType.VarBinary, f.Contenido, -1)
            };
        }

        public int Crear(int user, Archivo f)
        {
            return Convert.ToInt32(Consultar("Crear", P("@UsuarioId", SqlDbType.Int, user), P("@Nombre", SqlDbType.NVarChar, f.Nombre, 150), P("@Contenido", SqlDbType.VarBinary, f.Contenido, -1)).Rows[0][0]);
        }

        public void Voucher(int user, int id, string operacion, DateTime fecha, decimal monto, string canal, Archivo f)
        {
            var m = P("@Monto", SqlDbType.Decimal, monto);
            m.Precision = 10;
            m.Scale = 2;
            Ejecutar("Voucher", P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id), P("@Operacion", SqlDbType.NVarChar, operacion, 40), P("@Fecha", SqlDbType.Date, fecha), m, P("@Canal", SqlDbType.NVarChar, canal, 40), P("@Nombre", SqlDbType.NVarChar, f.Nombre, 150), P("@Contenido", SqlDbType.VarBinary, f.Contenido, -1));
        }

        public void Validar(int user, int id, bool ok, string motivo)
        {
            Ejecutar("ValidarPago", P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id), P("@Aprobar", SqlDbType.Bit, ok), P("@Motivo", SqlDbType.NVarChar, motivo, 1000));
        }

        public void Completar(int user, int id, int[] unidades, Archivo f)
        {
            var t = new DataTable();
            t.Columns.Add("Id", typeof(int));
            foreach (int u in unidades)
                t.Rows.Add(u);
            var ids = P("@Unidades", SqlDbType.Structured, t);
            ids.TypeName = "dbo.ListaIds";
            var args = new List<SqlParameter>
            {
                P("@UsuarioId", SqlDbType.Int, user),
                P("@Id", SqlDbType.Int, id),
                ids
            };
            args.AddRange(Adjuntos(f));
            Ejecutar("Completar", args.ToArray());
        }

        public void Resolver(int user, int id, string accion, string motivo)
        {
            Ejecutar("Resolver", P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id), P("@Accion", SqlDbType.VarChar, accion, 15), P("@Motivo", SqlDbType.NVarChar, motivo, 1000));
        }

        public void Corregir(int user, int id, string clase, Archivo f)
        {
            var args = new List<SqlParameter>
            {
                P("@UsuarioId", SqlDbType.Int, user),
                P("@Id", SqlDbType.Int, id),
                P("@Clase", SqlDbType.VarChar, clase, 15)
            };
            args.AddRange(Adjuntos(f));
            Ejecutar("Corregir", args.ToArray());
        }

        public void Referencia(int user, int id, string texto)
        {
            Ejecutar("Referencia", P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id), P("@Texto", SqlDbType.NVarChar, texto, 150));
        }

        public void Configurar(int user, DateTime inicio, DateTime fin, decimal tarifa)
        {
            var m = P("@Tarifa", SqlDbType.Decimal, tarifa);
            m.Precision = 10;
            m.Scale = 2;
            Ejecutar("ConfigurarPeriodo", P("@UsuarioId", SqlDbType.Int, user), P("@Inicio", SqlDbType.Date, inicio), P("@Fin", SqlDbType.Date, fin), m);
        }

        public DataTable Panel(int user, string operacion, int id = 0, string texto = "", string dato = "")
        {
            return Consultar("PanelDatos", P("@UsuarioId", SqlDbType.Int, user), P("@Operacion", SqlDbType.VarChar, operacion, 30), P("@Id", SqlDbType.Int, id), P("@Texto", SqlDbType.NVarChar, texto, 1000), P("@Dato", SqlDbType.NVarChar, dato, 300));
        }

        public void Importar(int user, string xml)
        {
            Ejecutar("ImportarAlumnos", P("@UsuarioId", SqlDbType.Int, user), P("@Filas", SqlDbType.Xml, xml));
        }

        public DataTable Tramites(int user)
        {
            return Consultar("TramitesLista", P("@UsuarioId", SqlDbType.Int, user));
        }

        public int NuevoTramite(int user, string codigo, Archivo f)
        {
            return Convert.ToInt32(Consultar("TramiteCrear", P("@UsuarioId", SqlDbType.Int, user), P("@Codigo", SqlDbType.VarChar, codigo, 10), P("@Nombre", SqlDbType.NVarChar, f.Nombre, 150), P("@Contenido", SqlDbType.VarBinary, f.Contenido, -1)).Rows[0][0]);
        }

        public void TramiteAccion(int user, int id, string accion, string texto, string operacion, DateTime? fecha, decimal monto, Archivo f)
        {
            var m = P("@Monto", SqlDbType.Decimal, monto);
            m.Precision = 10;
            m.Scale = 2;
            Ejecutar("TramiteActuar", P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id), P("@Accion", SqlDbType.VarChar, accion, 20), P("@Texto", SqlDbType.NVarChar, texto, 1000), P("@Operacion", SqlDbType.NVarChar, operacion, 40), P("@Fecha", SqlDbType.Date, fecha), m, P("@Nombre", SqlDbType.NVarChar, f == null ? null : f.Nombre, 150), P("@Contenido", SqlDbType.VarBinary, f == null ? null : f.Contenido, -1));
        }

        public DataTable TramiteArchivos(int user, int id, int archivo = 0)
        {
            return Consultar("TramiteDocumentos", P("@UsuarioId", SqlDbType.Int, user), P("@Id", SqlDbType.Int, id), P("@ArchivoId", SqlDbType.Int, archivo));
        }

        public void Calendario(int user, string codigo, DateTime fecha, string texto)
        {
            Ejecutar("CatalogoConfigurar", P("@UsuarioId", SqlDbType.Int, user), P("@Codigo", SqlDbType.VarChar, codigo, 10), P("@Fecha", SqlDbType.Date, fecha), P("@Texto", SqlDbType.NVarChar, texto, 100));
        }
    }
}
