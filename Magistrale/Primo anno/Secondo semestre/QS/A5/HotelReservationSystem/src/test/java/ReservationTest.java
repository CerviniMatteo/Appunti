package org.example;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class ReservationTest {

    // -------------------------
    // ROOM + TOTAL COST
    // -------------------------

    @Test
    void testAddRoomAndTotalCost() {
        Reservation reservation = new Reservation();

        reservation.addRoom(new Room("Standard", 100));
        reservation.addRoom(new Room("Deluxe", 200));

        assertEquals(300, reservation.getTotalCost(), 0.001);
    }

    // -------------------------
    // DISCOUNT TESTS
    // -------------------------

    @Test
    void testVIPDiscount() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 200));
        reservation.addRoom(new Room("Deluxe", 200));

        reservation.applyDiscount(true);

        assertEquals(340, reservation.getTotalCost(), 0.001); // 400 - 15%
    }

    @Test
    void testVIPOverridesEverything() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("A", 300));
        reservation.addRoom(new Room("B", 300));
        reservation.addRoom(new Room("C", 300));

        reservation.applyDiscount(true);

        assertEquals(765, reservation.getTotalCost(), 0.001); // 900 - 15%
    }

    @Test
    void testThreeRoomsLargeDiscount() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("A", 200));
        reservation.addRoom(new Room("B", 200));
        reservation.addRoom(new Room("C", 200));

        reservation.applyDiscount(false);

        assertEquals(540, reservation.getTotalCost(), 0.001); // 600 - 10%
    }

    @Test
    void testThreeRoomsButBelow500NoDiscount() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("A", 100));
        reservation.addRoom(new Room("B", 100));
        reservation.addRoom(new Room("C", 100));

        reservation.applyDiscount(false);

        assertEquals(300, reservation.getTotalCost(), 0.001);
    }

    @Test
    void testTwoRoomsDiscount() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("A", 100));
        reservation.addRoom(new Room("B", 100));

        reservation.applyDiscount(false);

        assertEquals(190, reservation.getTotalCost(), 0.001); // 200 - 5%
    }

    @Test
    void testSingleRoomNoDiscount() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("A", 150));

        reservation.applyDiscount(false);

        assertEquals(150, reservation.getTotalCost(), 0.001);
    }

    @Test
    void testBoundaryExactly500No10PercentDiscount() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("A", 250));
        reservation.addRoom(new Room("B", 250));
        reservation.addRoom(new Room("C", 50));

        reservation.applyDiscount(false);

        assertEquals(550 * 0.90, reservation.getTotalCost(), 0.001);
    }

    // -------------------------
    // BREAKFAST LOGIC
    // -------------------------

    @Test
    void testBreakfastIncluded() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Suite", 300));
        reservation.addRoom(new Room("Standard", 100));

        assertTrue(reservation.isBreakfastIncluded());
    }

    @Test
    void testBreakfastNotIncluded() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        assertFalse(reservation.isBreakfastIncluded());
    }

    @Test
    void testMultipleRoomsNoSuite() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));
        reservation.addRoom(new Room("Deluxe", 200));

        assertFalse(reservation.isBreakfastIncluded());
    }

    // -------------------------
    // PAYMENT LOGIC
    // -------------------------

    @Test
    void testFullPayment() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        boolean result = reservation.processPayment(100);

        assertTrue(result);
        assertEquals(100, reservation.getTotalCost(), 0.001);
    }

    @Test
    void testPartialPayment() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        boolean result = reservation.processPayment(30);

        assertFalse(result);
        assertEquals(70, reservation.getTotalCost(), 0.001);
    }

    @Test
    void testMultiplePartialPayments() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 200));

        reservation.processPayment(50);
        reservation.processPayment(50);

        assertFalse(reservation.processPayment(0));
        assertEquals(100, reservation.getTotalCost(), 0.001);
    }

    @Test
    void testInvalidPaymentZero() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        boolean result = reservation.processPayment(0);

        assertFalse(result);
        assertEquals(100, reservation.getTotalCost(), 0.001);
    }

    @Test
    void testOverPaymentStillAccepted() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        boolean result = reservation.processPayment(150);

        assertTrue(result);
    }

    @Test
    void testPartialPaymentExactBoundary() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        reservation.processPayment(99.999);

        assertEquals(0.001, reservation.getTotalCost(), 0.001);
    }

    // -------------------------
    // CANCELLATION LOGIC
    // -------------------------

    @Test
    void testCannotCancelAfterPayment() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));
        reservation.processPayment(100);

        assertFalse(reservation.canCancelReservation());
    }

    @Test
    void testCannotCancelNonRefundableRoom() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Non-refundable", 100));

        assertFalse(reservation.canCancelReservation());
    }

    @Test
    void testCanCancel() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        assertTrue(reservation.canCancelReservation());
    }

    @Test
    void testCannotCancelIfAnyNonRefundableExists() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));
        reservation.addRoom(new Room("Non-refundable", 200));

        assertFalse(reservation.canCancelReservation());
    }

    @Test
    void testCanCancelAfterPartialPayment() {
        Reservation reservation = new Reservation();
        reservation.addRoom(new Room("Standard", 100));

        reservation.processPayment(50);

        assertTrue(reservation.canCancelReservation());
    }

    // -------------------------
    // EDGE CASES
    // -------------------------

    @Test
    void testEmptyReservation() {
        Reservation reservation = new Reservation();

        assertEquals(0, reservation.getTotalCost(), 0.001);
        assertTrue(reservation.canCancelReservation());
        assertFalse(reservation.isBreakfastIncluded());
    }
}