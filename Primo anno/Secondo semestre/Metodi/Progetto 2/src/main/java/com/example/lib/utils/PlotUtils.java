package com.example.lib.utils;

import org.knowm.xchart.*;
import org.knowm.xchart.BitmapEncoder.BitmapFormat;
import org.knowm.xchart.internal.chartpart.Chart;
import org.knowm.xchart.style.Styler;
import org.knowm.xchart.style.markers.SeriesMarkers;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class PlotUtils {

    public static void plotDCTBenchmark(double[] nValues,
                                        double[] myTimes,
                                        double[] libTimes,
                                        String title) {

        XYChart chart = new XYChartBuilder()
                .xAxisTitle("N (matrix size)")
                .yAxisTitle("Time (ns)")
                .build();

        // Scala semilogaritmica sull'asse Y
        chart.getStyler().setYAxisLogarithmic(true);

        chart.getStyler().setLegendPosition(Styler.LegendPosition.InsideNW);
        chart.getStyler().setMarkerSize(6);

        chart.addSeries("My DCT (O(N^3))", nValues, myTimes)
                .setMarker(SeriesMarkers.CIRCLE);

        chart.addSeries("Library DCT (FFT)", nValues, libTimes)
                .setMarker(SeriesMarkers.DIAMOND);

        try {
            saveChart(chart, title);
            new SwingWrapper<>(chart).displayChart();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static void saveChart(XYChart chart, String title) {
        try {
            String filename = title.replaceAll("\\s+", "_");
            new File("output").mkdirs();

            BitmapEncoder.saveBitmap(chart,
                    "output/" + filename,
                    BitmapFormat.PNG);

        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}