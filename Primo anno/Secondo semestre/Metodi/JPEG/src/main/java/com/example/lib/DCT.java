package com.example.lib;

import com.example.lib.utils.PlotUtils;
import org.ejml.simple.SimpleMatrix;

import static org.apache.commons.math3.util.FastMath.*;

public class DCT {


    // =========================================================
    // DCT 1D (SIGNALS)
    // =========================================================
    public static void DCT1(double[] f_v) {

        int n = f_v.length;

        SimpleMatrix D = computeDMatrix(n);
        SimpleMatrix x = new SimpleMatrix(n, 1, true, f_v);

        // forward
        SimpleMatrix C = D.mult(x);

        double[] c = C.getDDRM().getData();

        // low-pass filter
        for (int i = n / 2; i < n; i++) {
            c[i] = 0;
        }

        // inverse
        SimpleMatrix xr = D.transpose().mult(new SimpleMatrix(n, 1, true, c));

        double[] f_r = xr.getDDRM().getData();

        PlotUtils.plotSignal(f_v, "Original");
        PlotUtils.plotSignal(c, "DCT coefficients");
        PlotUtils.plotSignal(f_r, "Reconstructed");
    }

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