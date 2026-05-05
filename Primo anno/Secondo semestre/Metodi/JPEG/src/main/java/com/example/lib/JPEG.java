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
    public void compressWithJpeg(Pair<String, BufferedImage> imgPair) throws Exception {

        image = imgPair.getFirst();
        int origRows = imgPair.getSecond().getHeight();
        int origCols = imgPair.getSecond().getWidth();
        int[][] signal = convertImageToArray(imgPair.getSecond());

        int rows = signal.length;
        int cols = signal[0].length;

        int[][] quantMatrix = computeQuantizationMatrix(q);
        int[] qZigzag = matrixToZigzag(quantMatrix);

        HuffmanTable dcTable = HuffmanTable.dcLuma();
        HuffmanTable acTable = HuffmanTable.acLuma();

        ByteArrayOutputStream entropBuf = new ByteArrayOutputStream();
        BitWriter bw = new BitWriter(entropBuf);

        int prevDC = 0;

        for (int i = 0; i < rows; i += 8) {
            for (int j = 0; j < cols; j += 8) {
                int[] zig = computeBlockCoefficients(signal, i, j, quantMatrix);
                prevDC = encodeBlock(bw, zig, prevDC, dcTable, acTable);
            }
        }

        bw.flush();
        byte[] entropyData = entropBuf.toByteArray();

        writeJpegFile(origRows, origCols, quantMatrix, qZigzag, dcTable, acTable, entropyData);
    }

    // =========================
    // BLOCK PIPELINE
    // =========================

    /** Shift, DCT, quantize e zigzag di un blocco 8x8 → array di 64 coefficienti. */
    private static int[] computeBlockCoefficients(int[][] signal, int row, int col, int[][] quantMatrix) {
        double[][] block = new double[8][8];
        shiftBlockBy128(block, signal, row, col);

        double[][] dct = DCT2(new SimpleMatrix(block)).toArray2();
        quantizeDCT(dct, quantMatrix);

        return zigzag(toIntArray(new SimpleMatrix(dct)));
    }

    /** Codifica Huffman di un blocco (DC + AC) e restituisce il nuovo prevDC. */
    private static int encodeBlock(BitWriter bw, int[] zig, int prevDC,
                                   HuffmanTable dcTable, HuffmanTable acTable) throws IOException {
        prevDC = encodeDC(bw, zig[0], prevDC, dcTable);
        encodeAC(bw, zig, acTable);
        return prevDC;
    }

    // =========================
    // DC / AC ENCODE
    // =========================

    /** Codifica il coefficiente DC in modalità differenziale. Ritorna il DC corrente. */
    private static int encodeDC(BitWriter bw, int dc, int prevDC, HuffmanTable dcTable) throws IOException {
        int dcDiff = dc - prevDC;
        int dcCat  = HuffmanTable.category(dcDiff);

        long[] dcCode = dcTable.lookup(dcCat);
        bw.writeBits((int) dcCode[0], (int) dcCode[1]);

        if (dcCat > 0)
            bw.writeBits(HuffmanTable.amplitudeBits(dcDiff), dcCat);

        return dc;
    }

    /** Codifica i 63 coefficienti AC con RLE + Huffman (ZRL / EOB inclusi). */
    private static void encodeAC(BitWriter bw, int[] zig, HuffmanTable acTable) throws IOException {
        int run = 0;

        for (int k = 1; k < 64; k++) {
            int ac = zig[k];

            if (ac == 0) {
                if (k == 63) {
                    writeEOB(bw, acTable);
                    break;
                }
                run++;
                if (run == 16) {
                    writeZRL(bw, acTable);
                    run = 0;
                }
            } else {
                writeACSymbol(bw, ac, run, acTable);
                run = 0;
            }
        }
    }

    // =========================
    // HUFFMAN HELPERS
    // =========================

    private static void writeEOB(BitWriter bw, HuffmanTable acTable) throws IOException {
        long[] eob = acTable.lookup(0x00);
        bw.writeBits((int) eob[0], (int) eob[1]);
    }

    private static void writeZRL(BitWriter bw, HuffmanTable acTable) throws IOException {
        long[] zrl = acTable.lookup(0xF0);
        bw.writeBits((int) zrl[0], (int) zrl[1]);
    }

    private static void writeACSymbol(BitWriter bw, int ac, int run, HuffmanTable acTable) throws IOException {
        int acCat    = HuffmanTable.category(ac);
        int symbol   = (run << 4) | acCat;
        long[] acCode = acTable.lookup(symbol);

        bw.writeBits((int) acCode[0], (int) acCode[1]);
        bw.writeBits(HuffmanTable.amplitudeBits(ac), acCat);
    }

    // =========================
    // FILE WRITE
    // =========================

    private static void writeJpegFile(int origRows, int origCols,
                                      int[][] quantMatrix, int[] qZigzag,
                                      HuffmanTable dcTable, HuffmanTable acTable,
                                      byte[] entropyData) throws IOException {

        File outFile = new File("output/" + image + ".jpeg");
        try (FileOutputStream fos = new FileOutputStream(outFile)) {

            JpegWriter jw = new JpegWriter(fos);

            jw.writeSOI();
            jw.writeAPP0();
            jw.writeDQT(qZigzag, 0);
            jw.writeSOF0(origCols, origRows);
            jw.writeDHT(HuffmanTable.DC_LUMA_LENGTHS, HuffmanTable.DC_LUMA_VALUES, 0, 0);
            jw.writeDHT(HuffmanTable.AC_LUMA_LENGTHS, HuffmanTable.AC_LUMA_VALUES, 1, 0);
            jw.writeSOS();
            jw.writeRaw(entropyData);
            jw.writeEOI();
            jw.flush();
        }
    }

    // =========================
    // UTILS
    // =========================
    private static int[] matrixToZigzag(int[][] m) {
        int[] out = new int[64];
        for (int y = 0; y < 8; y++)
            for (int x = 0; x < 8; x++)
                out[zigzagMatrix[y][x]] = m[y][x];
        return out;
    }

    private static void unZigZag(double[][] block, int[] input) {
        for (int y = 0; y < 8; y++)
            for (int x = 0; x < 8; x++)
                block[y][x] = input[zigzagMatrix[y][x]];
    }

    private static int[] zigzag(int[][] block) {
        int[] r = new int[64];
        for (int y = 0; y < 8; y++)
            for (int x = 0; x < 8; x++)
                r[zigzagMatrix[y][x]] = block[y][x];
        return r;
    }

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
        for (int i = 0; i < 8; i++)
            for (int j = 0; j < 8; j++)
                qM[i][j] = Math.max(1, (int) Math.round(base[i][j] * scale));

        return qM;
    }
}