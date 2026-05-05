package com.example.lib;

import java.io.DataInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class RLEE {
    public static List<Integer> RLEEncode(int[] input) {
        List<Integer> out = new ArrayList<>();

        int zeroCount = 0;

        for (int v : input) {
            if (v == 0) {
                zeroCount++;
            } else {
                out.add(zeroCount);
                out.add(v);
                zeroCount = 0;
            }
        }

        // end marker
        out.add(0);
        out.add(0);

        return out;
    }

    public static int[] RLEDecode(List<Integer> rle) {
        List<Integer> expanded = new ArrayList<>();

        for (int i = 0; i < rle.size() - 1; i += 2) {

            int zeros = rle.get(i);
            int value = rle.get(i + 1);

            // end marker
            if (zeros == 0 && value == 0) {
                break;
            }

            for (int z = 0; z < zeros; z++) {
                expanded.add(0);
            }

            expanded.add(value);
        }

        return expanded.stream().mapToInt(i -> i).toArray();
    }

    public static int[] RLEDecompression(File file) throws IOException {

        DataInputStream in = new DataInputStream(new FileInputStream(file));

        int len = in.readInt();

        if (len < 0 || len > 10_000_000) {
            throw new IllegalStateException("Corrupted stream length: " + len);
        }

        int[] rle = new int[len];

        for (int i = 0; i < len; i++) {
            rle[i] = in.readInt();
        }

        in.close();
        return rle;
    }
}
