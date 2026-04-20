package it.unimib.assignment4;

public class Main {
    public static void main(String[] args) {
        // Create a new booking for 5 rental days
        CarBookingSystem booking = new CarBookingSystem(5);

        // Add cars to the booking
        booking.addCar(new Car("Toyota Corolla", 50.00, false));
        booking.addCar(new Car("BMW X5", 120.00, true));
        booking.addCar(new Car("Honda Civic", 45.00, false));

        // Display initial total cost before applying discounts
        System.out.println("Initial Total Cost: $" + booking.getTotalCost());

        // Apply discount for a member customer
        boolean isMember = true;
        booking.applyDiscount(isMember);

        // Display total cost after applying discounts
        System.out.println("Total Cost After Discount: $" + booking.getTotalCost());

        // Check if insurance is required for any of the cars in the booking
        System.out.println("Requires Insurance: " + booking.requiresInsurance());

        // Process payment and display result
        double paymentAmount = 300.00; // Example payment amount
        boolean paymentSuccess = booking.processPayment(paymentAmount);

        if (paymentSuccess) {
            System.out.println("Payment successful! Remaining balance: $" + booking.getTotalCost());
        } else {
            System.out.println("Partial payment made. Remaining balance: $" + booking.getTotalCost());
        }

        // Final status of the booking
        System.out.println("Discount Applied: " + booking.isDiscountApplied());
    }
}
