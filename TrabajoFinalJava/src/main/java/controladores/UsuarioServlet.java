package controladores;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import data.RepositorioDatos;
import modelos.Usuario;

@WebServlet("/perfil")
public class UsuarioServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private RepositorioDatos repo = RepositorioDatos.getInstance();
	
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		HttpSession session = request.getSession();
		Usuario user = (Usuario) session.getAttribute("userLogueado");

		if(user == null) {	
			response.sendRedirect("login");	
			return;
		}
		
		String action = request.getParameter("action");
		
		//Busca el DNI para hacer la transferencia
		if ("buscarDNI".equals(action)) {

		    response.setContentType("application/json");
		    response.setCharacterEncoding("UTF-8");

		    String dni = request.getParameter("dni");

		    if (dni == null || dni.trim().isEmpty()) {
		        response.getWriter().write("{\"error\": true, \"message\": \"DNI vacío\"}");
		        return;
		    }

		    dni = dni.trim();

		    try {
		        Usuario destino = repo.buscarUsuarioPorDNI(dni);

		        if (destino == null) {
		            response.getWriter().write(
		                String.format("{\"error\": true, \"message\": \"Usuario inexistente\", \"dni_recibido\": \"%s\"}", dni)
		            );
		            return;
		        }

		        if (destino.getId() == user.getId()) {
		            response.getWriter().write(
		                "{\"error\": true, \"message\": \"No puedes transferirte a tu propia cuenta.\"}"
		            );
		            return;
		        }

		        response.getWriter().write(
		            String.format("{\"username\": \"%s\"}", destino.getUsername())
		        );

		    } catch (Exception e) {
		        e.printStackTrace();
		        response.getWriter().write(
		            "{\"error\": true, \"message\": \"Error interno del servidor.\"}"
		        );
		    }

		    return;
		}


		Usuario userActualizado = repo.buscarUsuarioPorId(user.getId());
		session.setAttribute("userLogueado", userActualizado);

		request.setAttribute("historial", repo.getVentasPorUsuario(user.getId()));
		
		request.getRequestDispatcher("views/perfil.jsp").forward(request, response);
	}

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		Usuario user = (Usuario) request.getSession().getAttribute("userLogueado");
		if(user == null) {	
			response.sendRedirect("login");	
			return;	
		}
		
		String accion = request.getParameter("accion");
		String montoStr = request.getParameter("monto");
		double monto;

		if (montoStr == null || montoStr.trim().isEmpty()) {
			 response.sendRedirect("perfil?error=monto_obligatorio");
			 return;
		}
		
		try {
			monto = Double.parseDouble(montoStr.replace(",", "."));
		} catch (NumberFormatException e) {
			response.sendRedirect("perfil?error=formato_invalido");
			return;
		}

		if (monto <= 0) {
			response.sendRedirect("perfil?error=monto_no_positivo");
			return;
		}

		try {
			if ("cargar".equals(accion)) {
				user.setBilletera(user.getBilletera() + monto);
				
				response.sendRedirect("perfil?msg=carga_exito");
				
			} else if ("transferir".equals(accion)) {
				String dniDestino = request.getParameter("dniDestino");	
				
				if (dniDestino == null || dniDestino.trim().isEmpty()) {
					 response.sendRedirect("perfil?error=dni_obligatorio");
					 return;
				}
				
				repo.transferirSaldoPorDNI(user.getId(), dniDestino, monto);
				
				request.getSession().setAttribute("userLogueado", repo.buscarUsuarioPorId(user.getId()));
				
				response.sendRedirect("perfil?msg=transferencia_exito");
			} else {
				response.sendRedirect("perfil?error=accion_no_reconocida");
			}
		} catch (Exception e) {
			// Manejo los erores
			String mensaje = e.getMessage();
			String errorParam = "error_general";
			
			if (mensaje != null) {
				if (mensaje.contains("no encontrado")) {
					errorParam = "dni_inexistente";
				} else if (mensaje.contains("propio DNI")) {
					errorParam = "transferencia_propia";
				} else if (mensaje.contains("Saldo insuficiente")) {
					errorParam = "saldo_insuficiente";
				}
			}
			
			response.sendRedirect("perfil?error=" + errorParam);
		}
	}
}