package com.example;

import com.example.assignment.Part1;

public class Application {

    public static void main(String[] args) {

        Part1 part1 = new Part1();

        int[] sizes = {8, 16, 32, 64, 128, 256, 512, 1048};
        part1.benchmark(sizes);

       /*ImagePicker picker = new ImagePicker();

        picker.subscribe(imageInfo -> {

            System.out.println("Image arrived!");

            Part2 part2 = new Part2();

            part2.compress(imageInfo);
        });

        picker.showUI();*/
    }
}