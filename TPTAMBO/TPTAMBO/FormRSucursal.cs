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
    public partial class FormRSucursal : Form
    {
        private static FormRSucursal instancia = null;
        NSucursal nSucursal = new NSucursal();
        public static FormRSucursal Windows_Unique()
        {
            if (instancia == null)
            {
                instancia = new FormRSucursal();
                return instancia;
            }
            return instancia;
        }
        public FormRSucursal()
        {
            InitializeComponent();
            MostrarSucursales(nSucursal.ListarTodoFisico());
        }
        private void MostrarSucursales(List<Sucursal> sucursales)
        {
            dgSucursal.DataSource = null;
            if (sucursales.Count == 0)
            {
                return;
            }
            else
            {
                dgSucursal.DataSource = sucursales;
                dgSucursal.Columns["Boleta"].Visible = false;
                dgSucursal.Columns["Inventario"].Visible = false;
            }
        }
        private void btnRegistrar_Click(object sender, EventArgs e)
        {
            if (tbNombre.Text.Trim() == "" || tbDistrito.Text.Trim() == "")
            {
                MessageBox.Show("Ingrese los campos requeridos");
                return;
            }

            Sucursal sucursal = new Sucursal();
            sucursal.Nombre = tbNombre.Text.Trim();
            sucursal.Distrito = tbDistrito.Text.Trim();
            sucursal.Eliminado = false;
            sucursal.UsuarioCreadorId = NTrabajador.trabajadorLogueado.idTrabajador;
            sucursal.FechaCreacion = DateTime.Now;
            sucursal.UsuarioModificacdorId = NTrabajador.trabajadorLogueado.idTrabajador;
            sucursal.FechaModificacion = DateTime.Now;

            int registrado = nSucursal.Registrar(sucursal);
            if (registrado == -2)
            {
                MessageBox.Show("Nombre de la sucursal repetido!");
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

            MostrarSucursales(nSucursal.ListarTodoFisico());
        }
        private void FormRSucursal_Load(object sender, EventArgs e)
        {

        }

        private void btnSalir_Click(object sender, EventArgs e)
        {
            this.Hide();
        }

        private void dgSucursal_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void btnEliminarLogico_Click(object sender, EventArgs e)
        {
            if (dgSucursal.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione un sucursal");
                return;
            }
            int sucursalId = int.Parse(dgSucursal.SelectedRows[0].Cells[0].Value.ToString());
            String mensaje = nSucursal.EliminarLogico(sucursalId);
            MessageBox.Show(mensaje);

            MostrarSucursales(nSucursal.ListarTodoFisico());
        }

        private void btnEliminarFisico_Click(object sender, EventArgs e)
        {
            if (dgSucursal.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione un sucursal");
                return;
            }
            int sucursalId = int.Parse(dgSucursal.SelectedRows[0].Cells[0].Value.ToString());
            String mensaje = nSucursal.EliminarFisico(sucursalId);
            MessageBox.Show(mensaje);

            MostrarSucursales(nSucursal.ListarTodoFisico());
        }

        private void btnModificar_Click(object sender, EventArgs e)
        {
            if (dgSucursal.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione un sucursal");
                return;
            }
            int sucursalId = int.Parse(dgSucursal.SelectedRows[0].Cells[0].Value.ToString());

            if (tbNombre.Text.Trim() == "" || tbDistrito.Text.Trim() == "")
            {
                MessageBox.Show("Ingrese los campos requeridos");
                return;
            }

            Sucursal sucursal = new Sucursal();
            sucursal.idSucursal = sucursalId;
            sucursal.Nombre = tbNombre.Text.Trim();
            sucursal.Distrito = tbDistrito.Text.Trim();
            sucursal.Eliminado = false;
            sucursal.UsuarioModificacdorId = NTrabajador.trabajadorLogueado.idTrabajador;
            sucursal.FechaModificacion = DateTime.Now;

            int registrado = nSucursal.Modificar(sucursal);
            if (registrado == -2)
            {
                MessageBox.Show("Nombre de la sucursal repetido!");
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

            MostrarSucursales(nSucursal.ListarTodoFisico());
        }

        private void dgSucursal_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex >= 0)
            {
                // Verificar que las celdas "Nombre" y "Distrito" no tengan valores nulos o vacíos
                if (dgSucursal.Rows[e.RowIndex].Cells["Nombre"].Value != null &&
                    dgSucursal.Rows[e.RowIndex].Cells["Distrito"].Value != null)
                {
                    // Asignar valores a los TextBox si las celdas no son nulas
                    tbNombre.Text = dgSucursal.Rows[e.RowIndex].Cells["Nombre"].Value.ToString();
                    tbDistrito.Text = dgSucursal.Rows[e.RowIndex].Cells["Distrito"].Value.ToString();
                }
                else
                {
                    // Mostrar un mensaje de advertencia si alguna celda está vacía
                    MessageBox.Show("La fila seleccionada no tiene un valor válido en las celdas 'Nombre' o 'Distrito'.");
                }
            }
            else
            {
                // Mensaje por si se selecciona algo fuera de las filas válidas
                MessageBox.Show("Seleccione una fila válida.");
            }
        }
    }
}
