package com.example.lib.utils;

import javax.imageio.ImageIO;
import javax.swing.*;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

import static com.example.lib.constants.UtilsConstants.*;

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

    public static BufferedImage convertArrayToImage(int[][] signal) {

        int height = signal.length;
        int width = signal[0].length;

        BufferedImage img = new BufferedImage(width, height, BufferedImage.TYPE_BYTE_GRAY);

        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {
                img.getRaster().setSample(x, y, 0, signal[y][x]);
            }
        }

        return img;
    }

    public static void saveAsBMP(BufferedImage img, String path) {
        try {
            File output = new File(path);

            ImageIO.write(img, BMP, output);

            System.out.println(SAVE_IMAGE_TO + output.getAbsolutePath());

        } catch (IOException e) {
            throw new RuntimeException(SAVING_ERROR, e);
        }
    }

    public static void showImage(BufferedImage img, String title, int x, int y) {
        JFrame frame = new JFrame();
        frame.setTitle(title);
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        ImageIcon icon = new ImageIcon(img);
        JLabel label = new JLabel(icon);

        frame.add(label);
        frame.pack();

        frame.setLocation(x, y);
        frame.setVisible(true);
    }
}
