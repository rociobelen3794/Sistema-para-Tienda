<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Divina Beauty - Catálogo</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .navbar { background-color: #fff; border-bottom: 3px solid #DAA520; }
        .navbar-brand { color: #C71585 !important; font-size: 1.5rem; font-weight: bold; }
        .btn-primary { background-color: #C71585; border: none; }
        .btn-primary:hover { background-color: #a0106b; }
        .text-price { color: #DAA520; font-weight: bold; font-size: 1.2rem; }
        .card { border: none; transition: transform 0.2s; box-shadow: 0 4px 6px rgba(0,0,0,0.05); }
        .card:hover { transform: translateY(-5px); box-shadow: 0 10px 15px rgba(199, 21, 133, 0.15); }
        .badge-cat { background-color: #ffe6f2; color: #C71585; font-size: 0.8rem; padding: 5px 10px; border-radius: 20px; }
        .img-product { height: 200px; object-fit: cover; border-top-left-radius: 5px; border-top-right-radius: 5px; }
        .alert-floating { position: fixed; top: 80px; right: 20px; z-index: 1000; box-shadow: 0 4px 10px rgba(0,0,0,0.2); }
    </style>
</head>
<body class="bg-light">
    <c:if test="${param.msg == 'agregado'}">
        <div class="alert alert-success alert-dismissible fade show alert-floating" role="alert">
            <i class="fas fa-check-circle me-2"></i> <strong>¡Producto agregado correctamente!</strong>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <nav class="navbar navbar-expand-lg navbar-light shadow-sm p-3 mb-4">
        <div class="container">
            <a class="navbar-brand" href="tienda"><i class="fas fa-gem me-2"></i>Divina Beauty</a>
            <div class="d-flex align-items-center">
                <span class="me-3 text-muted">Hola, <strong>${userLogueado.username}</strong> <span class="text-success">(${userLogueado.billeteraFormateada})</span></span>
                <a href="perfil" class="btn btn-outline-secondary btn-sm me-2 rounded-pill px-3">Mi Perfil</a>
                <a href="tienda?action=carrito" class="btn btn-primary btn-sm rounded-pill px-3 position-relative">
                    <i class="fas fa-shopping-bag"></i> Carrito
                </a>
                <a href="login?logout=true" class="btn btn-link text-danger ms-2"><i class="fas fa-sign-out-alt"></i></a>
            </div>
        </div>
    </nav>

    <div class="container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2 class="text-secondary">Nuestros Productos</h2>
            <form action="tienda" method="get" class="d-flex">
                <select name="categoria" class="form-select me-2" style="width: 200px; border-color: #C71585;">
                    <option value="Todas">Todas las categorías</option>
                    <option value="Labios" ${catSeleccionada == 'Labios' ? 'selected' : ''}>Labios</option>
                    <option value="Ojos" ${catSeleccionada == 'Ojos' ? 'selected' : ''}>Ojos</option>
                    <option value="Rostro" ${catSeleccionada == 'Rostro' ? 'selected' : ''}>Rostro</option>
                    <option value="Skincare" ${catSeleccionada == 'Skincare' ? 'selected' : ''}>Skincare</option>
                </select>
                <button type="submit" class="btn btn-outline-danger">Filtrar</button>
            </form>
        </div>

        <div class="row">
            <c:forEach items="${productos}" var="p">
                <div class="col-md-3 mb-4">
                    <div class="card h-100">
                        <img src="${p.imagen}" class="card-img-top img-product" alt="${p.nombre}">
                        <div class="card-body d-flex flex-column">
                            <div class="mb-2">
                                <span class="badge-cat">${p.categoria}</span>
                            </div>
                            <h5 class="card-title text-dark">${p.nombre}</h5>
                            <p class="card-text text-muted small flex-grow-1">${p.descripcion}</p>
                            <div class="d-flex justify-content-between align-items-center mt-3">
                                <span class="text-price">${p.precioFormateado}</span>
                            </div>
                            
                            <div class="mt-3">
                                <c:choose>
                                    <c:when test="${p.stock > 0}">
                                        <c:choose>
                                            <c:when test="${userLogueado.billetera >= p.precio}">
                                                <a href="tienda?action=agregar&id=${p.id}" class="btn btn-primary w-100 rounded-pill">
                                                    Agregar <i class="fas fa-plus ms-1"></i>
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <button class="btn btn-outline-danger w-100 rounded-pill" disabled title="No tenés suficiente dinero">
                                                    Saldo Insuficiente
                                                </button>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:when>
                                    <c:otherwise>
                                        <button class="btn btn-secondary w-100 rounded-pill" disabled>Agotado</button>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>