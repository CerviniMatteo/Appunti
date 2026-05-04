package com.example;

import org.apache.commons.math3.analysis.UnivariateFunction;
import org.apache.commons.math3.analysis.integration.SimpsonIntegrator;
import org.apache.commons.math3.analysis.integration.TrapezoidIntegrator;
import org.apache.commons.math3.analysis.integration.MidPointIntegrator;
import org.apache.commons.math3.analysis.integration.RombergIntegrator;
import org.apache.commons.math3.analysis.integration.gauss.GaussIntegrator;
import org.apache.commons.math3.analysis.integration.gauss.GaussIntegratorFactory;

public class FourierTransform {

    // =========================
    // EXACT INTEGRAL (analytical closed form)
    //
    // f(x) = e^(-0.01x)*cos(0.2x)  +  0.5*sin(0.1x)
    //
    // Part 1: integral of e^(ax)*cos(bx) dx = e^(ax)*(a*cos(bx)+b*sin(bx))/(a^2+b^2)
    //         with a=-0.01, b=0.2
    //
    // Part 2: integral of 0.5*sin(0.1x) dx = -5*cos(0.1x)
    // =========================
    static double exactAntiderivative(double x) {
        double a = -0.01, b = 0.2;
        double denom = a * a + b * b;
        double part1 = Math.exp(a * x) * (a * Math.cos(b * x) + b * Math.sin(b * x)) / denom;
        double part2 = -5.0 * Math.cos(0.1 * x);
        return part1 + part2;
    }

    static double exactIntegral(double lo, double hi) {
        return exactAntiderivative(hi) - exactAntiderivative(lo);
    }

    // =========================
    // MANUAL QUADRATURE RULES
    // =========================
    static double midpoint(UnivariateFunction f, double a, double b, int n) {
        double h = (b - a) / n, sum = 0;
        for (int i = 0; i < n; i++) sum += f.value(a + (i + 0.5) * h);
        return h * sum;
    }

    static double trapezoid(UnivariateFunction f, double a, double b, int n) {
        double h = (b - a) / n;
        double sum = 0.5 * (f.value(a) + f.value(b));
        for (int i = 1; i < n; i++) sum += f.value(a + i * h);
        return h * sum;
    }

    static double simpson(UnivariateFunction f, double a, double b, int n) {
        if (n % 2 != 0) n++;
        double h = (b - a) / n;
        double sum = f.value(a) + f.value(b);
        for (int i = 1; i < n; i++) sum += f.value(a + i * h) * (i % 2 == 0 ? 2 : 4);
        return h * sum / 3.0;
    }

    static double simpson38(UnivariateFunction f, double a, double b, int n) {
        while (n % 3 != 0) n++;
        double h = (b - a) / n;
        double sum = f.value(a) + f.value(b);
        for (int i = 1; i < n; i++) sum += (i % 3 == 0 ? 2 : 3) * f.value(a + i * h);
        return 3.0 * h * sum / 8.0;
    }

    static double boole(UnivariateFunction f, double a, double b, int n) {
        while (n % 4 != 0) n++;
        double h = (b - a) / n, sum = 0;
        for (int i = 0; i <= n; i += 4) {
            double x0 = a + i * h;
            sum += 7  * f.value(x0)
                    + 32 * f.value(x0 + h)
                    + 12 * f.value(x0 + 2 * h)
                    + 32 * f.value(x0 + 3 * h)
                    + 7  * f.value(x0 + 4 * h);
        }
        return 2.0 * h * sum / 45.0;
    }

    // =========================
    // PERCENT ERROR
    // =========================
    static double pctError(double approx, double exact) {
        return Math.abs((approx - exact) / exact) * 100.0;
    }

    public static void main(String[] args) {

        // =========================
        // FUNCTION
        // =========================
        UnivariateFunction f =
                x -> Math.exp(-0.01 * x) * Math.cos(0.2 * x) + 0.5 * Math.sin(0.1 * x);

        // =========================
        // DOMAIN & SETTINGS
        // =========================
        double a = 0, b = 100;
        int n = 100;
        int maxEval = 20000;

        // =========================
        // EXACT
        // =========================
        double exact = exactIntegral(a, b);
        System.out.printf("%-32s = %.10f%n", "EXACT (analytical)", exact);
        System.out.println("=".repeat(72));

        // =========================
        // MANUAL METHODS
        // =========================
        double resMid    = midpoint (f, a, b, n);
        double resTrap   = trapezoid(f, a, b, n);
        double resSimpM  = simpson  (f, a, b, n);
        double resSimp38 = simpson38(f, a, b, n);
        double resBoole  = boole    (f, a, b, n);

        System.out.println("MANUAL QUADRATURE  (n = " + n + " panels)");
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "Midpoint rule",    resMid,    pctError(resMid,    exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "Trapezoid rule",   resTrap,   pctError(resTrap,   exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "Simpson 1/3",      resSimpM,  pctError(resSimpM,  exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "Simpson 3/8",      resSimp38, pctError(resSimp38, exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "Boole's rule",     resBoole,  pctError(resBoole,  exact));
        System.out.println("=".repeat(72));

        // =========================
        // COMMONS-MATH INTEGRATORS
        // =========================
        SimpsonIntegrator   cmSimpson = new SimpsonIntegrator(3, 64);
        TrapezoidIntegrator cmTrap    = new TrapezoidIntegrator(3, 64);
        MidPointIntegrator  cmMid     = new MidPointIntegrator(3, 64);
        RombergIntegrator   cmRomberg = new RombergIntegrator(3, 32);

        GaussIntegratorFactory factory = new GaussIntegratorFactory();
        GaussIntegrator cmGauss = factory.legendre(32, a, b);

        double cmSimpsonVal = cmSimpson.integrate(maxEval, f, a, b);
        double cmTrapVal    = cmTrap   .integrate(maxEval, f, a, b);
        double cmMidVal     = cmMid    .integrate(maxEval, f, a, b);
        double cmRombergVal = cmRomberg.integrate(maxEval, f, a, b);
        double cmGaussVal   = cmGauss  .integrate(f);

        System.out.println("COMMONS-MATH INTEGRATORS");
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "SimpsonIntegrator",   cmSimpsonVal,  pctError(cmSimpsonVal,  exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "TrapezoidIntegrator", cmTrapVal,     pctError(cmTrapVal,     exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "MidPointIntegrator",  cmMidVal,      pctError(cmMidVal,      exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "RombergIntegrator",   cmRombergVal,  pctError(cmRombergVal,  exact));
        System.out.printf("  %-30s = %14.10f   error = %.8f%%%n", "Gauss-Legendre 32pt", cmGaussVal,    pctError(cmGaussVal,    exact));
        System.out.println("=".repeat(72));

        // =========================
        // COLLECT FOR PLOT
        // =========================
        String[] labels = {
                "Midpoint\n(manual)",  "Trapezoid\n(manual)",
                "Simpson1/3\n(manual)","Simpson3/8\n(manual)",
                "Boole\n(manual)",
                "Simpson\n(CM)",       "Trapezoid\n(CM)",
                "Midpoint\n(CM)",      "Romberg\n(CM)",
                "Gauss-Leg\n(CM)"
        };
        double[] errors = {
                pctError(resMid,    exact), pctError(resTrap,   exact),
                pctError(resSimpM,  exact), pctError(resSimp38, exact),
                pctError(resBoole,  exact),
                pctError(cmSimpsonVal, exact), pctError(cmTrapVal,    exact),
                pctError(cmMidVal,    exact),  pctError(cmRombergVal, exact),
                pctError(cmGaussVal,  exact)
        };

        PlotUtils.plotBarChart(labels, errors, "% Error vs exact integral — all quadrature methods");
    }
}