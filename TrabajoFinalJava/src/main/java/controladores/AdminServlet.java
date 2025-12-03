package controladores;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import data.RepositorioDatos;
import modelos.Producto;
import modelos.Usuario;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private RepositorioDatos repo = RepositorioDatos.getInstance();

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// Ingreso solo para empleados
		Usuario user = (Usuario) request.getSession().getAttribute("userLogueado");
		if (user == null || !user.esEmpleado()) {
			response.sendRedirect("login"); 
			return;
		}

		String accion = request.getParameter("action");
		
		try {
			if ("eliminar".equals(accion)) {
				String idStr = request.getParameter("id");
				if (idStr != null) {
					repo.eliminarProducto(Integer.parseInt(idStr));
				}
			
				response.sendRedirect("admin");
				return;
			}	
			else if ("editar".equals(accion)) {
				String idStr = request.getParameter("id");
				if (idStr != null) {
					Producto p = repo.buscarProducto(Integer.parseInt(idStr));
					request.setAttribute("productoEditar", p);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}

		request.setAttribute("listaProductos", repo.getProductos());
		request.setAttribute("categoriasDisponibles", repo.getCategoriasDisponibles());
		request.setAttribute("historialVentas", repo.getTodasLasVentas());
		
		//Mando todo a la vista JSPP
		request.getRequestDispatcher("views/panel_admin.jsp").forward(request, response);
	}

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8"); 
		
		try {
			String nombre = request.getParameter("nombre");
			String descripcion = request.getParameter("descripcion"); 
			String precioStr = request.getParameter("precio");
			String stockStr = request.getParameter("stock");
			String imagen = request.getParameter("imagen");
			
			String categoriaSelect = request.getParameter("categoria");
			String categoriaNueva = request.getParameter("nuevaCategoria");
			String categoriaFinal;
			
			if(categoriaNueva != null && !categoriaNueva.trim().isEmpty()) {
				categoriaFinal = categoriaNueva.trim();
			} else {
				categoriaFinal = categoriaSelect;
			}
			
			boolean nombreVacio = (nombre == null || nombre.trim().isEmpty());
			boolean precioVacio = (precioStr == null || precioStr.trim().isEmpty());
			boolean stockVacio = (stockStr == null || stockStr.trim().isEmpty());
			boolean categoriaVacia = (categoriaFinal == null || categoriaFinal.trim().isEmpty());

			if (nombreVacio || precioVacio || stockVacio || categoriaVacia) {
				response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Todos los campos obligatorios deben estar completos.");
				return;
			}

			double precio;
			int stock;
			
			try {
				precio = Double.parseDouble(precioStr);
				stock = Integer.parseInt(stockStr);
			} catch (NumberFormatException e) {
				response.sendError(HttpServletResponse.SC_BAD_REQUEST, "El Precio y el Stock deben ser números válidos.");
				return;
			}

			if (precio < 0 || stock < 0) {
				response.sendError(HttpServletResponse.SC_BAD_REQUEST, "No se permiten valores negativos.");
				return;
			}
			
			String idStr = request.getParameter("id");
			int id = (idStr == null || idStr.isEmpty()) ? 0 : Integer.parseInt(idStr);
			
			if(imagen == null || imagen.isEmpty()) {
				imagen = "https://via.placeholder.com/300";
			}
			
			Producto p = new Producto(id, nombre, descripcion, precio, stock, categoriaFinal, imagen);
			repo.guardarProducto(p);

			response.sendRedirect("admin");
			
		} catch (IOException e) {
			throw e;
		} catch (Exception e) {
			e.printStackTrace();
			response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Error al procesar el producto.");
		}
	}
}