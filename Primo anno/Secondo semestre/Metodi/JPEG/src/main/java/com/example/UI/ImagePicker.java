package com.example.UI;

import org.apache.commons.math3.util.Pair;
import javax.imageio.ImageIO;
import javax.swing.*;
import javax.swing.filechooser.FileNameExtensionFilter;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

public class ImagePicker {
    public static Pair<String, BufferedImage> show(){
        String downloadsPath = System.getProperty("user.home") + File.separator + "Downloads";
        int returnVal = -1;
        File file = null;
        BufferedImage img = null;
        while(img == null){
            JFileChooser fc = null;
            while (returnVal != JFileChooser.APPROVE_OPTION) {
                fc = new JFileChooser(downloadsPath);
                fc.setFileFilter(new FileNameExtensionFilter("Image files", "jpg", "jpeg", "bmp"));

                returnVal = fc.showOpenDialog(null);

                if (returnVal != JFileChooser.APPROVE_OPTION) {
                    JOptionPane.showMessageDialog(null, "No file selected!", "Warning", JOptionPane.WARNING_MESSAGE);
                }
            }

            assert fc != null;
            file = fc.getSelectedFile();

            try {
                img = ImageIO.read(file);

                if (img == null) {
                    JOptionPane.showMessageDialog(null, "Invalid image file!", "Warning", JOptionPane.WARNING_MESSAGE);
                }

            } catch (IOException e) {
                JOptionPane.showMessageDialog(null, "Error reading file!", "Error", JOptionPane.ERROR_MESSAGE);
                e.printStackTrace();
            }
        }

        System.out.println("Image size: " + file.length() + " bytes");
        return new Pair<>(file.getName().substring(0, file.getName().lastIndexOf(".")), img);

    }
}
