package com.example;

import org.ejml.simple.SimpleMatrix;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.awt.image.Raster;
import java.io.*;
import java.util.*;

import static org.apache.commons.math3.util.FastMath.*;

public class DCT {
    static String image = "/border_collie.jpeg";
    // =========================================================
    // MAIN
    // =========================================================
    public static void main(String[] args) throws Exception {

        // =========================
        // IMAGE LOAD
        // =========================
        File file = new File(Objects.requireNonNull(DCT.class.getResource(image)).toURI());
        InputStream is = DCT.class.getResourceAsStream(image);
        assert is != null;

        BufferedImage img = ImageIO.read(is);
        ImagePanel.show(img);

        System.out.println("Image size: " + file.length() + " bytes");

        int origWidth = img.getWidth();
        int origHeight = img.getHeight();

        int width = (origWidth % 8 == 0) ? origWidth : (origWidth / 8 + 1) * 8;
        int height = (origHeight % 8 == 0) ? origHeight : (origHeight / 8 + 1) * 8;

        int[][] signal = new int[height][width];

        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {

                if (x < origWidth && y < origHeight) {
                    signal[y][x] = img.getRaster().getSample(x, y, 0);
                } else {
                    int px = Math.min(x, origWidth - 1);
                    int py = Math.min(y, origHeight - 1);
                    signal[y][x] = img.getRaster().getSample(px, py, 0);
                }
            }
        }

        compressWithDCT(signal);
        compressWithJpeg(signal);


        /// =========================
        // DCT 1D (DEBUG / SIGNAL)
        // =========================
        /*double[] testSignal = new double[1000];
        for (int i = 0; i < 1000; i++) {
            testSignal[i] = Math.sin(i * 0.01);
        }

        DCT1(testSignal);*/
    }

    public static void compressWithJpeg(int[][] signal) throws Exception {

        int rows = signal.length;
        int cols = signal[0].length;

        int[][] quantMatrix = {
                {16, 11, 10, 16, 24, 40, 51, 61},
                {12, 12, 14, 19, 26, 58, 60, 55},
                {14, 13, 16, 24, 40, 57, 69, 56},
                {14, 17, 22, 29, 51, 87, 80, 62},
                {18, 22, 37, 56, 68, 109, 103, 77},
                {24, 35, 55, 64, 81, 104, 113, 92},
                {49, 64, 78, 87, 103, 121, 120, 101},
                {72, 92, 95, 98, 112, 100, 103, 99}
        };

        int q = 50;
        double scale = (q < 50) ? 50.0 / q : (100 - q) / 50.0;

        for (int i = 0; i < 8; i++) {
            for (int j = 0; j < 8; j++) {
                quantMatrix[i][j] = Math.max(1,
                        (int) Math.round(quantMatrix[i][j] * scale));
            }
        }

        int[] stream = new int[(rows * cols)];
        int ptr = 0;

        for (int i = 0; i < rows; i += 8) {
            for (int j = 0; j < cols; j += 8) {

                double[][] block = new double[8][8];

                // 1. shift
                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {
                        block[y][x] = signal[i + y][j + x] - 128;
                    }
                }

                // 2. DCT
                double[][] dct = DCT2(new SimpleMatrix(block)).toArray2();

                // 3. quantization
                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {
                        dct[y][x] = Math.round(dct[y][x] / quantMatrix[y][x]);
                    }
                }

                // 4. zigzag → STORE IN STREAM
                int[] zig = zigzag(toIntArray(new SimpleMatrix(dct)));

                for (int k = 0; k < 64; k++) {
                    stream[ptr++] = zig[k];
                }
            }
        }

        int[] rleStream = RLEEncode(stream);

        saveStream(
                rleStream,
                "output/" + image + "-JPEG.txt"
        );

        JPEGDecode(
                new File("output/" + image + "-JPEG.txt"),
                cols,
                rows,
                quantMatrix
        );
    }

    public static int[] zigzag(int[][] block) {
        int[] result = new int[64];

        int[][] index = {
                {0, 1, 5, 6, 14, 15, 27, 28},
                {2, 4, 7, 13, 16, 26, 29, 42},
                {3, 8, 12, 17, 25, 30, 41, 43},
                {9, 11, 18, 24, 31, 40, 44, 53},
                {10, 19, 23, 32, 39, 45, 52, 54},
                {20, 22, 33, 38, 46, 51, 55, 60},
                {21, 34, 37, 47, 50, 56, 59, 61},
                {35, 36, 48, 49, 57, 58, 62, 63}
        };

        for (int y = 0; y < 8; y++) {
            for (int x = 0; x < 8; x++) {
                result[index[y][x]] = block[y][x];
            }
        }

        return result;
    }


    public static int[] RLEEncode(int[] input) {

        List<Integer> out = new ArrayList<>();

        if (input.length == 0) return new int[0];

        int prev = input[0];
        int count = 1;

        for (int i = 1; i < input.length; i++) {

            if (input[i] == prev) {
                count++;
            } else {
                out.add(prev);
                out.add(count);
                prev = input[i];
                count = 1;
            }
        }

        // flush last run
        out.add(prev);
        out.add(count);

        int[] result = new int[out.size()];
        for (int i = 0; i < out.size(); i++) {
            result[i] = out.get(i);
        }

        return result;
    }

    public static void JPEGDecode(
            File file,
            int width,
            int height,
            int[][] quantMatrix
    ) throws IOException {

        DataInputStream in = new DataInputStream(new FileInputStream(file));

        int len = in.readInt();
        int[] rleInput = new int[len];

        for (int i = 0; i < len; i++) {
            rleInput[i] = in.readInt();
        }

        in.close();

        // =========================
        // 1. RLE DECODE
        // =========================
        List<Integer> expandedList = new ArrayList<>();

        for (int i = 0; i < rleInput.length; i += 2) {

            int value = rleInput[i];
            int count = rleInput[i + 1];

            for (int c = 0; c < count; c++) {
                expandedList.add(value);
            }
        }

        int[] input = expandedList.stream().mapToInt(x -> x).toArray();

        // =========================
        // 2. ZIGZAG INDEX
        // =========================
        int[][] zigzagIndex = {
                {0, 1, 5, 6, 14, 15, 27, 28},
                {2, 4, 7, 13, 16, 26, 29, 42},
                {3, 8, 12, 17, 25, 30, 41, 43},
                {9, 11, 18, 24, 31, 40, 44, 53},
                {10, 19, 23, 32, 39, 45, 52, 54},
                {20, 22, 33, 38, 46, 51, 55, 60},
                {21, 34, 37, 47, 50, 56, 59, 61},
                {35, 36, 48, 49, 57, 58, 62, 63}
        };

        int[][] output = new int[height][width];

        int ptr = 0;

        int blocksY = height / 8;
        int blocksX = width / 8;

        for (int by = 0; by < blocksY; by++) {
            for (int bx = 0; bx < blocksX; bx++) {

                double[][] block = new double[8][8];

                // safety check
                if (ptr + 64 > input.length) {
                    throw new RuntimeException(
                            "Stream too short after RLE at block " + by + "," + bx
                    );
                }

                // =========================
                // 3. inverse zig-zag
                // =========================
                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {

                        int idx = zigzagIndex[y][x];
                        block[y][x] = input[ptr + idx];
                    }
                }

                ptr += 64;

                // =========================
                // 4. dequantization
                // =========================
                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {
                        block[y][x] *= quantMatrix[y][x];
                    }
                }

                // =========================
                // 5. IDCT
                // =========================
                double[][] rec = IDCT2(new SimpleMatrix(block)).toArray2();

                // =========================
                // 6. write output
                // =========================
                for (int y = 0; y < 8; y++) {
                    for (int x = 0; x < 8; x++) {

                        int val = (int) Math.round(rec[y][x] + 128);
                        val = Math.max(0, Math.min(255, val));

                        output[by * 8 + y][bx * 8 + x] = val;
                    }
                }
            }
        }

        saveImage(toImage(output), image + "_decompressedJPEG");
    }

    public static void compressWithDCT(int[][] signal) {

        // =====================================================
        // DCT 2D (IMMAGINE)
        // =====================================================

        SimpleMatrix X = new SimpleMatrix(new double[signal.length][signal[0].length]);

        for(int y = 0; y < signal.length; y++) {
            for(int x = 0; x < signal[0].length; x++) {
                X.set(y, x, signal[y][x]);
            }
        }

        SimpleMatrix C = DCT2(X);
        int height = C.numRows();
        int width = C.numCols();


        BufferedImage freqImg = new BufferedImage(width, height, BufferedImage.TYPE_BYTE_GRAY);

        double max = 0;

        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {
                if (!(y == 0 && x == 0)) {
                    max = Math.max(max, Math.abs(C.get(y, x)));
                }
            }
        }

        double logMax = Math.log(1 + max);

        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {

                double coeff = Math.abs(C.get(y, x));
                double logValue = Math.log(1 + coeff);

                int value = (int) (255 * logValue / logMax);
                value = Math.max(0, Math.min(255, value));

                freqImg.getRaster().setSample(x, y, 0, value);
            }
        }

        ImagePanel.show(freqImg);

        // =========================
        // IDCT (RICOSTRUZIONE)
        // =========================
        saveImage(toImage(toIntArray(IDCT2(rasterSimpleMatrix(freqImg)))), image + "_compressedDCT");
}

    public static SimpleMatrix rasterSimpleMatrix(BufferedImage img) {

        Raster raster = img.getRaster();
        int width = raster.getWidth();
        int height = raster.getHeight();

        double[][] data = new double[height][width];

        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {
                data[y][x] = raster.getSample(x, y, 0);
            }
        }

        return new SimpleMatrix(data);
    }

    public static int[][] toIntArray(SimpleMatrix m) {

        int rows = m.numRows();
        int cols = m.numCols();

        int[][] out = new int[rows][cols];

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {

                out[i][j] = (int) Math.round(m.get(i, j));
            }
        }

        return out;
    }

    public static BufferedImage toImage(int[][] m) {

        int h = m.length;
        int w = m[0].length;

        BufferedImage img = new BufferedImage(w, h, BufferedImage.TYPE_BYTE_GRAY);

        for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {

                int v = Math.max(0, Math.min(255, m[y][x]));

                img.getRaster().setSample(x, y, 0, v);
            }
        }

        return img;
    }

    // =========================================================
    // DCT 1D (SEGNALI)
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

        PlotUtils.plotSignal(f_v, "Originale");
        PlotUtils.plotSignal(c, "DCT coeff");
        PlotUtils.plotSignal(f_r, "Ricostruito");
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

    public static void saveImage(BufferedImage img, String name) {
        try {

            // 1. crea cartella output
            File dir = new File("output");
            if (!dir.exists()) {
                dir.mkdirs();
            }

            // 2. file finale
            File output = new File(dir, name + ".jpeg");

            // 3. scrittura corretta
            ImageIO.write(img, "jpeg", output);

            System.out.println("Saved: " + output.getAbsolutePath());
            System.out.println("Image size: " + output.length() + " bytes");

        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public static void saveStream(int[] stream, String path) throws Exception {

        try (DataOutputStream out = new DataOutputStream(new FileOutputStream(path))) {

            out.writeInt(stream.length);

            for (int v : stream) {
                out.writeInt(v);
            }
        }
    }
}