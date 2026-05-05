package com.example.lib.utils;

import org.apache.commons.math3.analysis.UnivariateFunction;
import org.ejml.simple.SimpleMatrix;

public class ArrayUtils {

    public static double[] toSignal(UnivariateFunction f,
                                  double startTime,
                                  double sampleRate,
                                  int samples) {

        double[] signal = new double[samples];

        for (int n = 0; n < samples; n++) {
            double t = startTime + n / sampleRate;
            signal[n] = f.value(t);
        }

        return signal;
    }

    public static int[][] toIntArray(SimpleMatrix m) {

        int rows = m.getNumRows();
        int cols = m.getNumCols();

        int[][] out = new int[rows][cols];

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {

                out[i][j] = (int) Math.round(m.get(i, j));
            }
        }

        return out;
    }

    public static void shiftBlockBy128(double[][] block, int[][] signal, int i, int j){
        for (int y = 0; y < 8; y++) {
            for (int x = 0; x < 8; x++) {
                block[y][x] = signal[i + y][j + x] - 128;
            }
        }
    }

    public static void shiftBlockBy255(int[][] output, double[][] signal, int i, int j){
        for (int y = 0; y < 8; y++) {
            for (int x = 0; x < 8; x++) {

                int val = (int) Math.round(signal[y][x] + 128);
                val = Math.max(0, Math.min(255, val));

                output[i * 8 + y][j * 8 + x] = val;
            }
        }
    }
}
