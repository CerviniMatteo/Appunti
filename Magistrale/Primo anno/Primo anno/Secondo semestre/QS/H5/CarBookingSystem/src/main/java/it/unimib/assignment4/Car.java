package it.unimib.assignment4;

public class Car {
    private String model;
    private double dailyRate;
    private boolean isLuxury;

    public Car(String model, double dailyRate, boolean isLuxury) {
        this.model = model;
        this.dailyRate = dailyRate;
        this.isLuxury = isLuxury;
    }

    public String getModel() {
        return model;
    }

    public double getDailyRate() {
        return dailyRate;
    }

    public boolean isLuxury() {
        return isLuxury;
    }
}
