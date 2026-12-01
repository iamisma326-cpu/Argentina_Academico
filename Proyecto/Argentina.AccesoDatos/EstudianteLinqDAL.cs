using System;
using System.Collections.Generic;
using System.Linq;
using Argentina.Entidades;
namespace Argentina.AccesoDatos
{
 public class EstudianteLinqDAL
 {
  public Usuario Usuario(string login, int id)
  {
   using (var db = new AcademicoDataContext())
   {
    var u = id > 0 ? db.Usuarios.SingleOrDefault(x => x.Id == id) : db.Usuarios.SingleOrDefault(x => x.Login == login);
    if (u == null) return null;
    return new Usuario { Id=u.Id, Login=u.Login, Nombre=u.Nombre, Rol=u.Rol, Clave=u.Clave, Activo=u.Activo, Bloqueo=u.Bloqueo };
   }
  }
  public List<EstudianteResumen> Listar(int carrera, string turno, string texto)
  {
   using (var db = new AcademicoDataContext())
   {
    var consulta = from e in db.Estudiantes
                   join u in db.Usuarios on e.UsuarioId equals u.Id
                   join c in db.Carreras on e.CarreraId equals c.Id
                   where (carrera == 0 || e.CarreraId == carrera)
                     && (turno == "" || e.Turno == turno)
                     && (texto == "" || u.Nombre.Contains(texto) || e.Dni.Contains(texto))
                   orderby u.Nombre
                   select new EstudianteResumen { Dni=e.Dni, Nombre=u.Nombre, Carrera=c.Nombre, Ciclo=e.Ciclo, Seccion=e.Seccion, Turno=e.Turno };
    return consulta.ToList();
   }
  }
  public void Registrar(string dni, string nombre, int carrera, int ciclo, string seccion, string turno, bool ingresante, string correo, string hash)
  {
   using (var db = new AcademicoDataContext())
   {
    // Una transacción conserva juntos la cuenta y el perfil académico.
    db.Connection.Open();
    using (var transaccion = db.Connection.BeginTransaction())
    {
     db.Transaction = transaccion;
     if (db.Usuarios.Any(x=>x.Login == "a"+dni) || db.Estudiantes.Any(x=>x.Dni == dni))
      throw new ReglaException("Ya existe un estudiante con ese DNI.");
     var usuario = new UsuariosLinq { Login="a"+dni, Nombre=nombre, Rol="Alumno", Clave=hash, Activo=true, CambiarClave=true, Correo=correo };
     db.Usuarios.InsertOnSubmit(usuario);
     db.SubmitChanges();
     db.Estudiantes.InsertOnSubmit(new EstudiantesLinq { UsuarioId=usuario.Id, Dni=dni, CarreraId=carrera, Ciclo=ciclo, Seccion=seccion, Turno=turno, Ingresante=ingresante });
     db.SubmitChanges();
     transaccion.Commit();
    }
   }
  }
 }
}
