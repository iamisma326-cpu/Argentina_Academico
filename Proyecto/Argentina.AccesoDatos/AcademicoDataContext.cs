using System;
using System.Data.Linq;
using System.Data.Linq.Mapping;
namespace Argentina.AccesoDatos
{
 public class AcademicoDataContext : DataContext
 {
 public AcademicoDataContext() : base(Repositorio.Cadena) {}
 public Table<UsuariosLinq> Usuarios { get { return GetTable<UsuariosLinq>(); } }
 public Table<EstudiantesLinq> Estudiantes { get { return GetTable<EstudiantesLinq>(); } }
 public Table<CarrerasLinq> Carreras { get { return GetTable<CarrerasLinq>(); } }
 }
[Table(Name="dbo.Usuarios")]
 public class UsuariosLinq
 {
[Column(DbType="Int NOT NULL IDENTITY", IsPrimaryKey=true, IsDbGenerated=true, CanBeNull=false)] public int Id { get; set; }
[Column(DbType="NVarChar(80) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Login { get; set; }
[Column(DbType="NVarChar(150) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Nombre { get; set; }
[Column(DbType="VarChar(20) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Rol { get; set; }
[Column(DbType="NVarChar(300) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Clave { get; set; }
[Column(DbType="Bit NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public bool Activo { get; set; }
[Column(DbType="DateTime2", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=true)] public DateTime? Bloqueo { get; set; }
[Column(DbType="Bit NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public bool CambiarClave { get; set; }
[Column(DbType="NVarChar(254)", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=true)] public string Correo { get; set; }
 }
[Table(Name="dbo.Estudiantes")]
 public class EstudiantesLinq
 {
[Column(DbType="Int NOT NULL IDENTITY", IsPrimaryKey=true, IsDbGenerated=true, CanBeNull=false)] public int Id { get; set; }
[Column(DbType="Int NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public int UsuarioId { get; set; }
[Column(DbType="Char(8) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Dni { get; set; }
[Column(DbType="Int NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public int CarreraId { get; set; }
[Column(DbType="Int NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public int Ciclo { get; set; }
[Column(DbType="NVarChar(10) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Seccion { get; set; }
[Column(DbType="NVarChar(20) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Turno { get; set; }
[Column(DbType="Bit NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public bool Ingresante { get; set; }
 }
[Table(Name="dbo.Carreras")]
 public class CarrerasLinq
 {
[Column(DbType="Int NOT NULL", IsPrimaryKey=true, IsDbGenerated=false, CanBeNull=false)] public int Id { get; set; }
[Column(DbType="NVarChar(150) NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public string Nombre { get; set; }
[Column(DbType="Bit NOT NULL", IsPrimaryKey=false, IsDbGenerated=false, CanBeNull=false)] public bool AdmiteIngresantes { get; set; }
 }
}