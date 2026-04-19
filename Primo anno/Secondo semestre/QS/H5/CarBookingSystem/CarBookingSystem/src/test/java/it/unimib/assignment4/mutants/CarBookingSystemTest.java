package it.unimib.assignment4.mutants;

import it.unimib.assignment4.Car;
import it.unimib.assignment4.CarBookingSystem;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class CarBookingSystemTest {

    private Car createStandardCar() {
        return new Car("Toyota", 50.0, false);
    }

    private Car createLuxuryCar() {
        return new Car("BMW", 100.0, true);
    }

    // -----------------------------
    // 1. Member discount (10%)
    // -----------------------------
    @Test
    void testMemberDiscountAppliedCorrectly() {
        CarBookingSystem system = new CarBookingSystem(2);
        system.addCar(createStandardCar());

        double before = system.getTotalCost();
        system.applyDiscount(true);

        assertEquals(before * 0.90, system.getTotalCost(), 0.0001);
        assertTrue(system.isDiscountApplied());
    }

    // -----------------------------
    // 2. Bulk discount (>= 3 cars)
    // -----------------------------
    @Test
    void testBulkDiscountForThreeCars() {
        CarBookingSystem system = new CarBookingSystem(1);

        system.addCar(createStandardCar());
        system.addCar(createStandardCar());
        system.addCar(createStandardCar());

        double before = system.getTotalCost();
        system.applyDiscount(false);

        assertEquals(before * 0.95, system.getTotalCost(), 0.0001);
        assertTrue(system.isDiscountApplied());
    }

    // -----------------------------
    // 3. Discount flag must be set
    // -----------------------------
    @Test
    void testDiscountFlagSetForMember() {
        CarBookingSystem system = new CarBookingSystem(1);
        system.addCar(createStandardCar());

        system.applyDiscount(true);

        assertTrue(system.isDiscountApplied());
    }

    // -----------------------------
    // 4–5. Insurance logic
    // -----------------------------
    @Test
    void testInsuranceRequiredForLuxuryCar() {
        CarBookingSystem system = new CarBookingSystem(1);
        system.addCar(createLuxuryCar());

        assertTrue(system.requiresInsurance());
    }

    @Test
    void testInsuranceNotRequiredForStandardCars() {
        CarBookingSystem system = new CarBookingSystem(1);
        system.addCar(createStandardCar());

        assertFalse(system.requiresInsurance());
    }

    // -----------------------------
    // 6. Full payment clears balance
    // -----------------------------
    @Test
    void testFullPaymentClearsCost() {
        CarBookingSystem system = new CarBookingSystem(1);
        system.addCar(createStandardCar());

        double cost = system.getTotalCost();
        boolean result = system.processPayment(cost);

        assertTrue(result);
        assertEquals(0.0, system.getTotalCost(), 0.0001);
    }

    // -----------------------------
    // 7. Partial payment reduces balance correctly
    // -----------------------------
    @Test
    void testPartialPaymentReducesCost() {
        CarBookingSystem system = new CarBookingSystem(1);
        system.addCar(createStandardCar());

        double initial = system.getTotalCost();
        system.processPayment(20.0);

        assertEquals(initial - 20.0, system.getTotalCost(), 0.0001);
        assertFalse(system.getTotalCost() == 0.0);
    }

    // -----------------------------
    // 8. Correct cost calculation per car
    // -----------------------------
    @Test
    void testCostCalculationPerCar() {
        CarBookingSystem system = new CarBookingSystem(3);
        system.addCar(createStandardCar());

        assertEquals(150.0, system.getTotalCost(), 0.0001); // 50 * 3
    }

    // -----------------------------
    // 9. Multiple cars accumulate correctly
    // -----------------------------
    @Test
    void testMultipleCarsCostAccumulation() {
        CarBookingSystem system = new CarBookingSystem(2);

        system.addCar(createStandardCar()); // 100
        system.addCar(createStandardCar()); // 100

        assertEquals(200.0, system.getTotalCost(), 0.0001);
    }

    // -----------------------------
    // 10. Invalid payment does not change cost
    // -----------------------------
    @Test
    void testInvalidPaymentDoesNotChangeCost() {
        CarBookingSystem system = new CarBookingSystem(1);
        system.addCar(createStandardCar());

        double before = system.getTotalCost();
        boolean result = system.processPayment(0);

        assertFalse(result);
        assertEquals(before, system.getTotalCost(), 0.0001);
    }
}