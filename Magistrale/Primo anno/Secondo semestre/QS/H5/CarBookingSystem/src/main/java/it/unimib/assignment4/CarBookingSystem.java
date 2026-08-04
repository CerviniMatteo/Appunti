package it.unimib.assignment4;

import java.util.ArrayList;
import java.util.List;

public class CarBookingSystem {
    private List<Car> cars;
    private int rentalDays;
    private double totalCost;
    private boolean discountApplied;

    public CarBookingSystem(int rentalDays) {
        this.cars = new ArrayList<>();
        this.rentalDays = rentalDays;
        this.totalCost = 0.0;
        this.discountApplied = false;
    }

    // Add a car to the booking
    public void addCar(Car car) {
        cars.add(car);
        totalCost += car.getDailyRate() * rentalDays;
    }

    // Apply discount based on conditions
    public void applyDiscount(boolean isMember) {
        if (isMember) {
            totalCost *= 0.90; // 10% discount for members
            discountApplied = true;
        } else if (cars.size() >= 3) {
            totalCost *= 0.95; // 5% discount for booking 3 or more cars
            discountApplied = true;
        }
    }

    // Check if insurance is required based on car types
    public boolean requiresInsurance() {
        for (Car car : cars) {
            if (car.isLuxury()) {
                return true; // Insurance required for luxury cars
            }
        }
        return false; // No insurance required otherwise
    }

    // Process payment
    public boolean processPayment(double paymentAmount) {
        if (paymentAmount >= totalCost) {
            totalCost = 0.0; // Full payment clears the balance
            return true;
        } else if (paymentAmount > 0 && paymentAmount < totalCost) {
            totalCost -= paymentAmount; // Partial payment reduces the balance
            return false;
        } else {
            return false; // Invalid or zero payment
        }
    }

    // Get the total cost of the booking
    public double getTotalCost() {
        return totalCost;
    }

    // Get whether a discount was applied
    public boolean isDiscountApplied() {
        return discountApplied;
    }
}
