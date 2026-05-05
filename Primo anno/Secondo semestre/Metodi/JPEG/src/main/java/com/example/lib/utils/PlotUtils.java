package com.example.lib.utils;

import org.knowm.xchart.*;
import org.knowm.xchart.internal.chartpart.Chart;
import org.knowm.xchart.style.Styler;
import org.knowm.xchart.style.markers.SeriesMarkers;
import org.knowm.xchart.BitmapEncoder;
import org.knowm.xchart.BitmapEncoder.BitmapFormat;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class PlotUtils {

    private static void saveChart(Chart<?, ?> chart, String title) {
        try {
            String filename = title.replaceAll("\\s+", "_");
            new File("output/" + filename).mkdirs();
            BitmapEncoder.saveBitmap(chart, "output/" + filename, BitmapFormat.PNG);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public static void plot(double[] y, String title) {
        double[] x = new double[y.length];
        for (int i = 0; i < y.length; i++) {
            x[i] = i;
        }

        plot(x, y, title, "Index", "Value");
    }

    public static void plot(double[] x, double[] y,
                            String title,
                            String xLabel,
                            String yLabel) {

        XYChart chart = new XYChartBuilder()
                .width(1920)
                .height(1080)
                .title(title)
                .xAxisTitle(xLabel)
                .yAxisTitle(yLabel)
                .build();

        chart.addSeries("data", x, y)
                .setMarker(SeriesMarkers.NONE);

        saveChart(chart, title);
        new SwingWrapper<>(chart).displayChart();
    }

    public static void plotMultiple(double[] x,
                                    double[][] ys,
                                    String[] labels,
                                    String title) {

        XYChart chart = new XYChartBuilder()
                .width(1920)
                .height(1080)
                .title(title)
                .xAxisTitle("X")
                .yAxisTitle("Y")
                .build();

        for (int i = 0; i < ys.length; i++) {
            chart.addSeries(labels[i], x, ys[i])
                    .setMarker(SeriesMarkers.NONE);
        }

        saveChart(chart, title);
        new SwingWrapper<>(chart).displayChart();
    }

    public static void plotHistogram(double[] values, String title) {

        int bins = 50;

        double min = Arrays.stream(values).min().orElse(0);
        double max = Arrays.stream(values).max().orElse(0);

        double binWidth = (max - min) / bins;
        int[] counts = new int[bins];

        for (double v : values) {
            int bin = (int) ((v - min) / binWidth);
            if (bin >= bins) bin = bins - 1;
            if (bin < 0) bin = 0;
            counts[bin]++;
        }

        List<String> x = new ArrayList<>();
        List<Integer> y = new ArrayList<>();

        for (int i = 0; i < bins; i++) {
            double binStart = min + i * binWidth;
            x.add(String.format("%.2f", binStart));
            y.add(counts[i]);
        }

        CategoryChart chart = new CategoryChartBuilder()
                .width(1920)
                .height(1080)
                .title(title)
                .xAxisTitle("Value bins")
                .yAxisTitle("Frequency")
                .build();

        chart.getStyler().setLegendVisible(false);
        chart.addSeries("histogram", x, y);

        saveChart(chart, title);
        new SwingWrapper<>(chart).displayChart();
    }

    public static void plotSignal(double[] values, String title) {

        List<Integer> x = new ArrayList<>();
        List<Double> y = new ArrayList<>();

        for (int i = 0; i < values.length; i++) {
            x.add(i);
            y.add(values[i]);
        }

        CategoryChart chart = new CategoryChartBuilder()
                .width(1280 )
                .height(720)
                .title(title)
                .xAxisTitle("Index")
                .yAxisTitle("Value")
                .build();

        chart.getStyler().setLegendVisible(false);
        chart.addSeries("signal", x, y);

        saveChart(chart, title);
        new SwingWrapper<>(chart).displayChart();
    }

    public static void comparePlots(double[][] ys, String[] labels, String title) {

        if (ys == null || ys.length == 0) {
            throw new IllegalArgumentException("No data to plot");
        }

        int n = ys[0].length;

        double[] x = new double[n];
        for (int i = 0; i < n; i++) {
            x[i] = i;
        }

        XYChart chart = new XYChartBuilder()
                .width(1920)
                .height(1080)
                .title(title)
                .xAxisTitle("Index")
                .yAxisTitle("Value")
                .build();

        chart.getStyler().setLegendPosition(Styler.LegendPosition.InsideNE);
        chart.getStyler().setMarkerSize(6);

        for (int i = 0; i < ys.length; i++) {

            if (ys[i].length != n) {
                throw new IllegalArgumentException("All series must have same length");
            }

            chart.addSeries(labels[i], x, ys[i])
                    .setMarker(SeriesMarkers.NONE);
        }

        saveChart(chart, title);
        new SwingWrapper<>(chart).displayChart();
    }

    public static void plotBarChart(String[] labels, double[] values, String title) {
        List<String> xData = new ArrayList<>(List.of(labels));
        List<Double> yData = new ArrayList<>();
        for (double v : values) yData.add(v);

        CategoryChart chart = new CategoryChartBuilder()
                .width(1920)
                .height(1080)
                .title(title)
                .xAxisTitle("Method")
                .yAxisTitle("% Error")
                .build();

        chart.getStyler().setLegendVisible(false);
        chart.getStyler().setXAxisLabelRotation(30);
        chart.getStyler().setYAxisLogarithmic(true);

        chart.addSeries("error", xData, yData);

        saveChart(chart, title);
        new SwingWrapper<>(chart).displayChart();
    }

    public static void plotError(double[] errors) {
        plot(errors, "Convergence Error");
    }
}