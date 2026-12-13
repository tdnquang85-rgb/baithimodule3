package com.quanlythuetro.util;

import com.quanlythuetro.dao.PaymentMethodDAO;
import com.quanlythuetro.model.RentalRoom;
import org.junit.Test;

import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Set;

import static org.junit.Assert.*;

public class RentalValidatorTest {

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd-MM-yyyy");

    private final PaymentMethodDAO stubPaymentMethodDAO = new PaymentMethodDAO() {
        @Override
        public boolean existsById(int paymentMethodId) {
            return Set.of(1, 2, 3).contains(paymentMethodId);
        }
    };

    @Test
    public void testValidRentalInputWithoutNote() throws SQLException {
        String todayStr = LocalDate.now().format(FMT);
        RentalValidator.ValidationResult result = RentalValidator.validate(
                "Nguyễn Văn An", "0912345678", todayStr, "1", "", stubPaymentMethodDAO
        );
        assertTrue(result.isValid());
        RentalRoom room = result.getValidRoom();
        assertNotNull(room);
        assertEquals("Nguyễn Văn An", room.getTenantName());
        assertEquals("0912345678", room.getPhoneNumber());
        assertEquals(LocalDate.now(), room.getStartDate());
        assertEquals(1, room.getPaymentMethodId());
        room.setRoomId(1);
        assertEquals("PT-001", room.getRoomCode());
        assertEquals(todayStr, room.getFormattedStartDate());
    }

    @Test
    public void testInvalidTenantNameRules() throws SQLException {
        String futureStr = LocalDate.now().plusDays(1).format(FMT);

        // Too short (< 5)
        assertFalse(RentalValidator.validate("An", "0912345678", futureStr, "1", null, stubPaymentMethodDAO).isValid());
        // Too long (> 50)
        String longName = "Nguyễn ".repeat(10);
        assertFalse(RentalValidator.validate(longName, "0912345678", futureStr, "1", null, stubPaymentMethodDAO).isValid());
        // Contains digit
        assertFalse(RentalValidator.validate("Nguyễn Văn An 2", "0912345678", futureStr, "1", null, stubPaymentMethodDAO).isValid());
        // Contains special char
        assertFalse(RentalValidator.validate("Nguyễn Văn @An", "0912345678", futureStr, "1", null, stubPaymentMethodDAO).isValid());
    }

    @Test
    public void testInvalidPhoneNumberRules() throws SQLException {
        String futureStr = LocalDate.now().plusDays(1).format(FMT);

        assertFalse(RentalValidator.validate("Nguyễn Văn An", "091234567", futureStr, "1", null, stubPaymentMethodDAO).isValid());
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "09123456789", futureStr, "1", null, stubPaymentMethodDAO).isValid());
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "091234567a", futureStr, "1", null, stubPaymentMethodDAO).isValid());
    }

    @Test
    public void testInvalidStartDateRules() throws SQLException {
        String yesterdayStr = LocalDate.now().minusDays(1).format(FMT);

        // Past date
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "0912345678", yesterdayStr, "1", null, stubPaymentMethodDAO).isValid());
        // Wrong format yyyy-MM-dd
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "0912345678", "2026-12-20", "1", null, stubPaymentMethodDAO).isValid());
        // Impossible calendar date
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "0912345678", "31-02-2027", "1", null, stubPaymentMethodDAO).isValid());
    }

    @Test
    public void testInvalidPaymentMethodAndNoteLength() throws SQLException {
        String futureStr = LocalDate.now().plusDays(1).format(FMT);

        // Invalid payment method
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "0912345678", futureStr, "4", null, stubPaymentMethodDAO).isValid());
        // Note > 200 chars
        String longNote = "a".repeat(201);
        assertFalse(RentalValidator.validate("Nguyễn Văn An", "0912345678", futureStr, "2", longNote, stubPaymentMethodDAO).isValid());
        // Note == 200 chars is valid
        String exactNote = "a".repeat(200);
        assertTrue(RentalValidator.validate("Nguyễn Văn An", "0912345678", futureStr, "3", exactNote, stubPaymentMethodDAO).isValid());
    }
}
