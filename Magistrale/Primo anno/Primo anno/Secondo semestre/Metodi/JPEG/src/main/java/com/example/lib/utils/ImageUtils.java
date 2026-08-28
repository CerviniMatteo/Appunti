package com.example.lib.utils;

import java.awt.image.BufferedImage;

public class ImageUtils {
    public static int[][] convertImageToArray(BufferedImage img){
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
        return signal;
    }
}
