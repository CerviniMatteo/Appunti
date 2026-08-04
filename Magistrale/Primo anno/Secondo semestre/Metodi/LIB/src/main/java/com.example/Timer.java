package com.example;


import java.util.LinkedHashMap;
import java.util.Map;
public class Timer {
    static Map<Double, Double> measures = new LinkedHashMap<>();
    @FunctionalInterface
    public interface Operation<T> {
        T run();
    }

    /**
     * Runs the given operation and prints elapsed time in milliseconds.
     * @param name Name of the operation for printing
     * @param op   The operation to run
     * @return The result of the operation
     */
    public static <T> T measure(String name, Operation<T> op) {
        return measure(name, op, null);
    }

    public static <T> T measure(String name, Operation<T> op, Double key) {
        long start = System.nanoTime();

        T result = op.run();

        long end = System.nanoTime();
        double micro = (end - start) / 1e9;

        if (key != null) {
            measures.put(key, micro);
        }

        System.out.printf("%s took %.6f s%n", name, micro);

        return result;
    }
}