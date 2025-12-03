<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Divina Beauty - Acceso</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
			background: url("img/fonDePantalla.jpg") no-repeat center center fixed;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .card {
            border: none;
            border-radius: 15px;
            box-shadow: 0 10px 20px rgba(199, 21, 133, 0.1);
        }
        .btn-primary {
            background-color: #C71585; 
            border-color: #C71585;
            font-weight: bold;
        }
        .btn-primary:hover {
            background-color: #DAA520; 
            border-color: #DAA520;
        }
        .title-logo {
            color: #C71585;
            font-family: 'Playfair Display', serif;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-md-4">
                <div class="card p-4">
                    <div class="card-body">
                        <h2 class="text-center mb-4 title-logo">Divina Beauty &#10024;</h2>
                        
                        <c:if test="${not empty error}">
                            <div class="alert alert-danger text-center" role="alert">
                                ${error}
                            </div>
                        </c:if>
                        
                        <c:if test="${param.msg == 'registro_exito'}">
                            <div class="alert alert-success text-center" role="alert">
                                Cuenta creada con éxito. ¡Inicia sesión!
                            </div>
                        </c:if>

                        <c:choose>
                            <c:when test="${requestScope.isRegistro}">
                                <h4 class="text-center mb-3 text-secondary">Crear Cuenta</h4>
                                <form action="login" method="post">
                                    <input type="hidden" name="action" value="registro">
                                    <div class="mb-3">
                                        <label class="form-label text-muted">DNI</label>
                                        <input type="text" name="dni" class="form-control" placeholder="Ej: 99888777" required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label text-muted">Usuario</label>
                                        <input type="text" name="user" class="form-control" placeholder="Ej: miusuario" required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label text-muted">Contraseña</label>
                                        <input type="password" name="pass" class="form-control" placeholder="Contraseña" required>
                                    </div>
                                    <button type="submit" class="btn btn-primary w-100 py-2">Registrarme</button>
                                </form>
                                <div class="mt-3 text-center">
                                    <a href="login" class="text-secondary small">¿Ya tienes cuenta? Inicia Sesión</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <h4 class="text-center mb-3 text-secondary">Ingresar</h4>
                                <form action="login" method="post">
                                    <div class="mb-3">
                                        <label class="form-label text-muted">Usuario</label>
                                        <input type="text" name="user" class="form-control" placeholder="Ej: cliente" required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label text-muted">Contraseña</label>
                                        <input type="password" name="pass" class="form-control" placeholder="Ej: 1234" required>
                                    </div>
                                    <button type="submit" class="btn btn-primary w-100 py-2">Ingresar</button>
                                </form>
                                <div class="mt-3 text-center">
                                    <a href="login?action=registro" class="text-secondary small">¿No tienes cuenta? Crear Cuenta</a>
                                </div>
                                <div class="mt-4 text-muted text-center small">
                                    <p>Admin: admin / admin <br> Cliente: cliente / 1234</p>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>