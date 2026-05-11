package com.example;

import com.example.UI.ImagePicker;
import com.example.lib.ProjectHelper;

public class Application {

    public static void main(String[] args) {

        ImagePicker picker = new ImagePicker();

        picker.subscribe(imageInfo -> {

            System.out.println("Image arrived!");

            ProjectHelper projectHelper = new ProjectHelper();

            projectHelper.compress(imageInfo);
        });

        picker.showUI();

    }
}