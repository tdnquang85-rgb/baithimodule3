document.addEventListener("DOMContentLoaded", function () {
    const selectAllCheckbox = document.getElementById("selectAllRooms");
    const rowCheckboxes = Array.from(document.querySelectorAll(".room-checkbox"));
    const selectedCountBadge = document.getElementById("selectedCountBadge");
    const btnBulkDelete = document.getElementById("btnBulkDelete");
    const singleDeleteButtons = Array.from(document.querySelectorAll(".btn-single-delete"));

    const deleteConfirmModalEl = document.getElementById("deleteConfirmModal");
    const deleteConfirmMessageEl = document.getElementById("deleteConfirmMessage");
    const deleteHiddenInputsEl = document.getElementById("deleteHiddenInputs");
    const noSelectionModalEl = document.getElementById("noSelectionModal");

    const deleteConfirmModal = new bootstrap.Modal(deleteConfirmModalEl);
    const noSelectionModal = new bootstrap.Modal(noSelectionModalEl);

    const createModalEl = document.getElementById("createRoomModal");
    const createForm = document.getElementById("createRoomForm");
    const btnOpenCreateModal = document.getElementById("btnOpenCreateModal");
    const btnCancelCreate = document.getElementById("btnCancelCreate");

    const tenantNameInput = document.getElementById("tenantName");
    const phoneNumberInput = document.getElementById("phoneNumber");
    const startDateInput = document.getElementById("startDate");
    const paymentMethodInput = document.getElementById("paymentMethodId");
    const noteInput = document.getElementById("note");
    const noteCharCount = document.getElementById("noteCharCount");

    function updateSelectionState() {
        const checkedCount = rowCheckboxes.filter(cb => cb.checked).length;
        if (selectedCountBadge) {
            selectedCountBadge.textContent = "Đã chọn: " + checkedCount;
        }
        if (selectAllCheckbox) {
            selectAllCheckbox.checked = rowCheckboxes.length > 0 && checkedCount === rowCheckboxes.length;
            selectAllCheckbox.indeterminate = checkedCount > 0 && checkedCount < rowCheckboxes.length;
        }
    }

    if (selectAllCheckbox) {
        selectAllCheckbox.addEventListener("change", function () {
            rowCheckboxes.forEach(cb => {
                cb.checked = selectAllCheckbox.checked;
            });
            updateSelectionState();
        });
    }

    rowCheckboxes.forEach(cb => {
        cb.addEventListener("change", updateSelectionState);
    });

    function openDeleteConfirmation(items) {
        deleteHiddenInputsEl.innerHTML = "";
        const codes = [];

        items.forEach(item => {
            const hiddenInput = document.createElement("input");
            hiddenInput.type = "hidden";
            hiddenInput.name = "roomIds";
            hiddenInput.value = item.id;
            deleteHiddenInputsEl.appendChild(hiddenInput);
            codes.push(item.code);
        });

        deleteConfirmMessageEl.textContent =
            "Bạn có muốn xóa thông tin thuê trọ " + codes.join(", ") + " hay không?";
        deleteConfirmModal.show();
    }

    if (btnBulkDelete) {
        btnBulkDelete.addEventListener("click", function () {
            const selectedItems = rowCheckboxes
                .filter(cb => cb.checked)
                .map(cb => ({
                    id: cb.value,
                    code: cb.getAttribute("data-room-code")
                }));

            if (selectedItems.length === 0) {
                noSelectionModal.show();
                return;
            }
            openDeleteConfirmation(selectedItems);
        });
    }

    singleDeleteButtons.forEach(btn => {
        btn.addEventListener("click", function () {
            openDeleteConfirmation([{
                id: btn.getAttribute("data-room-id"),
                code: btn.getAttribute("data-room-code")
            }]);
        });
    });

    function setFieldError(inputEl, errorElId, message) {
        const errorEl = document.getElementById(errorElId);
        if (message) {
            inputEl.classList.add("is-invalid");
            errorEl.textContent = message;
            return false;
        }
        inputEl.classList.remove("is-invalid");
        errorEl.textContent = "";
        return true;
    }

    function parseStrictDdMmYyyy(value) {
        const match = /^(\d{2})-(\d{2})-(\d{4})$/.exec(value);
        if (!match) {
            return null;
        }
        const day = Number(match[1]);
        const month = Number(match[2]);
        const year = Number(match[3]);
        const date = new Date(year, month - 1, day);
        if (
            date.getFullYear() !== year ||
            date.getMonth() !== month - 1 ||
            date.getDate() !== day
        ) {
            return null;
        }
        date.setHours(0, 0, 0, 0);
        return date;
    }

    function validateCreateForm() {
        let isValid = true;

        const tenantName = tenantNameInput.value.trim();
        if (!tenantName) {
            isValid = setFieldError(tenantNameInput, "tenantNameError", "Tên người thuê trọ không được để trống.") && isValid;
        } else if (tenantName.length < 5 || tenantName.length > 50) {
            isValid = setFieldError(tenantNameInput, "tenantNameError", "Tên người thuê trọ phải có độ dài từ 5 đến 50 ký tự.") && isValid;
        } else if (!/^[\p{L} ]+$/u.test(tenantName)) {
            isValid = setFieldError(tenantNameInput, "tenantNameError", "Tên người thuê trọ không được chứa ký tự số và ký tự đặc biệt.") && isValid;
        } else {
            setFieldError(tenantNameInput, "tenantNameError", "");
        }

        const phoneNumber = phoneNumberInput.value.trim();
        if (!phoneNumber) {
            isValid = setFieldError(phoneNumberInput, "phoneNumberError", "Số điện thoại không được để trống.") && isValid;
        } else if (!/^[0-9]{10}$/.test(phoneNumber)) {
            isValid = setFieldError(phoneNumberInput, "phoneNumberError", "Số điện thoại chỉ được chứa số và phải có đúng 10 ký tự.") && isValid;
        } else {
            setFieldError(phoneNumberInput, "phoneNumberError", "");
        }

        const startDateStr = startDateInput.value.trim();
        if (!startDateStr) {
            isValid = setFieldError(startDateInput, "startDateError", "Ngày bắt đầu thuê không được để trống.") && isValid;
        } else {
            const parsedDate = parseStrictDdMmYyyy(startDateStr);
            if (!parsedDate) {
                isValid = setFieldError(startDateInput, "startDateError", "Ngày bắt đầu thuê phải đúng định dạng dd-mm-yyyy.") && isValid;
            } else {
                const today = new Date();
                today.setHours(0, 0, 0, 0);
                if (parsedDate < today) {
                    isValid = setFieldError(startDateInput, "startDateError", "Ngày bắt đầu thuê không được là ngày trong quá khứ.") && isValid;
                } else {
                    setFieldError(startDateInput, "startDateError", "");
                }
            }
        }

        const paymentMethodId = paymentMethodInput.value.trim();
        if (!paymentMethodId) {
            isValid = setFieldError(paymentMethodInput, "paymentMethodIdError", "Hình thức thanh toán không được để trống.") && isValid;
        } else {
            setFieldError(paymentMethodInput, "paymentMethodIdError", "");
        }

        const note = noteInput.value.trim();
        if (note.length > 200) {
            isValid = setFieldError(noteInput, "noteError", "Ghi chú không được vượt quá 200 ký tự.") && isValid;
        } else {
            setFieldError(noteInput, "noteError", "");
        }

        return isValid;
    }

    function updateNoteCounter() {
        if (noteInput && noteCharCount) {
            noteCharCount.textContent = noteInput.value.length + "/200";
        }
    }

    function resetCreateFormState() {
        if (!createForm) {
            return;
        }
        createForm.reset();
        tenantNameInput.value = "";
        phoneNumberInput.value = "";
        startDateInput.value = "";
        paymentMethodInput.value = "";
        noteInput.value = "";
        setFieldError(tenantNameInput, "tenantNameError", "");
        setFieldError(phoneNumberInput, "phoneNumberError", "");
        setFieldError(startDateInput, "startDateError", "");
        setFieldError(paymentMethodInput, "paymentMethodIdError", "");
        setFieldError(noteInput, "noteError", "");
        updateNoteCounter();
    }

    if (noteInput) {
        noteInput.addEventListener("input", updateNoteCounter);
        updateNoteCounter();
    }

    if (createForm) {
        createForm.addEventListener("submit", function (event) {
            if (!validateCreateForm()) {
                event.preventDefault();
                event.stopPropagation();
            }
        });
    }

    if (btnCancelCreate) {
        btnCancelCreate.addEventListener("click", resetCreateFormState);
    }

    if (btnOpenCreateModal) {
        btnOpenCreateModal.addEventListener("click", resetCreateFormState);
    }

    if (createModalEl && createModalEl.getAttribute("data-open-on-load") === "true") {
        const createModal = new bootstrap.Modal(createModalEl);
        createModal.show();
    }

    updateSelectionState();
});
