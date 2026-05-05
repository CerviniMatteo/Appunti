package com.example.lib.utils;

import java.io.*;

public class JpegWriter {

    // ── Marker ──────────────────────────────────────────────
    private static final int SOI  = 0xFFD8;
    private static final int APP0 = 0xFFE0;
    private static final int DQT  = 0xFFDB;
    private static final int SOF0 = 0xFFC0;
    private static final int DHT  = 0xFFC4;
    private static final int SOS  = 0xFFDA;
    private static final int EOI  = 0xFFD9;

    private final DataOutputStream out;

    public JpegWriter(OutputStream os) {
        this.out = new DataOutputStream(os);
    }

    // ── SOI ─────────────────────────────────────────────────
    public void writeSOI() throws IOException {
        out.writeShort(SOI);
    }

    // ── APP0 / JFIF ─────────────────────────────────────────
    public void writeAPP0() throws IOException {
        out.writeShort(APP0);
        out.writeShort(16);                  // length (include se stessa)
        out.write(new byte[]{'J','F','I','F',0}); // identifier
        out.write(0x01); out.write(0x01);    // version 1.1
        out.write(0x00);                     // no units
        out.writeShort(1); out.writeShort(1); // density 1x1
        out.write(0x00); out.write(0x00);    // no thumbnail
    }

    // ── DQT ─────────────────────────────────────────────────
    // qMatrix deve essere già in zigzag order
    public void writeDQT(int[] qMatrixZigzag, int tableId) throws IOException {
        out.writeShort(DQT);
        out.writeShort(2 + 1 + 64);         // length
        out.write((0 << 4) | tableId);       // precision=0 (8bit), ID
        for (int v : qMatrixZigzag) out.write(v);
    }

    // ── SOF0 ────────────────────────────────────────────────
    public void writeSOF0(int width, int height) throws IOException {
        out.writeShort(SOF0);
        out.writeShort(8 + 3 * 1);          // length: grayscale = 1 componente
        out.write(8);                        // precision 8 bit
        out.writeShort(height);
        out.writeShort(width);
        out.write(1);                        // 1 componente (grayscale)
        // componente Y
        out.write(1);                        // ID=1
        out.write(0x11);                     // sampling 1x1
        out.write(0);                        // quant table ID 0
    }

    // ── DHT ─────────────────────────────────────────────────
    public void writeDHT(int[] lengths, int[] values, int tableClass, int tableId)
            throws IOException {
        int len = 2 + 1 + 16 + values.length;
        out.writeShort(DHT);
        out.writeShort(len);
        out.write((tableClass << 4) | tableId); // 0=DC, 1=AC
        for (int l : lengths) out.write(l);
        for (int v : values)  out.write(v);
    }

    // ── SOS header ──────────────────────────────────────────
    public void writeSOS() throws IOException {
        out.writeShort(SOS);
        out.writeShort(8);                   // length: 6 + 2*Ns (Ns=1)
        out.write(1);                        // Ns=1 componente
        out.write(1);                        // component ID=1 (Y)
        out.write(0x00);                     // DC table 0, AC table 0
        out.write(0);                        // Ss=0
        out.write(63);                       // Se=63
        out.write(0);                        // Ah=0, Al=0
    }

    // ── EOI ─────────────────────────────────────────────────
    public void writeEOI() throws IOException {
        out.writeShort(EOI);
    }

    // ── Raw bytes (per i dati entropy-coded dal BitWriter) ──
    public void writeRaw(byte[] data) throws IOException {
        out.write(data);
    }

    public void flush() throws IOException {
        out.flush();
    }
}