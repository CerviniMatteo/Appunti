package com.example.lib.utils;

import org.apache.commons.math3.analysis.UnivariateFunction;
import org.ejml.simple.SimpleMatrix;

import java.util.Arrays;

public class ArrayUtils {

    public static double[][] toDoubleArray(SimpleMatrix m) {

        int rows = m.getNumRows();
        int cols = m.getNumCols();

        double[][] out = new double[rows][cols];

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {

                out[i][j] = Math.round(m.get(i, j));
            }
        }

        return out;
    }

    public static int[][] toIntArray(double[][] m) {

        int rows = m.length;
        int cols = m[0].length;

        int[][] out = new int[rows][cols];

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {

                out[i][j] = (int) Math.round(m[i][j]);
            }
        }

        return out;
    }

    public static double[][] toDoubleArray(int[][] array) {
        double[][] convertedArray = new double[array.length][array[0].length];

        for (int i = 0; i < convertedArray.length; i++) {
            for (int j = 0; j < convertedArray[0].length; j++) {
                convertedArray[i][j] = array[i][j];
            }
        }

        return convertedArray;
    }

    public static double[][] deepCopy(double[][] original) {

        double[][] copy = new double[original.length][];

        for (int i = 0; i < original.length; i++) {
            copy[i] = Arrays.copyOf(original[i], original[i].length);
        }

        return copy;
    }


    public static void shiftBlockBy255(int[][] block) {
        for (int y = 0; y < block.length; y++) {
            for (int x = 0; x < block[0].length; x++) {
                block[y][x] = Math.max(0, Math.min(255, block[y][x]));
            }
        }
    }

    public static boolean equalsWithTolerance(
            double[][] a,
            double[][] b,
            double eps
    ) {
        for (int i = 0; i < a.length; i++) {
            for (int j = 0; j < a[i].length; j++) {

                if (Math.abs(a[i][j] - b[i][j]) > eps) {
                    return false;
                }
            }
        }
        return true;
    }
}
