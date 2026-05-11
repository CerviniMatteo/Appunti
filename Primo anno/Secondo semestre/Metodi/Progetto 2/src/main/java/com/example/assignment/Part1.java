package com.example.assignment;

import com.example.lib.DCT;
import com.example.lib.utils.ArrayUtils;
import com.example.lib.utils.PlotUtils;
import com.example.lib.utils.Timer;
import org.ejml.simple.SimpleMatrix;
import org.jtransforms.dct.DoubleDCT_2D;

import java.util.ArrayList;
import java.util.List;

import static com.example.lib.utils.ArrayUtils.*;
import static com.example.lib.utils.Timer.measure;

public class Part1 {
    static class Result {
        int n;
        double myTime;
        double libTime;

        public Result(int n, double myTime, double libTime) {
            this.n = n;
            this.myTime = myTime;
            this.libTime = libTime;
        }
    }

    List<Result> results = new ArrayList<>();

    public void benchmark(int[] sizes) {

        DCT dct = new DCT();

        for (int n : sizes) {

            double[][] matrix = randomMatrix(n);

            double[][] copy1 = deepCopy(matrix);
            double[][] copy2 = deepCopy(matrix);

            SimpleMatrix input = new SimpleMatrix(copy1);

            DoubleDCT_2D lib = new DoubleDCT_2D(n, n);

            // ===== MY DCT =====
            long myTime = measure(() -> {
                dct.DCT2(input);
            }, 3);

            // ===== LIB DCT =====
            long libTime = measure(() -> {
                lib.forward(copy2, true);
            }, 3);

            results.add(new Result(n, myTime, libTime));

            System.out.println("Done N=" + n);
        }

        double[] nValues = new double[results.size()];
        double[] myTimes = new double[results.size()];
        double[] libTimes = new double[results.size()];

        for (int i = 0; i < results.size(); i++) {
            Result r = results.get(i);
            nValues[i] = r.n;
            myTimes[i] = r.myTime;
            libTimes[i] = r.libTime;
        }

        // ===== PLOT =====
        PlotUtils.plotDCTBenchmark(
                nValues,
                myTimes,
                libTimes,
                "DCT2 Benchmark (My vs Library)"
        );
    }

    public static double[][] randomMatrix(int n) {
        double[][] m = new double[n][n];
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                m[i][j] = Math.random();
            }
        }
        return m;
    }
}