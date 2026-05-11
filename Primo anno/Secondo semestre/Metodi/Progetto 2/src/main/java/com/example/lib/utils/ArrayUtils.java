package com.example.lib.utils;

import org.apache.commons.math3.analysis.UnivariateFunction;
import org.ejml.simple.SimpleMatrix;

public class ArrayUtils {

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


    public static void shiftBlockBy255(int[][] block) {
        for (int y = 0; y < block.length; y++) {
            for (int x = 0; x < block[0].length; x++) {
                block[y][x] = Math.max(0, Math.min(255, block[y][x]));
            }
        }
    }
}
