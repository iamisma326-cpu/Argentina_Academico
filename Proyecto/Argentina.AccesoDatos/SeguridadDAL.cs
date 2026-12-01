using System.Data;
namespace Argentina.AccesoDatos
{
 public class SeguridadDAL
 {
  readonly Repositorio dal = new Repositorio();
  public DataTable Correo(int id, string correo=null, bool guardar=false)
  { return dal.Consultar("dbo.CorreoCuenta", Repositorio.P("@UsuarioId",SqlDbType.Int,id), Repositorio.P("@Correo",SqlDbType.NVarChar,correo,254), Repositorio.P("@Guardar",SqlDbType.Bit,guardar)); }
  public bool Solicitar(string login,string correo,string token)
  { return dal.Consultar("dbo.RecuperacionCrear",Repositorio.P("@Login",SqlDbType.NVarChar,login,80),Repositorio.P("@Correo",SqlDbType.NVarChar,correo,254),Repositorio.P("@TokenHash",SqlDbType.Char,token,64)).Rows.Count>0; }
  public void Recuperar(string token,string hash)
  { dal.Ejecutar("dbo.RecuperacionAplicar",Repositorio.P("@TokenHash",SqlDbType.Char,token,64),Repositorio.P("@Nueva",SqlDbType.NVarChar,hash,300)); }
  public void Clave(int id,string anterior,string nueva)
  { dal.Ejecutar("dbo.ClaveActualizar",Repositorio.P("@UsuarioId",SqlDbType.Int,id),Repositorio.P("@Anterior",SqlDbType.NVarChar,anterior,300),Repositorio.P("@Nueva",SqlDbType.NVarChar,nueva,300)); }
 }
}
