package com.example.lib.utils;

import java.io.DataInputStream;
import java.io.IOException;

public class BitReader {

    private DataInputStream in;
    private int currentByte;
    private int bitsLeft = 0;

    public BitReader(DataInputStream in) {
        this.in = in;
    }

    public int readBits(int n) throws IOException {

        int result = 0;

        for (int i = 0; i < n; i++) {

            if (bitsLeft == 0) {
                currentByte = in.read();
                if (currentByte == -1) throw new IOException("EOF");
                bitsLeft = 8;
            }

            result <<= 1;
            result |= (currentByte >> (bitsLeft - 1)) & 1;
            bitsLeft--;
        }

        return result;
    }
}