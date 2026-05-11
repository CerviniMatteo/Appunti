package com.example.lib;

import org.ejml.simple.SimpleMatrix;

import static org.apache.commons.math3.util.FastMath.*;

public class DCT {
    // =========================================================
    // DCT 2D
    // =========================================================
    public static SimpleMatrix DCT2(SimpleMatrix signal) {

            int n = signal.getNumRows();
            int m = signal.getNumCols();

            SimpleMatrix Dn = computeDMatrix(n);
            SimpleMatrix Dm = computeDMatrix(m);

            SimpleMatrix temp = Dn.mult(signal);

            return temp.mult(Dm.transpose());
    }

    // =========================================================
    // IDCT 2D
    // =========================================================
    public static SimpleMatrix IDCT2(SimpleMatrix signal) {
        int n = signal.getNumRows();
        int m = signal.getNumCols();

        SimpleMatrix Dn = computeDMatrix(n);
        SimpleMatrix Dm = computeDMatrix(m);

        return Dn.transpose().mult(signal).mult(Dm);
    }

    // =========================================================
    // D MATRIX
    // =========================================================
    private static SimpleMatrix computeDMatrix(int size) {

        double[][] D = new double[size][size];

        for (int j = 0; j < size; j++) {
            D[0][j] = 1.0 / sqrt(size);
        }

        for (int i = 1; i < size; i++) {
            for (int j = 0; j < size; j++) {
                D[i][j] = sqrt(2.0 / size) *
                        cos(PI * (j + 0.5) * i / size);
            }
        }

        return new SimpleMatrix(D);
    }
}