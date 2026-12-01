using System;
using System.Web.UI.WebControls;
using Argentina.LogicaNegocio;
namespace Argentina.PresentacionWeb
{
 public partial class Estudiantes : PaginaBase
 {
  protected Label Mensaje;
  protected DropDownList CarreraFiltro, TurnoFiltro, Carrera, Ciclo, Turno;
  protected TextBox Texto, Dni, Nombre, Correo, Seccion;
  protected CheckBox Ingresante;
  protected GridView Lista;
  protected Panel Registro;
  readonly EstudianteLinqBLL estudiantes = new EstudianteLinqBLL();
  protected void Page_Load(object sender, EventArgs e)
  {
   Solo("Administrador", "Secretaria");
   Registro.Visible = Cuenta.Rol == "Administrador";
   if (!IsPostBack)
   {
    try
    {
     var carreras = bll.Carreras(Cuenta.Id);
     foreach (var lista in new[] { CarreraFiltro, Carrera })
     { lista.DataSource = carreras; lista.DataTextField="Nombre"; lista.DataValueField="Id"; lista.DataBind(); }
     CarreraFiltro.Items.Insert(0,new ListItem("Todas", "0")); Cargar();
    }
    catch (Exception ex) { Avisar(Mensaje,ex); }
   }
  }
  void Cargar() { Lista.DataSource = estudiantes.Listar(Cuenta.Id,int.Parse(CarreraFiltro.SelectedValue),TurnoFiltro.SelectedValue,Texto.Text); Lista.DataBind(); }
  protected void Buscar(object sender, EventArgs e) { try { Lista.PageIndex=0; Cargar(); } catch(Exception ex) { Avisar(Mensaje,ex); } }
  protected void Paginar(object sender, GridViewPageEventArgs e) { try { Lista.PageIndex=e.NewPageIndex; Cargar(); } catch(Exception ex) { Avisar(Mensaje,ex); } }
  protected void Registrar(object sender, EventArgs e)
  {
   try
   {
    Mensaje.Text = E(estudiantes.Registrar(Cuenta.Id,Dni.Text,Nombre.Text,int.Parse(Carrera.SelectedValue),int.Parse(Ciclo.SelectedValue),Seccion.Text,Turno.SelectedValue,Ingresante.Checked,Correo.Text.Trim()));
    Dni.Text=Nombre.Text=Correo.Text=Seccion.Text=""; Ingresante.Checked=false; Cargar();
   }
   catch(Exception ex) { Avisar(Mensaje,ex); }
  }
 }
}
