package com.example.lib;

import com.example.UI.IntegersPicker;
import com.example.lib.utils.ArrayUtils;
import org.apache.commons.math3.util.Pair;
import org.jtransforms.dct.DoubleDCT_2D;

import java.awt.*;
import java.awt.image.BufferedImage;

import static com.example.lib.constants.ProjectHelperConstants.*;
import static com.example.lib.utils.ArrayUtils.toDoubleArray;
import static com.example.lib.utils.ImageUtils.*;

public class ProjectHelper {

    static String image;
    // =========================
    // ENCODE
    // =========================
    public void compress(Pair<String, BufferedImage> imgPair) {

        System.out.println(COMPRESSING + imgPair.getFirst());

        IntegersPicker integersPicker = new IntegersPicker();

        integersPicker.subscribe(integerIntegerPair -> {
            System.out.println(WORKING_WITH + integerIntegerPair.getFirst() + COMPRESSION_FACTOR + integerIntegerPair.getSecond());
            int[][] signal = convertImageToArray(imgPair.getSecond());

            int F = integerIntegerPair.getFirst();
            int d = integerIntegerPair.getSecond();

            int rows = signal.length - signal.length % F;
            int cols = signal[0].length - signal[0].length % F;


            for (int i = 0; i < rows; i += F) {
                for (int j = 0; j < cols; j += F) {
                    compressBlock(signal, i, j, F, d);
                }
            }

            BufferedImage img = convertArrayToImage(signal);
            saveAsBMP(img, OUTPUT_PATH + imgPair.getFirst());
            Dimension screenSize = Toolkit.getDefaultToolkit().getScreenSize();

            showImage(img,COMPRESSED_IMAGE , 0, 0);

            showImage(imgPair.getSecond(),
                    ORIGINAL_IMAGE,
                    screenSize.width - imgPair.getSecond().getWidth(),
                    0);
        });

        integersPicker.showUI();
    }

    // =========================
    // BLOCK PIPELINE
    // =========================

    private static void compressBlock(int[][] signal, int i, int j, int F, int d) {
        double[][] block = new double[F][F];
        int[][] integerBlock = new int[F][F];

        DoubleDCT_2D dct = new DoubleDCT_2D(F, F);

        for (int k = 0; k < F; k++) {
            System.arraycopy(signal[i + k], j, integerBlock[k], 0, F);
        }
        block = toDoubleArray(integerBlock);
        dct.forward(block, true);

        for (int k = 0; k < F; k++) {
            for (int l = 0; l < F; l++) {
                if (k + l >= d) {
                    block[k][l] = 0;
                }
            }
        }

        dct.inverse(block, true);

        int[][] roundedArray = ArrayUtils.toIntArray(block);

        ArrayUtils.shiftBlockBy255(roundedArray);

        for (int k = 0; k < F; k++) {
            System.arraycopy(roundedArray[k], 0, signal[i + k], j, F);};
    }
}