package com.example.lib;

import org.apache.commons.math3.util.Pair;
import org.ejml.simple.SimpleMatrix;
import java.awt.image.BufferedImage;
import java.io.*;
import static com.example.lib.DCT.DCT2;
import static com.example.lib.utils.ArrayUtils.*;
import static com.example.lib.utils.ImageUtils.*;

public class JPEG {

    static String image;
    static int q = 50;

    static int[][] zigzagMatrix = {
            {0,1,5,6,14,15,27,28},
            {2,4,7,13,16,26,29,42},
            {3,8,12,17,25,30,41,43},
            {9,11,18,24,31,40,44,53},
            {10,19,23,32,39,45,52,54},
            {20,22,33,38,46,51,55,60},
            {21,34,37,47,50,56,59,61},
            {35,36,48,49,57,58,62,63}
    };

    // =========================
    // ENCODE
    // =========================
    public void compressWithJpeg(Pair<String, BufferedImage> imgPair) {

        image = imgPair.getFirst();
        int origRows = imgPair.getSecond().getHeight();
        int origCols = imgPair.getSecond().getWidth();
        int[][] signal = convertImageToArray(imgPair.getSecond());

        int rows = signal.length;
        int cols = signal[0].length;
    }

    // =========================
    // BLOCK PIPELINE
    // =========================

    /** Shift, DCT, quantize e zigzag di un blocco 8x8 → array di 64 coefficienti. */
    private static int[] computeBlockCoefficients(int[][] signal, int row, int col, int[][] quantMatrix) {
        double[][] block = new double[8][8];
        shiftBlockBy128(block, signal, row, col);

        double[][] dct = DCT2(new SimpleMatrix(block)).toArray2();
        return new int[0];
    }


}