<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="data.RepositorioDatos" %>	
<%@ page import="modelos.Venta" %>	
<%@ page import="java.time.format.DateTimeFormatter" %> <%-- FIX 2: Importar DateTimeFormatter para formatear la fecha --%>
<!DOCTYPE html>
<html>
<head>
	<title>Admin - Divina Beauty</title>
	<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
	<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
	
	<style>
		.navbar-pink {
			background-color: #C71585 !important;	
		}
		.bg-light-gray {
			background-color: #f8f9fa !important;	
		}
		.btn-pink {
			color: #fff;
			background-color: #C71585;	
			border-color: #C71585;
		}
		.btn-pink:hover {
			color: #fff;
			background-color: #b31278;	
			border-color: #b31278;
		}
		.btn-gray {
			color: #212529;
			background-color: #adb5bd;	
			border-color: #adb5bd;
		}
		.btn-gray:hover {
			color: #212529;
			background-color: #9fa6ad;	
			border-color: #9fa6ad;
		}
		.btn-logout {
			color: #343a40;	
			background-color: #fff;	
			border: 1px solid #ced4da;	
		}
		.btn-logout:hover {
			color: #212529;
			background-color: #e9ecef;
		}
		.table-responsive {
			max-height: 500px;
			overflow-y: auto;
		}
	</style>
	
	<script>
		function confirmarEliminacion(id) {
			// FIX 1: La eliminación ya usa el patrón PRG en el servlet, lo que fuerza el refresco después de la acción.
			if (confirm("¿Estás seguro de eliminar este producto?")) {
				window.location.href = 'admin?action=eliminar&id=' + id;
			}
		}
		
		function toggleNuevaCategoria() {
			var select = document.getElementById("selectCategoria");
			var input = document.getElementById("inputNuevaCategoria");
			var btn = document.getElementById("btnToggleCat");
			
			if (input.style.display === "none") {
				input.style.display = "block";
				select.disabled = true;
				btn.innerHTML = "<i class='fas fa-times'></i> Cancelar";
				input.focus();
			} else {
				input.style.display = "none";
				input.value = ""; // Limpiar valor
				select.disabled = false;
				btn.innerHTML = "<i class='fas fa-plus'></i> Nueva";
			}
		}
	</script>
</head>
<body class="bg-light">
	<nav class="navbar navbar-expand-lg navbar-dark navbar-pink shadow-sm p-3 mb-4">
		<div class="container-fluid">
			<a class="navbar-brand" href="#"><i class="fas fa-tools me-2"></i>Panel Admin – Divina Beauty</a>
			
			<div class="d-flex align-items-center">
				<span class="me-3 text-light">Hola, <strong>${userLogueado.username}</strong></span>
				<a href="login?logout=true" class="btn btn-logout ms-2"><i class="fas fa-sign-out-alt me-1"></i> Cerrar Sesión</a>	
			</div>
		</div>
	</nav>

	<div class="container-fluid mt-4">
		
		<c:if test="${pageContext.errorData.statusCode == 400}">
	<div class="alert alert-danger" role="alert">
		<strong>Error de Validación:</strong> ${requestScope['javax.servlet.error.message']}
	</div>
		</c:if>

		<div class="row">
			<div class="col-md-3">
				<div class="card shadow-sm mb-4 bg-light-gray sticky-top" style="top: 20px; z-index: 1;">	
					<div class="card-header bg-secondary text-white">
						<i class="fas fa-edit me-1"></i> ${productoEditar != null ? 'Editar' : 'Nuevo'} Producto
					</div>
					<div class="card-body">
						<form action="admin" method="post">
							<input type="hidden" name="id" value="${productoEditar.id}">
							
							<div class="mb-2">
								<label class="form-label small fw-bold">Nombre</label>
								<input type="text" name="nombre" class="form-control form-control-sm" value="${productoEditar.nombre}" required>
							</div>
							
							<div class="mb-2">
								<label class="form-label small fw-bold">Categoría</label>
								<div class="d-flex gap-1">
									<select name="categoria" id="selectCategoria" class="form-select form-select-sm">
										<c:forEach items="${categoriasDisponibles}" var="cat">
											<option value="${cat}" ${productoEditar.categoria == cat ? 'selected' : ''}>${cat}</option>
										</c:forEach>
									</select>
									<button type="button" id="btnToggleCat" class="btn btn-sm btn-outline-secondary" onclick="toggleNuevaCategoria()" title="Crear nueva categoría">
										<i class="fas fa-plus"></i>
									</button>
								</div>
								<input type="text" name="nuevaCategoria" id="inputNuevaCategoria" class="form-control form-control-sm mt-2" placeholder="Nombre de nueva categoría..." style="display: none;">
							</div>

							<div class="mb-2">
								<label class="form-label small fw-bold">Descripción</label>
								<textarea name="descripcion" class="form-control form-control-sm" rows="2">${productoEditar.descripcion}</textarea>
							</div>
							<div class="mb-2">
								<label class="form-label small fw-bold">URL Imagen</label>
								<input type="text" name="imagen" class="form-control form-control-sm" value="${productoEditar.imagen}" placeholder="http://...">
							</div>
							<div class="row">
								<div class="col-6 mb-2">
									<label class="form-label small fw-bold">Precio ($)</label>
									<input type="number" step="0.01" name="precio" class="form-control form-control-sm" value="${productoEditar.precio}" required>
								</div>
								<div class="col-6 mb-2">
									<label class="form-label small fw-bold">Stock</label>
									<input type="number" name="stock" class="form-control form-control-sm" value="${productoEditar.stock}" required>
								</div>
							</div>

							<button type="submit" class="btn btn-sm btn-pink w-100 mt-2">
								<i class="fas fa-save me-1"></i> ${productoEditar != null ? 'Actualizar' : 'Guardar'}
							</button>
							<a href="admin" class="btn btn-outline-secondary w-100 mt-1 btn-sm">Cancelar / Limpiar</a>
						</form>
					</div>
				</div>
			</div>

			<div class="col-md-9">
				<div class="card shadow-sm mb-4">
					<div class="card-header bg-white">
						<h5 class="text-secondary mb-0"><i class="fas fa-box-open me-2"></i>Inventario de Productos</h5>
					</div>
					<div class="card-body p-0">
						<div class="table-responsive">
							<table class="table table-striped table-hover align-middle mb-0">
								<thead class="table-dark sticky-top">
									<tr>
										<th>Img</th>
										<th>Producto</th>
										<th>Cat.</th>
										<th>Precio</th>
										<th>Stock</th>
										<th class="text-end pe-3">Acciones</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach items="${listaProductos}" var="p">
										<tr>
											<td class="ps-3"><img src="${p.imagen}" width="40" height="40" class="rounded border" onerror="this.src='https://via.placeholder.com/40'"></td>
											<td><strong>${p.nombre}</strong><br><small class="text-muted">${p.descripcion}</small></td>
											<td><span class="badge bg-secondary">${p.categoria}</span></td>
											<td>$${String.format("%,.2f", p.precio)}</td>
											<td>
												<span class="badge ${p.stock < 10 ? 'bg-danger' : 'bg-success'}">
													${p.stock}
												</span>
											</td>
											<td class="text-end pe-3">
												<a href="admin?action=editar&id=${p.id}" class="btn btn-sm btn-outline-primary me-1" title="Editar">
													<i class="fas fa-edit"></i>
												</a>
												<button type="button" onclick="confirmarEliminacion(${p.id})" class="btn btn-sm btn-outline-danger" title="Eliminar">
													<i class="fas fa-trash"></i>
												</button>
											</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>
						</div>
					</div>
				</div>
				
				<div class="card shadow-sm mb-4">
					 <div class="card-header bg-white d-flex justify-content-between align-items-center">
						<h5 class="text-secondary mb-0"><i class="fas fa-chart-line me-2"></i>Historial General de Ventas</h5>
						<span class="badge bg-success">Total Ventas: ${historialVentas.size()}</span>
					</div>
					<div class="card-body p-0">
						<div class="table-responsive" style="max-height: 400px;">
							<table class="table table-bordered table-hover mb-0 align-middle small">
								<thead class="table-light sticky-top">
									<tr>
										<th>ID</th>
										<th>Fecha</th>
										<th>Usuario</th>
										<th>Detalle de Compra</th>
										<th class="text-end">Total</th>
									</tr>
								</thead>
								<tbody>
									<c:choose>
										<c:when test="${empty historialVentas}">
											<tr><td colspan="5" class="text-center py-4 text-muted">No hay ventas registradas aún.</td></tr>
										</c:when>
										<c:otherwise>
											<c:forEach items="${historialVentas}" var="venta">
												<tr>
													<td class="fw-bold text-muted">#${venta.id}</td>
													<td>${venta.fecha.format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"))}</td>	
													<td>
														<i class="fas fa-user-circle me-1 text-secondary"></i>
														<% Venta v = (Venta) pageContext.getAttribute("venta"); %>
														<%= RepositorioDatos.getInstance().getUsernamePorId(v.getUsuarioId()) %>
													</td>
													<td>
														<ul class="list-unstyled mb-0">
															<c:forTokens items="${venta.detalle}" delims=";" var="item">
																<c:if test="${not empty item}">
																	<li><i class="fas fa-caret-right text-muted me-1"></i>${item}</li>
																</c:if>
															</c:forTokens>
														</ul>
													</td>
													<td class="text-end fw-bold text-success fs-6">$${String.format("%,.2f", venta.total)}</td>
												</tr>
											</c:forEach>
										</c:otherwise>
									</c:choose>
								</tbody>
							</table>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>

	<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>