package com.example.lib.utils;

import java.awt.image.BufferedImage;
import java.io.DataOutputStream;
import java.io.FileOutputStream;
import java.io.IOException;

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

    public static void saveBitmap(int[][] image, String path) {
        try (FileOutputStream fos = new FileOutputStream(path + ".bmp");
             DataOutputStream out = new DataOutputStream(fos)) {

            int height = image.length;
            int width = image[0].length;

            int rowSize = (width + 3) / 4 * 4; // padding BMP
            int imageSize = rowSize * height;
            int fileSize = 54 + 256 * 4 + imageSize;

            // =====================
            // BMP HEADER (14 bytes)
            // =====================
            out.writeByte('B');
            out.writeByte('M');
            out.writeInt(Integer.reverseBytes(fileSize));
            out.writeInt(0);
            out.writeInt(Integer.reverseBytes(54 + 256 * 4));

            // =====================
            // DIB HEADER (40 bytes)
            // =====================
            out.writeInt(Integer.reverseBytes(40));
            out.writeInt(Integer.reverseBytes(width));
            out.writeInt(Integer.reverseBytes(height));
            out.writeShort(Short.reverseBytes((short) 1));
            out.writeShort(Short.reverseBytes((short) 8)); // grayscale 8-bit
            out.writeInt(0);
            out.writeInt(Integer.reverseBytes(imageSize));
            out.writeInt(0);
            out.writeInt(0);
            out.writeInt(256);
            out.writeInt(0);

            // =====================
            // PALETTE (grayscale)
            // =====================
            for (int i = 0; i < 256; i++) {
                out.writeByte(i);
                out.writeByte(i);
                out.writeByte(i);
                out.writeByte(0);
            }

            // =====================
            // PIXEL DATA (bottom-up BMP)
            // =====================
            for (int y = height - 1; y >= 0; y--) {
                for (int x = 0; x < width; x++) {
                    int v = image[y][x];
                    if (v < 0) v = 0;
                    if (v > 255) v = 255;
                    out.writeByte(v);
                }

                // padding
                for (int p = width; p < rowSize; p++) {
                    out.writeByte(0);
                }
            }

            System.out.println("Saved BMP: " + path + ".bmp");

        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
