using System;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
namespace Argentina.PresentacionWeb
{
 public partial class CorreoCuenta : PaginaBase
 {
  protected TextBox Direccion; protected Label Mensaje; protected Literal Modo;
  readonly ServicioCorreoBLL servicio=new ServicioCorreoBLL();
  protected void Page_Load(object s,EventArgs e)
  {
   Modo.Text=ServicioCorreoBLL.ModoArchivo?"Modo de práctica: se guardan archivos de correo locales; no se envían a Internet.":"Envío por correo habilitado.";
   if(!IsPostBack) try { Direccion.Text=servicio.Obtener(Cuenta.Id); } catch(Exception ex) { Avisar(Mensaje,ex); }
  }
  protected void Guardar(object s,EventArgs e) { try { servicio.Guardar(Cuenta.Id,Direccion.Text.Trim()); Mensaje.Text="Correo guardado."; } catch(Exception ex) { Avisar(Mensaje,ex); } }
  protected void Probar(object s,EventArgs e) { try { servicio.Probar(Cuenta.Id); Mensaje.Text=ServicioCorreoBLL.ModoArchivo?"Prueba guardada en App_Data/Correos.":"El servidor SMTP aceptó el mensaje. Revisa también spam."; } catch(Exception) { Mensaje.Text="No se pudo completar la prueba. Revisa el correo guardado y la configuración SMTP."; } }
 }
}
