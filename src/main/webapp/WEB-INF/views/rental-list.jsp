<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Thuê Trọ</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f4f6f9;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .app-header {
            background: linear-gradient(135deg, #1e3a8a 0%, #2563eb 100%);
            color: #ffffff;
            border-radius: 0.75rem;
            box-shadow: 0 4px 16px rgba(37, 99, 235, 0.2);
        }
        .card-main {
            border: none;
            border-radius: 0.75rem;
            box-shadow: 0 2px 12px rgba(15, 23, 42, 0.06);
        }
        .table thead th {
            background-color: #f8fafc;
            color: #334155;
            font-weight: 600;
            border-bottom: 2px solid #e2e8f0;
            white-space: nowrap;
        }
        .room-code-badge {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-weight: 600;
            background-color: #eff6ff;
            color: #1d4ed8;
            border: 1px solid #bfdbfe;
            padding: 0.25rem 0.6rem;
            border-radius: 0.375rem;
            display: inline-block;
        }
        .required-star {
            color: #dc3545;
        }
        .note-cell {
            max-width: 260px;
            word-break: break-word;
        }
    </style>
</head>
<body>
<div class="container py-4">
    <!-- Header -->
    <div class="app-header p-4 mb-4 d-flex flex-column flex-md-row align-items-md-center justify-content-between gap-3">
        <div>
            <h1 class="h3 mb-1 fw-bold">
                <i class="bi bi-houses-fill me-2"></i>Quản Lý Thuê Trọ
            </h1>
            <p class="mb-0 opacity-75 small">Theo dõi danh sách phòng trọ, người thuê và hình thức thanh toán</p>
        </div>
        <div class="d-flex gap-2">
            <button type="button" class="btn btn-light fw-semibold text-primary" id="btnOpenCreateModal"
                    data-bs-toggle="modal" data-bs-target="#createRentalModal">
                <i class="bi bi-plus-circle-fill me-1"></i>Tạo mới
            </button>
            <button type="button" class="btn btn-danger fw-semibold" id="btnDeleteSelected">
                <i class="bi bi-trash-fill me-1"></i>Xóa <span id="selectedCountBadge" class="badge bg-white text-danger ms-1 d-none">0</span>
            </button>
        </div>
    </div>

    <!-- Flash Alerts -->
    <c:if test="${not empty successMessage}">
        <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i><c:out value="${successMessage}"/>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${errorMessage}"/>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
        </div>
    </c:if>

    <!-- Main Card -->
    <div class="card card-main">
        <div class="card-body p-4">
            <!-- Search Bar -->
            <form action="${pageContext.request.contextPath}/rentals" method="get"
                  class="row g-2 align-items-center mb-4">
                <div class="col-md-6 col-lg-5">
                    <div class="input-group">
                        <span class="input-group-text bg-white text-muted">
                            <i class="bi bi-search"></i>
                        </span>
                        <input type="text" class="form-control" name="keyword" id="searchKeyword"
                               value="<c:out value='${keyword}'/>"
                               placeholder="Tìm theo mã phòng (PT-001), tên người thuê hoặc SĐT...">
                    </div>
                </div>
                <div class="col-auto">
                    <button type="submit" class="btn btn-primary">
                        <i class="bi bi-search me-1"></i>Tìm kiếm
                    </button>
                </div>
                <c:if test="${not empty keyword}">
                    <div class="col-auto">
                        <a href="${pageContext.request.contextPath}/rentals" class="btn btn-outline-secondary">
                            <i class="bi bi-arrow-counterclockwise me-1"></i>Hiện tất cả
                        </a>
                    </div>
                </c:if>
                <div class="col-md ms-md-auto text-md-end text-muted small">
                    Tổng số: <strong>${rooms.size()}</strong> phòng trọ
                </div>
            </form>

            <!-- Data Table -->
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                    <tr>
                        <th style="width: 44px;" class="text-center">
                            <input class="form-check-input" type="checkbox" id="selectAllCheckbox"
                                   title="Chọn tất cả">
                        </th>
                        <th>Mã phòng trọ</th>
                        <th>Tên người thuê trọ</th>
                        <th>Số điện thoại</th>
                        <th>Ngày bắt đầu thuê</th>
                        <th>Hình thức thanh toán</th>
                        <th>Ghi chú</th>
                        <th style="width: 90px;" class="text-center">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty rooms}">
                            <tr>
                                <td colspan="8" class="text-center py-5 text-muted">
                                    <i class="bi bi-inbox fs-1 d-block mb-2 opacity-50"></i>
                                    <c:choose>
                                        <c:when test="${not empty keyword}">
                                            Không tìm thấy thông tin thuê trọ phù hợp với từ khóa
                                            "<strong><c:out value='${keyword}'/></strong>".
                                        </c:when>
                                        <c:otherwise>
                                            Chưa có thông tin thuê trọ nào. Hãy nhấn <strong>Tạo mới</strong> để thêm.
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="room" items="${rooms}">
                                <tr>
                                    <td class="text-center">
                                        <input class="form-check-input row-checkbox" type="checkbox"
                                               value="${room.roomId}"
                                               data-room-code="<c:out value='${room.roomCode}'/>"
                                               aria-label="Chọn ${room.roomCode}">
                                    </td>
                                    <td>
                                        <span class="room-code-badge"><c:out value="${room.roomCode}"/></span>
                                    </td>
                                    <td class="fw-semibold"><c:out value="${room.tenantName}"/></td>
                                    <td><c:out value="${room.phoneNumber}"/></td>
                                    <td><c:out value="${room.formattedStartDate}"/></td>
                                    <td>
                                        <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle px-2 py-1">
                                            <c:out value="${room.paymentMethodName}"/>
                                        </span>
                                    </td>
                                    <td class="note-cell text-muted">
                                        <c:choose>
                                            <c:when test="${not empty room.note}">
                                                <c:out value="${room.note}"/>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="fst-italic opacity-50">—</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-center">
                                        <button type="button"
                                                class="btn btn-sm btn-outline-danger btn-delete-single"
                                                data-room-id="${room.roomId}"
                                                data-room-code="<c:out value='${room.roomCode}'/>"
                                                title="Xóa ${room.roomCode}">
                                            <i class="bi bi-trash"></i>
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
    </div>
</div>

<!-- Modal Tạo mới thông tin thuê trọ -->
<div class="modal fade" id="createRentalModal" tabindex="-1" aria-labelledby="createRentalModalLabel"
     aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title fw-bold" id="createRentalModalLabel">
                    <i class="bi bi-plus-square me-2"></i>Tạo mới thông tin thuê trọ
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"
                        aria-label="Đóng"></button>
            </div>
            <form id="createRentalForm" action="${pageContext.request.contextPath}/rentals/create" method="post" novalidate>
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <div class="modal-body p-4">
                    <div class="row g-3">
                        <!-- Mã phòng trọ (auto-increment) -->
                        <div class="col-md-6">
                            <label for="roomCodePreview" class="form-label fw-semibold">Mã phòng trọ</label>
                            <input type="text" class="form-control bg-light" id="roomCodePreview"
                                   value="Tự động tăng (PT-...)" readonly disabled>
                            <div class="form-text">Mã phòng trọ sẽ được hệ thống tự động tạo.</div>
                        </div>

                        <!-- Tên người thuê trọ -->
                        <div class="col-md-6">
                            <label for="tenantName" class="form-label fw-semibold">
                                Tên người thuê trọ <span class="required-star">*</span>
                            </label>
                            <input type="text"
                                   class="form-control ${not empty errors.tenantName ? 'is-invalid' : ''}"
                                   id="tenantName" name="tenantName" maxlength="50"
                                   value="<c:out value='${oldTenantName}'/>"
                                   placeholder="Ví dụ: Nguyễn Văn An">
                            <div class="invalid-feedback" id="tenantNameError">
                                <c:out value="${errors.tenantName}"/>
                            </div>
                        </div>

                        <!-- Số điện thoại -->
                        <div class="col-md-6">
                            <label for="phoneNumber" class="form-label fw-semibold">
                                Số điện thoại <span class="required-star">*</span>
                            </label>
                            <input type="text"
                                   class="form-control ${not empty errors.phoneNumber ? 'is-invalid' : ''}"
                                   id="phoneNumber" name="phoneNumber" maxlength="10"
                                   value="<c:out value='${oldPhoneNumber}'/>"
                                   placeholder="10 chữ số, ví dụ: 0912345678">
                            <div class="invalid-feedback" id="phoneNumberError">
                                <c:out value="${errors.phoneNumber}"/>
                            </div>
                        </div>

                        <!-- Ngày bắt đầu thuê -->
                        <div class="col-md-6">
                            <label for="startDate" class="form-label fw-semibold">
                                Ngày bắt đầu thuê trọ <span class="required-star">*</span>
                            </label>
                            <div class="input-group has-validation">
                                <input type="text"
                                       class="form-control ${not empty errors.startDate ? 'is-invalid' : ''}"
                                       id="startDate" name="startDate" maxlength="10"
                                       value="<c:out value='${oldStartDate}'/>"
                                       placeholder="dd-mm-yyyy">
                                <input type="date" id="startDatePickerHelper"
                                       class="form-control" style="max-width: 46px;"
                                       title="Chọn nhanh từ lịch" aria-label="Chọn ngày từ lịch">
                                <div class="invalid-feedback" id="startDateError">
                                    <c:out value="${errors.startDate}"/>
                                </div>
                            </div>
                            <div class="form-text">Định dạng dd-mm-yyyy, không chọn ngày trong quá khứ.</div>
                        </div>

                        <!-- Hình thức thanh toán -->
                        <div class="col-md-12">
                            <label for="paymentMethodId" class="form-label fw-semibold">
                                Hình thức thanh toán <span class="required-star">*</span>
                            </label>
                            <select class="form-select ${not empty errors.paymentMethodId ? 'is-invalid' : ''}"
                                    id="paymentMethodId" name="paymentMethodId">
                                <option value="">-- Chọn hình thức thanh toán --</option>
                                <c:forEach var="pm" items="${paymentMethods}">
                                    <option value="${pm.paymentMethodId}"
                                        ${oldPaymentMethodId eq pm.paymentMethodId.toString() ? 'selected' : ''}>
                                        <c:out value="${pm.paymentMethodName}"/>
                                    </option>
                                </c:forEach>
                            </select>
                            <div class="invalid-feedback" id="paymentMethodIdError">
                                <c:out value="${errors.paymentMethodId}"/>
                            </div>
                        </div>

                        <!-- Ghi chú -->
                        <div class="col-12">
                            <div class="d-flex justify-content-between">
                                <label for="note" class="form-label fw-semibold">Ghi chú</label>
                                <small class="text-muted"><span id="noteCharCount">0</span>/200</small>
                            </div>
                            <textarea class="form-control ${not empty errors.note ? 'is-invalid' : ''}"
                                      id="note" name="note" rows="3" maxlength="200"
                                      placeholder="Nhập ghi chú nếu có (tối đa 200 ký tự)..."><c:out value="${oldNote}"/></textarea>
                            <div class="invalid-feedback" id="noteError">
                                <c:out value="${errors.note}"/>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-secondary" id="btnCancelCreate" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i>Hủy
                    </button>
                    <button type="submit" class="btn btn-primary fw-semibold">
                        <i class="bi bi-check-circle me-1"></i>Tạo mới
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Xác nhận xóa (Không dùng JS confirm) -->
<div class="modal fade" id="deleteConfirmModal" tabindex="-1" aria-labelledby="deleteConfirmModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title fw-bold" id="deleteConfirmModalLabel">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>Xác nhận xóa
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"
                        aria-label="Đóng"></button>
            </div>
            <form id="deleteForm" action="${pageContext.request.contextPath}/rentals/delete" method="post">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <div id="deleteHiddenIdsContainer"></div>
                <div class="modal-body p-4">
                    <p class="mb-0 fs-6" id="deleteConfirmMessage"></p>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Không</button>
                    <button type="submit" class="btn btn-danger fw-semibold" id="btnConfirmDeleteYes">Có</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Thông báo chưa chọn dòng xóa -->
<div class="modal fade" id="noSelectionModal" tabindex="-1" aria-labelledby="noSelectionModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-warning">
                <h5 class="modal-title fw-bold text-dark" id="noSelectionModalLabel">
                    <i class="bi bi-info-circle-fill me-2"></i>Thông báo
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <div class="modal-body p-4">
                <p class="mb-0">Vui lòng chọn ít nhất một phòng trọ cần xóa.</p>
            </div>
            <div class="modal-footer bg-light">
                <button type="button" class="btn btn-primary" data-bs-dismiss="modal">Đóng</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    (function () {
        const selectAllCheckbox = document.getElementById('selectAllCheckbox');
        const rowCheckboxes = Array.from(document.querySelectorAll('.row-checkbox'));
        const btnDeleteSelected = document.getElementById('btnDeleteSelected');
        const selectedCountBadge = document.getElementById('selectedCountBadge');

        const deleteConfirmModalEl = document.getElementById('deleteConfirmModal');
        const deleteConfirmModal = new bootstrap.Modal(deleteConfirmModalEl);
        const deleteConfirmMessage = document.getElementById('deleteConfirmMessage');
        const deleteHiddenIdsContainer = document.getElementById('deleteHiddenIdsContainer');
        const noSelectionModal = new bootstrap.Modal(document.getElementById('noSelectionModal'));

        function updateSelectionUI() {
            const checkedCount = rowCheckboxes.filter(cb => cb.checked).length;
            if (checkedCount > 0) {
                selectedCountBadge.textContent = checkedCount;
                selectedCountBadge.classList.remove('d-none');
            } else {
                selectedCountBadge.classList.add('d-none');
            }
            if (selectAllCheckbox) {
                selectAllCheckbox.checked = rowCheckboxes.length > 0 && checkedCount === rowCheckboxes.length;
                selectAllCheckbox.indeterminate = checkedCount > 0 && checkedCount < rowCheckboxes.length;
            }
        }

        if (selectAllCheckbox) {
            selectAllCheckbox.addEventListener('change', function () {
                rowCheckboxes.forEach(cb => {
                    cb.checked = selectAllCheckbox.checked;
                });
                updateSelectionUI();
            });
        }

        rowCheckboxes.forEach(cb => {
            cb.addEventListener('change', updateSelectionUI);
        });

        function openDeleteConfirmation(items) {
            deleteHiddenIdsContainer.innerHTML = '';
            const codes = [];
            items.forEach(item => {
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = 'roomIds';
                input.value = item.id;
                deleteHiddenIdsContainer.appendChild(input);
                codes.push(item.code);
            });

            deleteConfirmMessage.textContent =
                'Bạn có muốn xóa thông tin thuê trọ ' + codes.join(', ') + ' hay không?';
            deleteConfirmModal.show();
        }

        btnDeleteSelected.addEventListener('click', function () {
            const selectedItems = rowCheckboxes
                .filter(cb => cb.checked)
                .map(cb => ({ id: cb.value, code: cb.dataset.roomCode }));

            if (selectedItems.length === 0) {
                noSelectionModal.show();
                return;
            }
            openDeleteConfirmation(selectedItems);
        });

        document.querySelectorAll('.btn-delete-single').forEach(btn => {
            btn.addEventListener('click', function () {
                openDeleteConfirmation([{
                    id: btn.dataset.roomId,
                    code: btn.dataset.roomCode
                }]);
            });
        });

        // Create Modal & Validation
        const createRentalModalEl = document.getElementById('createRentalModal');
        const createRentalModal = new bootstrap.Modal(createRentalModalEl);
        const createRentalForm = document.getElementById('createRentalForm');

        const tenantNameInput = document.getElementById('tenantName');
        const phoneNumberInput = document.getElementById('phoneNumber');
        const startDateInput = document.getElementById('startDate');
        const startDatePickerHelper = document.getElementById('startDatePickerHelper');
        const paymentMethodSelect = document.getElementById('paymentMethodId');
        const noteInput = document.getElementById('note');
        const noteCharCount = document.getElementById('noteCharCount');

        function setFieldError(inputEl, errorElId, message) {
            const errorEl = document.getElementById(errorElId);
            if (message) {
                inputEl.classList.add('is-invalid');
                errorEl.textContent = message;
            } else {
                inputEl.classList.remove('is-invalid');
                errorEl.textContent = '';
            }
        }

        function updateNoteCounter() {
            noteCharCount.textContent = noteInput.value.length;
        }
        noteInput.addEventListener('input', updateNoteCounter);
        updateNoteCounter();

        // Sync native date picker helper -> dd-mm-yyyy input
        const today = new Date();
        const yyyy = today.getFullYear();
        const mm = String(today.getMonth() + 1).padStart(2, '0');
        const dd = String(today.getDate()).padStart(2, '0');
        startDatePickerHelper.min = yyyy + '-' + mm + '-' + dd;

        startDatePickerHelper.addEventListener('change', function () {
            if (startDatePickerHelper.value) {
                const parts = startDatePickerHelper.value.split('-');
                if (parts.length === 3) {
                    startDateInput.value = parts[2] + '-' + parts[1] + '-' + parts[0];
                    setFieldError(startDateInput, 'startDateError', '');
                }
            }
        });

        function validateCreateForm() {
            let isValid = true;

            const nameVal = tenantNameInput.value.trim().replace(/\s+/g, ' ');
            const nameRegex = /^[\p{L} ]+$/u;
            if (!nameVal) {
                setFieldError(tenantNameInput, 'tenantNameError', 'Tên người thuê trọ không được để trống.');
                isValid = false;
            } else if (nameVal.length < 5 || nameVal.length > 50) {
                setFieldError(tenantNameInput, 'tenantNameError', 'Tên người thuê trọ phải có độ dài từ 5 đến 50 ký tự.');
                isValid = false;
            } else if (!nameRegex.test(nameVal)) {
                setFieldError(tenantNameInput, 'tenantNameError', 'Tên người thuê trọ không được chứa ký tự số và ký tự đặc biệt.');
                isValid = false;
            } else {
                setFieldError(tenantNameInput, 'tenantNameError', '');
            }

            const phoneVal = phoneNumberInput.value.trim();
            if (!phoneVal) {
                setFieldError(phoneNumberInput, 'phoneNumberError', 'Số điện thoại không được để trống.');
                isValid = false;
            } else if (!/^\d{10}$/.test(phoneVal)) {
                setFieldError(phoneNumberInput, 'phoneNumberError', 'Số điện thoại chỉ được chứa chữ số và phải có đúng 10 chữ số.');
                isValid = false;
            } else {
                setFieldError(phoneNumberInput, 'phoneNumberError', '');
            }

            const dateVal = startDateInput.value.trim();
            const dateMatch = /^(\d{2})-(\d{2})-(\d{4})$/.exec(dateVal);
            if (!dateVal) {
                setFieldError(startDateInput, 'startDateError', 'Ngày bắt đầu thuê trọ không được để trống.');
                isValid = false;
            } else if (!dateMatch) {
                setFieldError(startDateInput, 'startDateError', 'Ngày bắt đầu thuê trọ phải đúng định dạng dd-mm-yyyy.');
                isValid = false;
            } else {
                const day = parseInt(dateMatch[1], 10);
                const month = parseInt(dateMatch[2], 10);
                const year = parseInt(dateMatch[3], 10);
                const parsedDate = new Date(year, month - 1, day);
                const isRealDate = parsedDate.getFullYear() === year &&
                    parsedDate.getMonth() === month - 1 &&
                    parsedDate.getDate() === day;

                if (!isRealDate) {
                    setFieldError(startDateInput, 'startDateError', 'Ngày bắt đầu thuê trọ không hợp lệ.');
                    isValid = false;
                } else {
                    const todayMidnight = new Date();
                    todayMidnight.setHours(0, 0, 0, 0);
                    if (parsedDate < todayMidnight) {
                        setFieldError(startDateInput, 'startDateError', 'Ngày bắt đầu thuê trọ không được là ngày trong quá khứ.');
                        isValid = false;
                    } else {
                        setFieldError(startDateInput, 'startDateError', '');
                    }
                }
            }

            if (!paymentMethodSelect.value) {
                setFieldError(paymentMethodSelect, 'paymentMethodIdError', 'Vui lòng chọn hình thức thanh toán.');
                isValid = false;
            } else {
                setFieldError(paymentMethodSelect, 'paymentMethodIdError', '');
            }

            const noteVal = noteInput.value.trim();
            if (noteVal.length > 200) {
                setFieldError(noteInput, 'noteError', 'Ghi chú không được vượt quá 200 ký tự.');
                isValid = false;
            } else {
                setFieldError(noteInput, 'noteError', '');
            }

            return isValid;
        }

        createRentalForm.addEventListener('submit', function (event) {
            if (!validateCreateForm()) {
                event.preventDefault();
                event.stopPropagation();
            }
        });

        document.getElementById('btnCancelCreate').addEventListener('click', function () {
            tenantNameInput.value = '';
            phoneNumberInput.value = '';
            startDateInput.value = '';
            startDatePickerHelper.value = '';
            paymentMethodSelect.value = '';
            noteInput.value = '';
            setFieldError(tenantNameInput, 'tenantNameError', '');
            setFieldError(phoneNumberInput, 'phoneNumberError', '');
            setFieldError(startDateInput, 'startDateError', '');
            setFieldError(paymentMethodSelect, 'paymentMethodIdError', '');
            setFieldError(noteInput, 'noteError', '');
            updateNoteCounter();
        });

        document.getElementById('btnOpenCreateModal').addEventListener('click', function () {
            setFieldError(tenantNameInput, 'tenantNameError', '');
            setFieldError(phoneNumberInput, 'phoneNumberError', '');
            setFieldError(startDateInput, 'startDateError', '');
            setFieldError(paymentMethodSelect, 'paymentMethodIdError', '');
            setFieldError(noteInput, 'noteError', '');
        });

        <c:if test="${openCreateModal}">
        createRentalModal.show();
        </c:if>
    })();
</script>
</body>
</html>
