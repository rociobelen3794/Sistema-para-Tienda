<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Carrito de Compras</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    <style>
    .btn-pink { 
        background-color: #C71585; 
        color: white; 
        border: none;
    }
    .btn-pink:hover { 
        background-color: #a01168; 
        color: white;
    }
</style>

</head>
<body class="bg-light">
    <div class="container mt-5">
        <a href="tienda" class="text-decoration-none mb-3 d-inline-block"><i class="fas fa-arrow-left"></i> Volver al Catálogo</a>
        
        <h2>Tu Carrito de Compras</h2>

        <c:if test="${param.error == 'saldo_insuficiente'}">
            <div class="alert alert-danger">
                <strong>No tenés suficiente dinero para comprar estos productos.</strong><br>
                Revisa tu saldo o elimina ítems.
            </div>
        </c:if>
         <c:if test="${param.error == 'stock'}">
            <div class="alert alert-warning">
                Alguno de los productos seleccionados superó el stock disponible.
            </div>
        </c:if>
        
        <c:choose>
            <c:when test="${empty sessionScope.carrito}">
                <div class="alert alert-info mt-3">Tu carrito está vacío.</div>
            </c:when>
            <c:otherwise>
                <div class="card shadow-sm mt-3">
                    <div class="card-body">
                        <table class="table align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>Producto</th>
                                    <th>Precio Unit.</th>
                                    <th style="width: 150px;">Cantidad</th>
                                    <th>Subtotal</th>
                                    <th>Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:set var="totalGeneral" value="0" />
                                <c:forEach items="${sessionScope.carrito}" var="item">
                                    <tr>
                                        <td>
                                            <strong>${item.producto.nombre}</strong><br>
                                            <small class="text-muted">Stock Disp: ${item.producto.stock}</small>
                                        </td>
                                        <td>${item.producto.precioFormateado}</td>
                                        <td>
                                            <form action="tienda" method="get" class="d-flex">
                                                <input type="hidden" name="action" value="actualizar">
                                                <input type="hidden" name="id" value="${item.producto.id}">
                                                <input type="number" name="cantidad" value="${item.cantidad}" min="1" max="${item.producto.stock}" class="form-control form-control-sm me-1">
                                                <button type="submit" class="btn btn-outline-secondary btn-sm" title="Actualizar"><i class="fas fa-sync"></i></button>
                                            </form>
                                        </td>
                                        <td>${item.subtotalFormateado}</td>
                                        <td>
                                            <a href="tienda?action=eliminar_item&id=${item.producto.id}" class="btn btn-sm btn-outline-danger" title="Eliminar ítem">
                                                <i class="fas fa-trash"></i>
                                            </a>
                                        </td>
                                    </tr>
                                    <c:set var="totalGeneral" value="${totalGeneral + item.subtotal}" />
                                </c:forEach>
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td colspan="3" class="text-end"><strong>Total a Pagar:</strong></td>
                                    <td colspan="2"><h3 class="text-primary">$${String.format("%.2f", totalGeneral)}</h3></td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>

                <div class="d-flex justify-content-between mt-4 mb-5">
                    <div>
                        <a href="tienda?action=vaciar" class="btn btn-outline-danger">
                            <i class="fas fa-trash-alt me-1"></i> Vaciar Carrito 
                        </a>
                    </div>
                    <div>
                        <a href="tienda" class="btn btn-secondary me-2">Seguir Comprando</a>
						<a href="tienda?action=checkout" class="btn btn-pink btn-lg">
						    Confirmar Compra <i class="fas fa-check ms-1"></i>
						</a>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</body>
</html>


