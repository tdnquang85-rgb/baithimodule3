package com.quanlythuetro.util;

import com.quanlythuetro.dao.PaymentMethodDAO;
import com.quanlythuetro.model.RentalRoom;

import java.sql.SQLException;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.ResolverStyle;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.regex.Pattern;

public final class RentalValidator {
    private static final Pattern TENANT_NAME_PATTERN = Pattern.compile("^[\\p{L} ]+$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^\\d{10}$");
    private static final DateTimeFormatter INPUT_DATE_FORMAT =
            DateTimeFormatter.ofPattern("dd-MM-uuuu").withResolverStyle(ResolverStyle.STRICT);

    private RentalValidator() {
    }

    public static ValidationResult validate(
            String tenantNameRaw,
            String phoneNumberRaw,
            String startDateRaw,
            String paymentMethodIdRaw,
            String noteRaw,
            PaymentMethodDAO paymentMethodDAO) throws SQLException {

        Map<String, String> errors = new LinkedHashMap<>();

        String tenantName = tenantNameRaw == null
                ? ""
                : Normalizer.normalize(tenantNameRaw.trim().replaceAll("\\s+", " "), Normalizer.Form.NFC);
        if (tenantName.isEmpty()) {
            errors.put("tenantName", "Tên người thuê trọ không được để trống.");
        } else if (tenantName.length() < 5 || tenantName.length() > 50) {
            errors.put("tenantName", "Tên người thuê trọ phải có độ dài từ 5 đến 50 ký tự.");
        } else if (!TENANT_NAME_PATTERN.matcher(tenantName).matches()) {
            errors.put("tenantName", "Tên người thuê trọ không được chứa ký tự số và ký tự đặc biệt.");
        }

        String phoneNumber = phoneNumberRaw == null ? "" : phoneNumberRaw.trim();
        if (phoneNumber.isEmpty()) {
            errors.put("phoneNumber", "Số điện thoại không được để trống.");
        } else if (!PHONE_PATTERN.matcher(phoneNumber).matches()) {
            errors.put("phoneNumber", "Số điện thoại chỉ được chứa chữ số và phải có đúng 10 chữ số.");
        }

        String startDateStr = startDateRaw == null ? "" : startDateRaw.trim();
        LocalDate parsedStartDate = null;
        if (startDateStr.isEmpty()) {
            errors.put("startDate", "Ngày bắt đầu thuê trọ không được để trống.");
        } else {
            try {
                parsedStartDate = LocalDate.parse(startDateStr, INPUT_DATE_FORMAT);
                if (parsedStartDate.isBefore(LocalDate.now())) {
                    errors.put("startDate", "Ngày bắt đầu thuê trọ không được là ngày trong quá khứ.");
                }
            } catch (DateTimeParseException ex) {
                errors.put("startDate", "Ngày bắt đầu thuê trọ phải đúng định dạng dd-mm-yyyy.");
            }
        }

        Integer paymentMethodId = null;
        String paymentMethodStr = paymentMethodIdRaw == null ? "" : paymentMethodIdRaw.trim();
        if (paymentMethodStr.isEmpty()) {
            errors.put("paymentMethodId", "Vui lòng chọn hình thức thanh toán.");
        } else {
            try {
                int parsedId = Integer.parseInt(paymentMethodStr);
                if (!paymentMethodDAO.existsById(parsedId)) {
                    errors.put("paymentMethodId", "Hình thức thanh toán không hợp lệ.");
                } else {
                    paymentMethodId = parsedId;
                }
            } catch (NumberFormatException ex) {
                errors.put("paymentMethodId", "Hình thức thanh toán không hợp lệ.");
            }
        }

        String note = noteRaw == null ? "" : noteRaw.trim();
        if (note.length() > 200) {
            errors.put("note", "Ghi chú không được vượt quá 200 ký tự.");
        }

        RentalRoom validRoom = null;
        if (errors.isEmpty()) {
            validRoom = new RentalRoom();
            validRoom.setTenantName(tenantName);
            validRoom.setPhoneNumber(phoneNumber);
            validRoom.setStartDate(parsedStartDate);
            validRoom.setPaymentMethodId(paymentMethodId);
            validRoom.setNote(note);
        }

        return new ValidationResult(errors, validRoom);
    }

    public static class ValidationResult {
        private final Map<String, String> errors;
        private final RentalRoom validRoom;

        public ValidationResult(Map<String, String> errors, RentalRoom validRoom) {
            this.errors = errors;
            this.validRoom = validRoom;
        }

        public boolean isValid() {
            return errors.isEmpty();
        }

        public Map<String, String> getErrors() {
            return errors;
        }

        public RentalRoom getValidRoom() {
            return validRoom;
        }
    }
}
