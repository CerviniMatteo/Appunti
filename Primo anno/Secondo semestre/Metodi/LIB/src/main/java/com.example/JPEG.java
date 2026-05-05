package com.example;

import org.apache.commons.math3.util.Pair;
import org.ejml.simple.SimpleMatrix;

import java.awt.image.BufferedImage;
import java.io.*;

import static com.example.ArrayUtils.*;
import static com.example.DCT.DCT2;
import static com.example.DCT.IDCT2;
import static com.example.ImageUtils.*;

public class JPEG {

    static String image;
    static int q = 95;

    public static void main(String[] args) {
        try {
            Pair<String, BufferedImage> imgPair = ImagePicker.show();
            new JPEG().compressWithJpeg(imgPair);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // =========================
    // ENCODE + DECODE
    // =========================
    public void compressWithJpeg(Pair<String, BufferedImage> imgPair) throws Exception {

        image = imgPair.getFirst();

        int[][] signal = convertImageToArray(imgPair.getSecond());

        int rows = signal.length;
        int cols = signal[0].length;
        int origCols = imgPair.getSecond().getWidth();
        int origRows = imgPair.getSecond().getHeight();

        int[][] quantMatrix = computeQuantizationMatrix(q);

        int[][] output;

        // =========================
        // ENCODE (didattica)
        // =========================
        output = JPEGEncode(signal, q);

        // =========================
        // DECODE (didattica)
        // =========================
        int[][] decoded = JPEGDecode(output, quantMatrix, rows, cols, origRows, origCols);

        // salva come raw grayscale pgm (nessuna libreria, nessuna compressione)
        saveRawPGM(decoded, "output/" + image + "_decoded.pgm");

        // salva anche il segnale originale come pgm per confronto visivo
        int[][] originalCropped = new int[origRows][origCols];
        for (int y = 0; y < origRows; y++)
            System.arraycopy(signal[y], 0, originalCropped[y], 0, origCols);
        saveRawPGM(originalCropped, "output/" + image + "_original.pgm");


        // salva come jpeg (con compressione, per confronto visivo)
        saveAsJpeg(decoded, "output/" + image + "_decoded.jpg");
    }

    public static int[][] JPEGEncode(int[][] signal, int q) {

        int rows = signal.length;
        int cols = signal[0].length;

        int[][] quantMatrix = computeQuantizationMatrix(q);
        int[][] quantized = new int[rows][cols];

        for (int i = 0; i < rows; i += 8) {
            for (int j = 0; j < cols; j += 8) {

                double[][] block = new double[8][8];

                // shift [0,255] → [-128,127]
                shiftBlockBy128(block, signal, i, j);

                // DCT
                double[][] dct = DCT2(new SimpleMatrix(block)).toArray2();

                // quantizzazione
                quantizeDCT(dct, quantMatrix);

                // salva
                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {
                        quantized[i + y][j + x] = (int) dct[y][x];
                    }
                }
            }
        }

        return quantized;
    }

    // =========================
    // DECODE
    // =========================
    private static int[][] JPEGDecode(
            int[][] input,
            int[][] quantMatrix,
            int rows,
            int cols,
            int origRows,
            int origCols
    ) {
        int[][] output = new int[rows][cols];

        for (int by = 0; by < rows; by += 8) {
            for (int bx = 0; bx < cols; bx += 8) {

                double[][] block = new double[8][8];

                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {
                        block[y][x] = input[by + y][bx+ x];
                    }
                }

                dequantizeDCT(quantMatrix, block);

                // 2. IDCT
                double[][] spatial = IDCT2(new SimpleMatrix(block)).toArray2();

                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {
                        int val = (int) Math.round(spatial[y][x] + 128);
                        output[by+ y][bx+ x] = Math.max(0, Math.min(255, val));
                    }
                }
            }
        }

        // ritaglia alle dimensioni originali
        int[][] cropped = new int[origRows][origCols];
        for (int y = 0; y < origRows; y++)
            System.arraycopy(output[y], 0, cropped[y], 0, origCols);

        return cropped;
    }

    private static void saveRawPGM(int[][] pixels, String path) throws IOException {
        int h = pixels.length;
        int w = pixels[0].length;

        try (BufferedWriter bw = new BufferedWriter(new FileWriter(path))) {
            bw.write("P2\n");           // P2 = PGM ASCII (leggibile, ottimo per debug)
            bw.write(w + " " + h + "\n");
            bw.write("255\n");
            for (int[] row : pixels) {
                StringBuilder sb = new StringBuilder();
                for (int v : row) sb.append(v).append(" ");
                bw.write(sb.toString().trim() + "\n");
            }
        }
    }

    private static void saveAsJpeg(int[][] pixels, String path) throws IOException {
        int h = pixels.length;
        int w = pixels[0].length;

        BufferedImage img = new BufferedImage(w, h, BufferedImage.TYPE_BYTE_GRAY);
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
                img.getRaster().setSample(x, y, 0, pixels[y][x]);

        javax.imageio.ImageIO.write(img, "jpeg", new File(path));
    }

    // =========================
    // UTILS
    // =========================
    private static void quantizeDCT(double[][] dct, int[][] qM) {
        for (int y = 0; y < 8; y++)
            for (int x = 0; x < 8; x++)
                dct[y][x] = Math.round(dct[y][x] / qM[y][x]);
    }

    private static void dequantizeDCT(int[][] qM, double[][] block) {
        for (int y = 0; y < 8; y++)
            for (int x = 0; x < 8; x++)
                block[y][x] *= qM[y][x];
    }

    private static int[][] computeQuantizationMatrix(int q) {
        int[][] base = {
                {16, 11, 10, 16, 24, 40, 51, 61},
                {12, 12, 14, 19, 26, 58, 60, 55},
                {14, 13, 16, 24, 40, 57, 69, 56},
                {14, 17, 22, 29, 51, 87, 80, 62},
                {18, 22, 37, 56, 68, 109, 103, 77},
                {24, 35, 55, 64, 81, 104, 113, 92},
                {49, 64, 78, 87, 103, 121, 120, 101},
                {72, 92, 95, 98, 112, 100, 103, 99}
        };

        double scale = (q < 50) ? (50.0 / q) : ((100.0 - q) / 50.0);

        int[][] qM = new int[8][8];
        for (int i = 0; i < 8; i++)
            for (int j = 0; j < 8; j++)
                qM[i][j] = Math.max(1, (int) Math.round(base[i][j] * scale));

        return qM;
    }
}