using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Mail;
using Argentina.AccesoDatos;
using Argentina.Entidades;
namespace Argentina.LogicaNegocio
{
 public class EstudianteLinqBLL
 {
  readonly AcademicoBLL seguridad = new AcademicoBLL();
  readonly EstudianteLinqDAL dal = new EstudianteLinqDAL();
  public List<EstudianteResumen> Listar(int actor, int carrera, string turno, string texto)
  {
   var rol = seguridad.Actual(actor).Rol;
   AcademicoBLL.Exigir(rol == "Administrador" || rol == "Secretaria", "Acceso no permitido.");
   AcademicoBLL.Exigir(texto.Length <= 150 && (turno == "" || turno == "Diurno" || turno == "Nocturno"), "Filtros inválidos.");
   return dal.Listar(carrera, turno, texto.Trim());
  }
  public string Registrar(int actor, string dni, string nombre, int carrera, int ciclo, string seccion, string turno, bool ingresante, string correo)
  {
   AcademicoBLL.Exigir(seguridad.Actual(actor).Rol == "Administrador", "Solo el administrador registra cuentas.");
   AcademicoBLL.Exigir(dni.Length == 8 && dni.All(c=>c>='0' && c<='9'), "El DNI debe tener ocho dígitos.");
   AcademicoBLL.Exigir(nombre.Trim().Length >= 3 && nombre.Length <= 150, "Verifica el nombre.");
   var seleccion = seguridad.Carreras(actor).SingleOrDefault(c=>c.Id == carrera);
   AcademicoBLL.Exigir(seleccion != null && (!ingresante || seleccion.AdmiteIngresantes), "Carrera no válida para este ingreso.");
   AcademicoBLL.Exigir(ciclo >= 1 && ciclo <= 6 && seccion.Trim().Length > 0 && seccion.Length <= 10 && (turno == "Diurno" || turno == "Nocturno"), "Verifica ciclo, sección y turno.");
   if (!string.IsNullOrWhiteSpace(correo))
   {
    MailAddress direccion;
    try { direccion = new MailAddress(correo); } catch (FormatException) { throw new ReglaException("Correo inválido."); }
    AcademicoBLL.Exigir(direccion.Address == correo && correo.Length <= 254, "Correo inválido.");
   }
   string temporal = "Aa1!"+Guid.NewGuid().ToString("N").Substring(0,12);
   dal.Registrar(dni, nombre.Trim(), carrera, ciclo, seccion.Trim(), turno, ingresante, correo, AcademicoBLL.CrearHash(temporal));
   return "Usuario: a"+dni+". Contraseña temporal: "+temporal+". Entrégala de forma privada; se muestra una sola vez.";
  }
 }
}
