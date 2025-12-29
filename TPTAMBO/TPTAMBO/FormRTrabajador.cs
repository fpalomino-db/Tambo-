
using Datos;
using Negocio;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;


namespace TPTAMBO
{
    public partial class FormRTrabajador : Form
    {
        private NTrabajador nTrabajador = new NTrabajador();
        private static FormRTrabajador instancia = null;
        public static FormRTrabajador Windows_Unique()
        {
            if (instancia == null)
            {
                instancia = new FormRTrabajador();
                return instancia;
            }
            return instancia;
        }
        public FormRTrabajador()
        {
            InitializeComponent();
            MostrarTrabajadores(nTrabajador.ListarTodoFisico());
        }
        private void MostrarTrabajadores(List<Trabajador> trabajadores)
        {
            dgTrabajadores.DataSource = null;
            if (trabajadores.Count == 0)
            {
                return;
            }
            else
            {
                dgTrabajadores.DataSource = trabajadores;
            }
        }
        private bool EsCorreoValido(string correo)
        {
            string patron = @"^[^@\s]+@[^@\s]+\.[^@\s]+$";
            return System.Text.RegularExpressions.Regex.IsMatch(correo, patron);
        }
        private void btnRegistrar_Click(object sender, EventArgs e)
        {
            if (tbNombre.Text == "" || tbApellido.Text == "" || tbCorreo.Text == "" || tbNombreUsuario.Text == "" || tbPassword.Text == "")
            {
                MessageBox.Show("Ingrese los campos requeridos");
                return;
            }
            if (!EsCorreoValido(tbCorreo.Text))
            {
                MessageBox.Show("El correo electrónico no tiene un formato válido");
                return;
            }

            Trabajador trabajador = new Trabajador();
            trabajador.Nombre = tbNombre.Text;
            trabajador.Apellido = tbApellido.Text;
            trabajador.CorreoElectronico = tbCorreo.Text;
            trabajador.NombreUsuario = tbNombreUsuario.Text;
            trabajador.Contrasenia = tbPassword.Text;
            trabajador.UsuarioCreadorId = NTrabajador.trabajadorLogueado.idTrabajador;
            trabajador.FechaCreacion = DateTime.Now;
            trabajador.UsuarioModificacdorId = NTrabajador.trabajadorLogueado.idTrabajador;
            trabajador.FechaModificacion = DateTime.Now;

            int registrado = nTrabajador.Registrar(trabajador);
            if (registrado == -2)
            {
                MessageBox.Show("Nombre de usuario repetido!");
                return;
            }

            if (registrado == -1)
            {
                MessageBox.Show("Se produjo un error");
                return;
            }

            if (registrado > 0)
            {
                MessageBox.Show("Registrado correctamente");
            }
            MostrarTrabajadores(nTrabajador.ListarTodoFisico());
        }
        private void btnEliminarLogico_Click(object sender, EventArgs e)
        {
            if (dgTrabajadores.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione un trabajador");
                return;
            }
            int idTrabajador = int.Parse(dgTrabajadores.SelectedRows[0].Cells[0].Value.ToString());
            String mensaje = nTrabajador.EliminarLogico(idTrabajador);
            MessageBox.Show(mensaje);
            MostrarTrabajadores(nTrabajador.ListarTodoFisico());
        }
        private void btnEliminarFisico_Click(object sender, EventArgs e)
        {
            if (dgTrabajadores.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione un Trabajador");
                return;
            }
            int idTrabajador = int.Parse(dgTrabajadores.SelectedRows[0].Cells[0].Value.ToString());
            String mensaje = nTrabajador.EliminarFisico(idTrabajador);
            MessageBox.Show(mensaje);

            MostrarTrabajadores(nTrabajador.ListarTodoFisico());
        }
        private void FormRTrabajador_Load(object sender, EventArgs e)
        {

        }

        private void btnSalir_Click(object sender, EventArgs e)
        {
            this.Hide();
        }


        private void btnModificar_Click(object sender, EventArgs e)
        {
            if (dgTrabajadores.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione un Trabajador");
                return;
            }
            int idtrabajador = int.Parse(dgTrabajadores.SelectedRows[0].Cells[0].Value.ToString());

            if (tbNombre.Text == "" || tbApellido.Text == "" || tbCorreo.Text == "" || tbNombreUsuario.Text == "" || tbPassword.Text == "")
            {
                MessageBox.Show("Ingrese los campos requeridos");
                return;
            }
            Trabajador trabajador = new Trabajador();

            trabajador.idTrabajador = idtrabajador;
            trabajador.Nombre = tbNombre.Text;
            trabajador.Apellido = tbApellido.Text;
            trabajador.CorreoElectronico = tbCorreo.Text;
            trabajador.NombreUsuario = tbNombreUsuario.Text;
            trabajador.Contrasenia = tbPassword.Text;
            trabajador.UsuarioModificacdorId = NTrabajador.trabajadorLogueado.idTrabajador;
            trabajador.FechaModificacion = DateTime.Now;

            int registrado = nTrabajador.Modificar(trabajador);
            if (registrado == -2)
            {
                MessageBox.Show("Nombre de usuario repetido!");
                return;
            }

            if (registrado == -1)
            {
                MessageBox.Show("Se produjo un error");
                return;
            }

            if (registrado > 0)
            {
                MessageBox.Show("Modificado correctamente");
            }
            MostrarTrabajadores(nTrabajador.ListarTodoFisico());
        }
        private void dgTrabajadores_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            tbNombre.Text = dgTrabajadores.Rows[e.RowIndex].Cells["Nombre"].Value.ToString();
            tbApellido.Text = dgTrabajadores.Rows[e.RowIndex].Cells["Apellido"].Value.ToString();
            tbCorreo.Text = dgTrabajadores.Rows[e.RowIndex].Cells["CorreoElectronico"].Value.ToString();
            tbNombreUsuario.Text = dgTrabajadores.Rows[e.RowIndex].Cells["NombreUsuario"].Value.ToString();
            tbPassword.Text = dgTrabajadores.Rows[e.RowIndex].Cells["Contraseña"].Value.ToString();
        }
        private void dgTrabajadores_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }
    }
}
