package com.example.lib.utils;

import java.io.DataOutputStream;
import java.io.FileOutputStream;
import java.util.List;
import java.util.zip.DeflaterOutputStream;

public class FileUtils {
    public static void saveStreamToFile(List<Integer> stream, String path) throws Exception {

        try (DataOutputStream out =
                     new DataOutputStream(new FileOutputStream(path))) {

            out.writeInt(stream.size());

            for (int v : stream) {
                out.writeInt(v);
            }
        }
    }
}
