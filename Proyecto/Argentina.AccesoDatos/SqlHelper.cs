using System.Data;
using System.Data.SqlClient;
using Microsoft.Practices.EnterpriseLibrary.Data.Sql;
namespace Argentina.AccesoDatos
{
    // Adaptador propio: reutiliza Enterprise Library 6, biblioteca de Microsoft.
    public static class SqlHelper
    {
        public static DataTable Consultar(string cadena, string procedimiento, params SqlParameter[] parametros)
        {
            var db = new SqlDatabase(cadena);
            using (var cmd = db.GetStoredProcCommand(procedimiento))
            {
                cmd.Parameters.AddRange(parametros);
                var datos = db.ExecuteDataSet(cmd);
                return datos.Tables.Count == 0 ? new DataTable() : datos.Tables[0];
            }
        }
        public static void Ejecutar(string cadena, string procedimiento, params SqlParameter[] parametros)
        {
            var db = new SqlDatabase(cadena);
            using (var cmd = db.GetStoredProcCommand(procedimiento))
            {
                cmd.Parameters.AddRange(parametros);
                db.ExecuteNonQuery(cmd);
            }
        }
    }
}
