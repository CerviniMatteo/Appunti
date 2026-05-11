package com.example.lib.utils;


public class Timer {
    @FunctionalInterface
    public interface Operation<T> {
        T run();
    }

    /**
     * Runs the given operation and prints elapsed time in milliseconds.
     * @param r  The operation to run
     * @param repetitions The number of repetitions for a more robust benchmark
     * @return The result of the operation
     */
    public static long measure(Runnable r, int repetitions) {
        long total = 0;

        for (int i = 0; i < repetitions; i++) {
            long start = System.nanoTime();
            r.run();
            long end = System.nanoTime();
            total += (end - start);
        }

        return total / repetitions;
    }
}