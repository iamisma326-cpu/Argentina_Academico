using System;
using System.Configuration;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;
using Argentina.AccesoDatos;
using Argentina.Entidades;
namespace Argentina.LogicaNegocio
{
 public class ServicioCorreoBLL
 {
  readonly SeguridadDAL dal = new SeguridadDAL();
  public static bool ModoArchivo { get { return ConfigurationManager.AppSettings["ModoCorreo"] != "SMTP"; } }
  public string Obtener(int usuario) { new AcademicoBLL().Actual(usuario); return Convert.ToString(dal.Correo(usuario).Rows[0]["Correo"]); }
  public void Guardar(int usuario,string correo)
  {
   new AcademicoBLL().Actual(usuario); ValidarCorreo(correo); dal.Correo(usuario,correo,true);
  }
  public void Probar(int usuario)
  {
   string correo=Obtener(usuario); ValidarCorreo(correo);
   Enviar(correo,"Prueba de notificaciones", "Esta es una prueba solicitada desde tu cuenta del IESTP Argentina.");
  }
  public void NotificarAcceso(int usuario)
  {
   // Un servidor de correo fuera de servicio no impide entrar al portal.
   try
   {
    string correo=Obtener(usuario);
    if (!string.IsNullOrWhiteSpace(correo)) Enviar(correo,"Inicio de sesión", "Se registró un acceso a tu cuenta: "+DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm")+" UTC.");
   }
   catch (Exception ex) { Trace.TraceError("Notificación no enviada: "+ex.GetType().Name); }
  }
  static void ValidarCorreo(string correo)
  {
   try
   {
    AcademicoBLL.Exigir(!string.IsNullOrWhiteSpace(correo) && correo.Length<=254 && new MailAddress(correo).Address==correo,"Correo inválido.");
   }
   catch (FormatException) { throw new ReglaException("Correo inválido."); }
  }
  public void Enviar(string destino,string asunto,string texto)
  {
   ValidarCorreo(destino);
   using(var mensaje=new MailMessage())
   using(var smtp=new SmtpClient())
   {
    mensaje.To.Add(destino); mensaje.Subject=asunto; mensaje.Body=texto;
    mensaje.SubjectEncoding=Encoding.UTF8; mensaje.BodyEncoding=Encoding.UTF8;
    smtp.Timeout=5000;
    if (ModoArchivo)
    {
     // Prueba local: crea .eml sin enviar mensajes a terceros.
     string carpeta=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"App_Data","Correos");
     Directory.CreateDirectory(carpeta);
     smtp.DeliveryMethod=SmtpDeliveryMethod.SpecifiedPickupDirectory;
     smtp.PickupDirectoryLocation=carpeta; smtp.EnableSsl=false;
    }
    smtp.Send(mensaje);
   }
  }
  static string Resumen(string token)
  {
   using(var sha=SHA256.Create()) return BitConverter.ToString(sha.ComputeHash(Encoding.UTF8.GetBytes(token))).Replace("-","");
  }
  public void SolicitarRecuperacion(string login,string correo)
  {
   // La respuesta pública no revela si existe una cuenta.
   if (string.IsNullOrWhiteSpace(login) || login.Length>80 || string.IsNullOrWhiteSpace(correo) || correo.Length>254) return;
   byte[] bytes=new byte[32]; using(var rng=RandomNumberGenerator.Create()) rng.GetBytes(bytes);
   string token=BitConverter.ToString(bytes).Replace("-","");
   if(dal.Solicitar(login.Trim(),correo.Trim(),Resumen(token)))
   {
    try { Enviar(correo,"Recuperar acceso", "Tu código de recuperación es: "+token+"\nVence en 15 minutos y solo puede utilizarse una vez. Pégalo en Recuperar contraseña del portal."); }
    catch(Exception ex) { Trace.TraceError("Recuperación no enviada: "+ex.GetType().Name); }
   }
  }
  public void Recuperar(string codigo,string nueva)
  {
   AcademicoBLL.Exigir(codigo.Length==64 && codigo.All(Uri.IsHexDigit),"Código inválido.");
   AcademicoBLL.Exigir(nueva.Length>=12 && nueva.Length<=100 && nueva.Any(char.IsLetter) && nueva.Any(char.IsDigit),"Usa de 12 a 100 caracteres, con letras y números.");
   dal.Recuperar(Resumen(codigo.ToUpperInvariant()),AcademicoBLL.CrearHash(nueva));
  }
 }
}
