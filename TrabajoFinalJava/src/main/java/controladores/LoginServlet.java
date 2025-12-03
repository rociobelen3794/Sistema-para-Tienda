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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
    private RepositorioDatos repo = RepositorioDatos.getInstance(); 

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        if (request.getParameter("logout") != null) {
            request.getSession().invalidate();
        }
        
        if ("registro".equals(request.getParameter("action"))) {
            request.setAttribute("isRegistro", true);
        }
        
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("registro".equals(action)) {
        	// Creación del nuevo usuario (cliente)
            String dni = request.getParameter("dni");
            String nombreUsuario= request.getParameter("user");
            String contrasenia = request.getParameter("pass");
            
            if (dni == null || dni.trim().isEmpty() || nombreUsuario == null || nombreUsuario.trim().isEmpty() || contrasenia == null || contrasenia.trim().isEmpty()) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Todos los campos (DNI, Usuario, Contraseña) son obligatorios.");
                return;
            }
            
            Usuario nuevoUsuario = repo.crearUsuario(dni, nombreUsuario, contrasenia);
            
            if (nuevoUsuario != null) {
                response.sendRedirect("login?msg=registro_exito");
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "El DNI o el nombre de usuario ya se encuentran registrados.");
            }
            
        } else {
        	// Login
            String nombreUsuario = request.getParameter("user");
            String contrasenia = request.getParameter("pass");

            Usuario usuario = repo.buscarUsuario(nombreUsuario, contrasenia);

            if (usuario != null) { 
                HttpSession session = request.getSession();
                session.setAttribute("userLogueado", usuario);
                
             // Redirección según el rol
                if (usuario.esEmpleado()) {
                    response.sendRedirect("admin");
                } else {
                    response.sendRedirect("tienda");
                }
            } else {
                request.setAttribute("error", "Credenciales inválidas");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        }
    }
}
