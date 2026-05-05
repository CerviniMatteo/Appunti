package com.example.lib.utils;

import java.io.IOException;
import java.io.OutputStream;

public class BitWriter {
    private final OutputStream out;
    private int buffer = 0;
    private int bitCount = 0;

    public BitWriter(OutputStream out) {
        this.out = out;
    }

    public void writeBit(int bit) throws IOException {
        buffer = (buffer << 1) | (bit & 1);
        bitCount++;

        if (bitCount == 8) {
            flushByte();
        }
    }

    public void writeBits(int value, int numBits) throws IOException {
        for (int i = numBits - 1; i >= 0; i--) {
            int bit = (value >> i) & 1;
            writeBit(bit);
        }
    }

    public void writeBits(String bits) throws IOException {
        for (char c : bits.toCharArray()) {
            writeBit(c == '1' ? 1 : 0);
        }
    }

    private void flushByte() throws IOException {
        out.write(buffer);
        bitCount = 0;
        buffer = 0;
    }

    public void flush() throws IOException {
        if (bitCount > 0) {
            buffer <<= (8 - bitCount);
            out.write(buffer);
        }
        out.flush();
    }
}