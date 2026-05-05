package com.example.lib;

import com.example.lib.utils.BitReader;
import com.example.lib.utils.BitWriter;
import org.apache.commons.math3.util.Pair;
import org.ejml.simple.SimpleMatrix;

import java.awt.image.BufferedImage;
import java.io.*;
import java.util.ArrayList;
import java.util.List;

import static com.example.lib.DCT.DCT2;
import static com.example.lib.DCT.IDCT2;
import static com.example.lib.utils.ArrayUtils.*;
import static com.example.lib.utils.ImageUtils.*;
import static com.example.lib.RLEE.*;

public class JPEG {

    static String image;
    static int q = 95;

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
    public void compressWithJpeg(Pair<String, BufferedImage> imgPair) throws Exception {

        image = imgPair.getFirst();
        int[][] signal = convertImageToArray(imgPair.getSecond());

        int rows = signal.length;
        int cols = signal[0].length;

        int[][] quantMatrix = computeQuantizationMatrix(q);

        File file = new File("output/" + image + ".bin");

        try (DataOutputStream out = new DataOutputStream(new FileOutputStream(file))) {

            // HEADER
            out.writeInt(rows);
            out.writeInt(cols);

            BitWriter bw = new BitWriter(out);

            for (int i = 0; i < rows; i += 8) {
                for (int j = 0; j < cols; j += 8) {

                    double[][] block = new double[8][8];

                    shiftBlockBy128(block, signal, i, j);

                    double[][] dct = DCT2(new SimpleMatrix(block)).toArray2();

                    quantizeDCT(dct, quantMatrix);

                    int[] zig = zigzag(toIntArray(new SimpleMatrix(dct)));

                    List<Integer> rle = RLEEncode(zig);

                    // BIT PACKING
                    for (int k = 0; k < rle.size(); k += 2) {

                        int run = rle.get(k);
                        int val = rle.get(k + 1);

                        bw.writeBits(run, 8);         // run
                        bw.writeBits(val, 16);        // value
                    }

                    // END OF BLOCK
                    bw.writeBits(0, 8);
                    bw.writeBits(0, 16);
                }
            }

            bw.flush();
        }

        JPEGDecode(file, quantMatrix);
    }

    // =========================
    // DECODE
    // =========================
    private static void JPEGDecode(File file, int[][] quantMatrix) throws IOException {

        try (DataInputStream in = new DataInputStream(new FileInputStream(file))) {

            int rows = in.readInt();
            int cols = in.readInt();

            BitReader br = new BitReader(in);

            List<int[]> blocks = new ArrayList<>();

            while (true) {

                List<Integer> block = new ArrayList<>();

                try {
                    while (true) {

                        int run = br.readBits(8);
                        int val = (short) br.readBits(16); // signed

                        if (run == 0 && val == 0) break;

                        for (int i = 0; i < run; i++) {
                            block.add(0);
                        }

                        block.add(val);
                    }

                } catch (EOFException e) {
                    break;
                }

                while (block.size() < 64) block.add(0);

                blocks.add(block.stream().mapToInt(i -> i).toArray());
            }

            int[][] output = decodeBlocks(blocks, quantMatrix, rows, cols);

            saveBitmap(output, "output/decoded.bmp");
        }
    }

    // =========================
    // BLOCK DECODE
    // =========================
    private static int[][] decodeBlocks(
            List<int[]> blocks,
            int[][] quantMatrix,
            int height,
            int width
    ) {

        int[][] output = new int[height][width];

        int blocksY = height / 8;
        int blocksX = width / 8;

        int b = 0;

        for (int by = 0; by < blocksY; by++) {
            for (int bx = 0; bx < blocksX; bx++) {

                double[][] block = new double[8][8];

                unZigZag(block, blocks.get(b++));

                dequantizeDCT(quantMatrix, block);

                double[][] signal = IDCT2(new SimpleMatrix(block)).toArray2();

                shiftBlockBy255(output, signal, by, bx);
            }
        }

        return output;
    }

    // =========================
    // UTILS
    // =========================
    private static void unZigZag(double[][] block, int[] input){
        for(int y=0;y<8;y++)
            for(int x=0;x<8;x++)
                block[y][x] = input[zigzagMatrix[y][x]];
    }

    private static int[] zigzag(int[][] block){
        int[] r = new int[64];
        for(int y=0;y<8;y++)
            for(int x=0;x<8;x++)
                r[zigzagMatrix[y][x]] = block[y][x];
        return r;
    }

    private static void quantizeDCT(double[][] dct, int[][] qM){
        for (int y=0;y<8;y++)
            for (int x=0;x<8;x++)
                dct[y][x] = Math.round(dct[y][x] / qM[y][x]);
    }

    private static void dequantizeDCT(int[][] qM, double[][] block){
        for (int y=0;y<8;y++)
            for (int x=0;x<8;x++)
                block[y][x] *= qM[y][x];
    }

    private static int[][] computeQuantizationMatrix(int q){
        int[][] base = {
                {16,11,10,16,24,40,51,61},
                {12,12,14,19,26,58,60,55},
                {14,13,16,24,40,57,69,56},
                {14,17,22,29,51,87,80,62},
                {18,22,37,56,68,109,103,77},
                {24,35,55,64,81,104,113,92},
                {49,64,78,87,103,121,120,101},
                {72,92,95,98,112,100,103,99}
        };

        double scale = (q < 50) ? (50.0 / q) : ((100 - q) / 50.0);

        int[][] qM = new int[8][8];

        for (int i=0;i<8;i++)
            for (int j=0;j<8;j++)
                qM[i][j] = Math.max(1,
                        (int)Math.round(base[i][j]*scale));

        return qM;
    }
}