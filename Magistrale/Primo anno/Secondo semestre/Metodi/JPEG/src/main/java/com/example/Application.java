package com.example;

import com.example.UI.ImagePicker;
import com.example.lib.JPEG;
public class Application {
    public static void main(String[] args) throws Exception {
        JPEG jpeg = new JPEG();
        jpeg.compressWithJpeg(ImagePicker.show());
    }
}
