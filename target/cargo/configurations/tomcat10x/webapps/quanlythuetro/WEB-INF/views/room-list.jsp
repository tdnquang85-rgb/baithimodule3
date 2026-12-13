<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Thuê Phòng Trọ</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet"
          integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH"
          crossorigin="anonymous">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"
          rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg navbar-dark bg-primary shadow-sm mb-4">
    <div class="container">
        <a class="navbar-brand fw-semibold d-flex align-items-center gap-2"
           href="${pageContext.request.contextPath}/rooms">
            <i class="bi bi-building"></i>
            <span>Hệ Thống Quản Lý Thuê Phòng Trọ</span>
        </a>
    </div>
</nav>

<main class="container pb-5">
    <c:if test="${not empty successMessage}">
        <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i>
            <c:out value="${successMessage}"/>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
        </div>
    </c:if>

    <c:if test="${not empty errorMessage}">
        <div class="alert alert-warning alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <c:out value="${errorMessage}"/>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
        </div>
    </c:if>

    <c:if test="${not empty dbError}">
        <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-x-octagon-fill me-2"></i>
            <c:out value="${dbError}"/>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
        </div>
    </c:if>

    <div class="card shadow-sm border-0">
        <div class="card-header bg-white py-3">
            <div class="row g-3 align-items-center">
                <div class="col-12 col-lg-4">
                    <h1 class="h5 mb-0 fw-bold text-primary">
                        <i class="bi bi-list-ul me-2"></i>Danh Sách Thuê Phòng Trọ
                    </h1>
                </div>

                <div class="col-12 col-lg-5">
                    <form action="${pageContext.request.contextPath}/rooms" method="get" class="d-flex gap-2">
                        <div class="input-group">
                            <span class="input-group-text bg-white">
                                <i class="bi bi-search text-muted"></i>
                            </span>
                            <input type="text"
                                   class="form-control"
                                   name="keyword"
                                   value="<c:out value='${keyword}'/>"
                                   placeholder="Tìm theo mã phòng (PT-001), tên hoặc SĐT...">
                        </div>
                        <button type="submit" class="btn btn-outline-primary text-nowrap">
                            Tìm kiếm
                        </button>
                        <c:if test="${not empty keyword}">
                            <a href="${pageContext.request.contextPath}/rooms"
                               class="btn btn-outline-secondary text-nowrap"
                               title="Hiển thị tất cả">
                                Đặt lại
                            </a>
                        </c:if>
                    </form>
                </div>

                <div class="col-12 col-lg-3 d-flex justify-content-lg-end gap-2">
                    <button type="button"
                            class="btn btn-success"
                            id="btnOpenCreateModal"
                            data-bs-toggle="modal"
                            data-bs-target="#createRoomModal">
                        <i class="bi bi-plus-circle me-1"></i>Tạo mới
                    </button>
                    <button type="button"
                            class="btn btn-danger"
                            id="btnBulkDelete">
                        <i class="bi bi-trash me-1"></i>Xóa
                    </button>
                </div>
            </div>
        </div>

        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover table-bordered align-middle mb-0">
                    <thead class="table-light">
                    <tr>
                        <th class="text-center" style="width: 48px;">
                            <input class="form-check-input"
                                   type="checkbox"
                                   id="selectAllRooms"
                                   aria-label="Chọn tất cả phòng trọ">
                        </th>
                        <th style="width: 120px;">Mã phòng trọ</th>
                        <th>Tên người thuê trọ</th>
                        <th style="width: 140px;">Số điện thoại</th>
                        <th style="width: 160px;">Ngày bắt đầu thuê</th>
                        <th style="width: 170px;">Hình thức thanh toán</th>
                        <th>Ghi chú</th>
                        <th class="text-center" style="width: 100px;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty roomRentals}">
                            <tr>
                                <td colspan="8" class="text-center py-4 text-muted">
                                    <i class="bi bi-inbox fs-4 d-block mb-1"></i>
                                    Không tìm thấy thông tin thuê phòng trọ nào.
                                </td>
                            </tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="room" items="${roomRentals}">
                                <tr>
                                    <td class="text-center">
                                        <input class="form-check-input room-checkbox"
                                               type="checkbox"
                                               value="${room.roomId}"
                                               data-room-code="${room.formattedRoomCode}"
                                               aria-label="Chọn ${room.formattedRoomCode}">
                                    </td>
                                    <td class="fw-semibold text-primary">
                                        <c:out value="${room.formattedRoomCode}"/>
                                    </td>
                                    <td>
                                        <c:out value="${room.tenantName}"/>
                                    </td>
                                    <td>
                                        <c:out value="${room.phoneNumber}"/>
                                    </td>
                                    <td>
                                        <c:out value="${room.formattedStartDate}"/>
                                    </td>
                                    <td>
                                        <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle px-2 py-1">
                                            <c:out value="${room.paymentMethodName}"/>
                                        </span>
                                    </td>
                                    <td class="note-cell">
                                        <c:choose>
                                            <c:when test="${not empty room.note}">
                                                <c:out value="${room.note}"/>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted">—</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-center">
                                        <button type="button"
                                                class="btn btn-sm btn-outline-danger btn-single-delete"
                                                data-room-id="${room.roomId}"
                                                data-room-code="${room.formattedRoomCode}">
                                            <i class="bi bi-trash"></i> Xóa
                                        </button>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="card-footer bg-white text-muted small d-flex justify-content-between align-items-center py-2">
            <span>Tổng số phòng trọ hiển thị: <strong>${roomRentals.size()}</strong></span>
            <span id="selectedCountBadge" class="text-secondary">Đã chọn: 0</span>
        </div>
    </div>
</main>

<!-- Modal Tạo Mới Thông Tin Thuê Trọ -->
<div class="modal fade"
     id="createRoomModal"
     tabindex="-1"
     aria-labelledby="createRoomModalLabel"
     aria-hidden="true"
     data-open-on-load="${openCreateModal == true ? 'true' : 'false'}">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-primary text-white">
                <h2 class="modal-title fs-5" id="createRoomModalLabel">
                    <i class="bi bi-house-add me-2"></i>Tạo Mới Thông Tin Thuê Trọ
                </h2>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <form id="createRoomForm"
                  action="${pageContext.request.contextPath}/rooms"
                  method="post"
                  novalidate>
                <input type="hidden" name="action" value="create">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">

                <div class="modal-body">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold" for="roomIdDisplay">Mã phòng trọ</label>
                            <input type="text"
                                   class="form-control bg-light"
                                   id="roomIdDisplay"
                                   value="Tự động tăng (PT-xxx)"
                                   disabled
                                   readonly>
                            <div class="form-text">Hệ thống tự động sinh mã phòng trọ.</div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold" for="tenantName">
                                Tên người thuê trọ <span class="text-danger">*</span>
                            </label>
                            <input type="text"
                                   class="form-control ${not empty errors.tenantName ? 'is-invalid' : ''}"
                                   id="tenantName"
                                   name="tenantName"
                                   maxlength="50"
                                   value="<c:out value='${oldTenantName}'/>"
                                   placeholder="Ví dụ: Nguyễn Văn An"
                                   required>
                            <div class="invalid-feedback" id="tenantNameError">
                                <c:out value="${errors.tenantName}"/>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold" for="phoneNumber">
                                Số điện thoại <span class="text-danger">*</span>
                            </label>
                            <input type="text"
                                   class="form-control ${not empty errors.phoneNumber ? 'is-invalid' : ''}"
                                   id="phoneNumber"
                                   name="phoneNumber"
                                   maxlength="10"
                                   value="<c:out value='${oldPhoneNumber}'/>"
                                   placeholder="Nhập đủ 10 chữ số"
                                   required>
                            <div class="invalid-feedback" id="phoneNumberError">
                                <c:out value="${errors.phoneNumber}"/>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold" for="startDate">
                                Ngày bắt đầu thuê <span class="text-danger">*</span>
                            </label>
                            <input type="text"
                                   class="form-control ${not empty errors.startDate ? 'is-invalid' : ''}"
                                   id="startDate"
                                   name="startDate"
                                   maxlength="10"
                                   value="<c:out value='${oldStartDate}'/>"
                                   placeholder="dd-mm-yyyy"
                                   required>
                            <div class="invalid-feedback" id="startDateError">
                                <c:out value="${errors.startDate}"/>
                            </div>
                            <div class="form-text">Định dạng dd-mm-yyyy, không nhập ngày quá khứ.</div>
                        </div>

                        <div class="col-12">
                            <label class="form-label fw-semibold" for="paymentMethodId">
                                Hình thức thanh toán <span class="text-danger">*</span>
                            </label>
                            <select class="form-select ${not empty errors.paymentMethodId ? 'is-invalid' : ''}"
                                    id="paymentMethodId"
                                    name="paymentMethodId"
                                    required>
                                <option value="">-- Chọn hình thức thanh toán --</option>
                                <c:forEach var="pm" items="${paymentMethods}">
                                    <c:set var="pmIdStr">${pm.paymentMethodId}</c:set>
                                    <option value="${pm.paymentMethodId}"
                                            <c:if test="${oldPaymentMethodId eq pmIdStr}">selected</c:if>>
                                        <c:out value="${pm.paymentMethodName}"/>
                                    </option>
                                </c:forEach>
                            </select>
                            <div class="invalid-feedback" id="paymentMethodIdError">
                                <c:out value="${errors.paymentMethodId}"/>
                            </div>
                        </div>

                        <div class="col-12">
                            <div class="d-flex justify-content-between align-items-center">
                                <label class="form-label fw-semibold mb-1" for="note">Ghi chú</label>
                                <small class="text-muted" id="noteCharCount">0/200</small>
                            </div>
                            <textarea class="form-control ${not empty errors.note ? 'is-invalid' : ''}"
                                      id="note"
                                      name="note"
                                      rows="3"
                                      maxlength="200"
                                      placeholder="Nhập ghi chú (tối đa 200 ký tự, không bắt buộc)"><c:out value="${oldNote}"/></textarea>
                            <div class="invalid-feedback" id="noteError">
                                <c:out value="${errors.note}"/>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-light">
                    <button type="button"
                            class="btn btn-secondary"
                            id="btnCancelCreate"
                            data-bs-dismiss="modal">
                        Hủy
                    </button>
                    <button type="submit" class="btn btn-success">
                        <i class="bi bi-check-lg me-1"></i>Tạo mới
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Xác Nhận Xóa (Không dùng confirm JS) -->
<div class="modal fade" id="deleteConfirmModal" tabindex="-1" aria-labelledby="deleteConfirmModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-danger text-white">
                <h2 class="modal-title fs-5" id="deleteConfirmModalLabel">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>Xác Nhận Xóa
                </h2>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <form id="deleteRoomForm" action="${pageContext.request.contextPath}/rooms" method="post">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <div id="deleteHiddenInputs"></div>

                <div class="modal-body">
                    <p class="mb-0 fs-6" id="deleteConfirmMessage"></p>
                </div>

                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Không</button>
                    <button type="submit" class="btn btn-danger">Có</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Thông Báo Chưa Chọn Hàng Để Xóa -->
<div class="modal fade" id="noSelectionModal" tabindex="-1" aria-labelledby="noSelectionModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-warning text-dark">
                <h2 class="modal-title fs-5" id="noSelectionModalLabel">
                    <i class="bi bi-info-circle-fill me-2"></i>Thông Báo
                </h2>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <div class="modal-body">
                <p class="mb-0">Vui lòng chọn ít nhất một thông tin thuê trọ cần xóa.</p>
            </div>
            <div class="modal-footer bg-light">
                <button type="button" class="btn btn-primary" data-bs-dismiss="modal">Đã hiểu</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz"
        crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/assets/js/room-rental.js"></script>
</body>
</html>
