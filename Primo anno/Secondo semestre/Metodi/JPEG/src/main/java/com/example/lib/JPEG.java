package com.example.lib;

import com.example.lib.utils.BitWriter;
import com.example.lib.utils.HuffmanTable;
import com.example.lib.utils.JpegWriter;
import org.apache.commons.math3.util.Pair;
import org.ejml.simple.SimpleMatrix;
import java.awt.image.BufferedImage;
import java.io.*;
import static com.example.lib.DCT.DCT2;
import static com.example.lib.utils.ArrayUtils.*;
import static com.example.lib.utils.ImageUtils.*;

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
        int origRows = imgPair.getSecond().getHeight();
        int origCols = imgPair.getSecond().getWidth();
        int[][] signal = convertImageToArray(imgPair.getSecond());

        int rows = signal.length;
        int cols = signal[0].length;

        int[][] quantMatrix = computeQuantizationMatrix(q);

        // Converti quantMatrix in zigzag (per DQT)
        int[] qZigzag = matrixToZigzag(quantMatrix);

        HuffmanTable dcTable = HuffmanTable.dcLuma();
        HuffmanTable acTable = HuffmanTable.acLuma();

        // ── 1. Scrivi i dati entropy-coded in un buffer ──────────
        ByteArrayOutputStream entropBuf = new ByteArrayOutputStream();
        BitWriter bw = new BitWriter(entropBuf);

        int prevDC = 0;

        for (int i = 0; i < rows; i += 8) {
            for (int j = 0; j < cols; j += 8) {

                double[][] block = new double[8][8];
                shiftBlockBy128(block, signal, i, j);

                double[][] dct = DCT2(new SimpleMatrix(block)).toArray2();
                quantizeDCT(dct, quantMatrix);

                int[] zig = zigzag(toIntArray(new SimpleMatrix(dct)));

                // ── DC (differenziale) ──────────────────────────
                int dc = zig[0];
                int dcDiff = dc - prevDC;
                prevDC = dc;

                int dcCat = HuffmanTable.category(dcDiff);
                long[] dcCode = dcTable.lookup(dcCat);

                bw.writeBits((int) dcCode[0], (int) dcCode[1]); // codice Huffman
                if (dcCat > 0)
                    bw.writeBits(HuffmanTable.amplitudeBits(dcDiff), dcCat); // ampiezza

                // ── AC ──────────────────────────────────────────
                int run = 0;
                for (int k = 1; k < 64; k++) {
                    int ac = zig[k];

                    if (ac == 0) {
                        if (k == 63) {
                            // EOB
                            long[] eob = acTable.lookup(0x00);
                            bw.writeBits((int) eob[0], (int) eob[1]);
                            break;
                        }
                        run++;
                        if (run == 16) {
                            // ZRL (16 zeri)
                            long[] zrl = acTable.lookup(0xF0);
                            bw.writeBits((int) zrl[0], (int) zrl[1]);
                            run = 0;
                        }
                    } else {
                        int acCat = HuffmanTable.category(ac);
                        int symbol = (run << 4) | acCat; // (run, cat)
                        long[] acCode = acTable.lookup(symbol);

                        bw.writeBits((int) acCode[0], (int) acCode[1]);
                        bw.writeBits(HuffmanTable.amplitudeBits(ac), acCat);

                        run = 0;
                    }
                }
            }
        }

        bw.flush();
        byte[] entropyData = entropBuf.toByteArray();

        File outFile = new File("output/" + image + ".jpeg");
        try (FileOutputStream fos = new FileOutputStream(outFile)) {

            JpegWriter jw = new JpegWriter(fos);

            jw.writeSOI();
            jw.writeAPP0();
            jw.writeDQT(qZigzag, 0);
            jw.writeSOF0(origCols, origRows);

            // DC Luma
            jw.writeDHT(HuffmanTable.DC_LUMA_LENGTHS,
                    HuffmanTable.DC_LUMA_VALUES, 0, 0);
            // AC Luma
            jw.writeDHT(HuffmanTable.AC_LUMA_LENGTHS,
                    HuffmanTable.AC_LUMA_VALUES, 1, 0);

            jw.writeSOS();
            jw.writeRaw(entropyData); // già byte-stuffed dal BitWriter
            jw.writeEOI();
            jw.flush();
        }
    }
    private static int[] matrixToZigzag(int[][] m) {
        int[] out = new int[64];
        for (int y = 0; y < 8; y++)
            for (int x = 0; x < 8; x++)
                out[zigzagMatrix[y][x]] = m[y][x];
        return out;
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