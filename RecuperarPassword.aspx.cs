using System;
using System.Web.UI;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
namespace Argentina.PresentacionWeb
{
 public partial class RecuperarPassword : Page
 {
  protected Label Mensaje; protected TextBox Usuario,Correo,Codigo,Nueva,Confirmar;
  readonly ServicioCorreoBLL servicio=new ServicioCorreoBLL();
  protected override void OnInit(EventArgs e) { base.OnInit(e); ViewStateUserKey=Session.SessionID; }
  protected void Solicitar(object s,EventArgs e)
  {
   try { servicio.SolicitarRecuperacion(Usuario.Text,Correo.Text); Mensaje.Text="Si los datos coinciden y no solicitaste otro código durante el último minuto, se procesará la recuperación. Si no recibes el mensaje, contacta al administrador."; }
   catch(Exception) { Mensaje.Text="No se pudo procesar la solicitud. Contacta al administrador."; }
  }
  protected void Guardar(object s,EventArgs e)
  {
   try { AcademicoBLL.Exigir(Nueva.Text==Confirmar.Text,"Las contraseñas no coinciden."); servicio.Recuperar(Codigo.Text.Trim(),Nueva.Text); Mensaje.Text="Contraseña guardada. Ya puedes iniciar sesión."; Codigo.Text=Nueva.Text=Confirmar.Text=""; }
   catch(Exception ex) { Mensaje.Text=Server.HtmlEncode(new AcademicoBLL().Mensaje(ex)); }
  }
 }
}
