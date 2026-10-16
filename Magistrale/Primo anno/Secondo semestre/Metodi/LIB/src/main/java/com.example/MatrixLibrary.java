 package com.example;

import org.ejml.simple.SimpleEVD;
import org.ejml.simple.SimpleMatrix;

import java.util.Random;

public class MatrixLibrary {

    public static void main(String[] args) {

        int n = 1000;
        Random rand = new Random();

        // =========================
        // Creazione matrice simmetrica, definita positiva e diagonalmente dominante
        // =========================
        SimpleMatrix A = new SimpleMatrix(n, n);
        SimpleMatrix b = new SimpleMatrix(n, 1);

        for (int i = 0; i < n; i++) {
            b.set(i, 0, rand.nextDouble());

            for (int j = i; j < n; j++) {
                double value = rand.nextDouble();
                A.set(i, j, value);
                A.set(j, i, value);
            }
        }

        for (int i = 0; i < n; i++) {
            double sum = 0;
            for (int j = 0; j < n; j++) {
                if (i != j) {
                    sum += Math.abs(A.get(i, j));
                }
            }
            A.set(i, i, sum + rand.nextDouble() * 5 + 1);
        }

        System.out.println("Matrix A created.\n");

        // =========================
        // Direct solve
        // =========================
        SimpleMatrix[] xDirect = new SimpleMatrix[1];
        Timer.measure("Direct solve", () -> {
            xDirect[0] = directSolve(A, b);
            return xDirect[0];
        });

        System.out.println("Direct solution:");
        printMatrix(xDirect[0]);

        // =========================
        // =========================
        // LU decomposition
        // =========================
        SimpleMatrix[] lu = new SimpleMatrix[2];

        Timer.measure("LU decomposition", () -> {
            SimpleMatrix[] result = luDecomposition(A);
            lu[0] = result[0];
            lu[1] = result[1];
            return result;
        });

        SimpleMatrix L = lu[0];
        SimpleMatrix U = lu[1];

        printMatrix("L:", L);
        printMatrix("U:", U);

        SimpleMatrix y = forwardSubstitution(L, b);
        SimpleMatrix xLu = backwardSubstitution(U, y);

        System.out.println("LU solution:");
        printMatrix(xLu);

        // =========================
        // Cholesky decomposition
        // =========================
        SimpleMatrix[] chol = new SimpleMatrix[1];

        Timer.measure("Cholesky decomposition", () -> {
            chol[0] = choleskyDecomposition(A);
            return chol[0];
        });

        printMatrix("L (Cholesky):", chol[0]);

        // =========================
        // Iterative methods
        // =========================
        SimpleMatrix x0 = new SimpleMatrix(n, 1);

        Object[] jacobi = Timer.measure("Jacobi method", () ->
                jacobiMethod(A, b, x0, 1e-14, 10000));

        System.out.println("Jacobi solution:");
        printMatrix((SimpleMatrix) jacobi[0]);
        System.out.println("Iterations: " + jacobi[1] + "\n");

        Object[] gs = Timer.measure("Gauss-Seidel method", () ->
                gaussSeidelMethod(A, b, x0, 1e-14, 10000));

        System.out.println("Gauss-Seidel solution:");
        printMatrix((SimpleMatrix) gs[0]);
        System.out.println("Iterations: " + gs[1] + "\n");

        // =========================
        // Sweep di omega per SOR e JOR
        // =========================
        double omegaStart = 0.0;
        double omegaEnd = 2.0;
        double omegaStep = 0.1;

        int omegaCount = (int) ((omegaEnd - omegaStart) / omegaStep) + 1;

        double[] omegas = new double[omegaCount];
        double[] sorTimes = new double[omegaCount];
        double[] jorTimes = new double[omegaCount];

        for (int idx = 0; idx < omegaCount; idx++) {
            double omega = omegaStart + idx * omegaStep;
            omegas[idx] = omega;

            Object[] sor = Timer.measure("SOR (ω=" + omega + ")", () ->
                    SOR(A, b, new SimpleMatrix(n, 1), 1e-14, 10000, omega), omega);

            sorTimes[idx] = Timer.measures.get(omega);
            System.out.printf("SOR ω=%.2f -> Iterations: %d%n", omega, sor[1]);

            Object[] jor = Timer.measure("JOR (ω=" + omega + ")", () ->
                    JOR(A, b, new SimpleMatrix(n, 1), 1e-14, 10000, omega), omega + 1000);

            jorTimes[idx] = Timer.measures.get(omega + 1000);
            System.out.printf("JOR ω=%.2f -> Iterations: %d%n", omega, jor[1]);
        }

        PlotUtils.plotMultiple(
                omegas,
                new double[][]{sorTimes, jorTimes},
                new String[]{"SOR", "JOR"},
                "Iteration Time vs Omega"
        );

        // =========================
        // Eigenvalues
        // =========================
        SimpleEVD<SimpleMatrix> evd = Timer.measure("Eigenvalues", A::eig);
        System.out.println("\nEigenvalues:");
       for (int i = 0; i < Math.min(5, evd.getNumberOfEigenvalues()); i++) {
            System.out.println(evd.getEigenvalue(i));
       }

        double maxLambda = Timer.measure("Max eigenvalue", () -> maxEigenValue(A, 10000, 1e-14));

        System.out.println("Max eigenValue:\n" + maxLambda);

        double minLambda = Timer.measure("Min eigenvalue", () -> minEigenValue(A, 10000, 1e-14));

        System.out.println("Min eigenValue:\n" + minLambda);

    }

    public static SimpleMatrix multiplyMatrix(SimpleMatrix m1, SimpleMatrix m2){
        return m1.mult(m2);
    }

    // =========================
    // Direct solve
    // =========================
    public static SimpleMatrix directSolve(SimpleMatrix A, SimpleMatrix b) {
        return A.solve(b);
    }

    // =========================
    // LU decomposition
    // =========================
    public static SimpleMatrix[] luDecomposition(SimpleMatrix A) {

        int n = A.numRows();

        SimpleMatrix L = new SimpleMatrix(n, n);
        SimpleMatrix U = new SimpleMatrix(n, n);

        for (int i = 0; i < n; i++) {

            for (int k = i; k < n; k++) {
                double sum = 0;
                for (int j = 0; j < i; j++) {
                    sum += L.get(i, j) * U.get(j, k);
                }
                U.set(i, k, A.get(i, k) - sum);
            }

            L.set(i, i, 1.0);

            for (int k = i + 1; k < n; k++) {
                double sum = 0;
                for (int j = 0; j < i; j++) {
                    sum += L.get(k, j) * U.get(j, i);
                }
                L.set(k, i, (A.get(k, i) - sum) / U.get(i, i));
            }
        }

        return new SimpleMatrix[]{L, U};
    }

    // =========================
    // Forward substitution
    // =========================
    public static SimpleMatrix forwardSubstitution(SimpleMatrix L, SimpleMatrix b) {

        int n = L.numRows();
        SimpleMatrix y = new SimpleMatrix(n, 1);

        for (int i = 0; i < n; i++) {
            double sum = 0;
            for (int j = 0; j < i; j++) {
                sum += L.get(i, j) * y.get(j);
            }
            y.set(i, (b.get(i) - sum) / L.get(i, i));
        }

        return y;
    }

    // =========================
    // Backward substitution
    // =========================
    public static SimpleMatrix backwardSubstitution(SimpleMatrix U, SimpleMatrix y) {

        int n = U.numRows();
        SimpleMatrix x = new SimpleMatrix(n, 1);

        for (int i = n - 1; i >= 0; i--) {
            double sum = 0;
            for (int j = i + 1; j < n; j++) {
                sum += U.get(i, j) * x.get(j);
            }
            x.set(i, (y.get(i) - sum) / U.get(i, i));
        }

        return x;
    }

    // =========================
    // Cholesky decomposition
    // =========================
    public static SimpleMatrix choleskyDecomposition(SimpleMatrix A) {

        int n = A.numRows();
        SimpleMatrix L = new SimpleMatrix(n, n);

        for (int i = 0; i < n; i++) {
            for (int j = 0; j <= i; j++) {

                double sum = 0;
                for (int k = 0; k < j; k++) {
                    sum += L.get(i, k) * L.get(j, k);
                }

                if (i == j) {
                    double value = A.get(i, i) - sum;
                    L.set(i, j, Math.sqrt(Math.max(value, 1e-12)));
                } else {
                    L.set(i, j, (A.get(i, j) - sum) / L.get(j, j));
                }
            }
        }

        return L;
    }

    // =========================
    // Jacobi
    // =========================
    public static Object[] jacobiMethod(SimpleMatrix A, SimpleMatrix b,
                                        SimpleMatrix x0, double tol, int maxIter) {

        int n = A.numRows();
        SimpleMatrix x = x0.copy();

        for (int iter = 0; iter < maxIter; iter++) {

            SimpleMatrix xNew = new SimpleMatrix(n, 1);

            Object[] xNew1 = iterativeMethod(A, b, tol, n, x, xNew, iter);
            if (xNew1 != null) return xNew1;

            x = xNew;
        }

        return new Object[]{x, maxIter};
    }

    private static Object[] iterativeMethod(SimpleMatrix A, SimpleMatrix b, double tol, int n, SimpleMatrix x, SimpleMatrix xNew, int iter) {
        for (int i = 0; i < n; i++) {
            double sum = 0;
            for (int j = 0; j < n; j++) {
                if (i != j) {
                    sum += A.get(i, j) * x.get(j);
                }
            }
            xNew.set(i, (b.get(i) - sum) / A.get(i, i));
        }

        if (converged(x, xNew, tol)) {
            return new Object[]{xNew, iter + 1};
        }
        return null;
    }

    // =========================
    // Gauss-Seidel
    // =========================
    public static Object[] gaussSeidelMethod(SimpleMatrix A, SimpleMatrix b,
                                             SimpleMatrix x0, double tol, int maxIter) {

        int n = A.numRows();
        SimpleMatrix x = x0.copy();

        for (int iter = 0; iter < maxIter; iter++) {

            SimpleMatrix xOld = x.copy();

            for (int i = 0; i < n; i++) {
                double sum = 0;
                for (int j = 0; j < n; j++) {
                    if (i != j) {
                        sum += A.get(i, j) * x.get(j);
                    }
                }
                x.set(i, (b.get(i) - sum) / A.get(i, i));
            }

            if (converged(xOld, x, tol)) {
                return new Object[]{x, iter + 1};
            }
        }

        return new Object[]{x, maxIter};
    }

    // =========================
    // JOR
    // =========================
    public static Object[] JOR(SimpleMatrix A, SimpleMatrix b, SimpleMatrix x0,
                               double tol, int maxIter, double omega) {

        int n = A.numRows();
        SimpleMatrix x = x0.copy();

        for (int iter = 0; iter < maxIter; iter++) {

            SimpleMatrix xNew = new SimpleMatrix(n, 1);

            for (int i = 0; i < n; i++) {
                double sum = 0;

                for (int j = 0; j < n; j++) {
                    if (i != j) {
                        sum += A.get(i, j) * x.get(j);
                    }
                }

                double xi = (b.get(i) - sum) / A.get(i, i);
                xNew.set(i, (1 - omega) * x.get(i) + omega * xi);
            }

            if (converged(x, xNew, tol)) {
                return new Object[]{xNew, iter + 1};
            }

            x = xNew;
        }

        return new Object[]{x, maxIter};
    }

    // =========================
    // SOR
    // =========================
    public static Object[] SOR(SimpleMatrix A, SimpleMatrix b, SimpleMatrix x0,
                               double tol, int maxIter, double omega) {

        int n = A.numRows();
        SimpleMatrix x = x0.copy();

        for (int iter = 0; iter < maxIter; iter++) {

            SimpleMatrix xOld = x.copy();

            for (int i = 0; i < n; i++) {
                double sum = 0;

                for (int j = 0; j < n; j++) {
                    if (i != j) {
                        sum += A.get(i, j) * x.get(j);
                    }
                }

                double xi = (b.get(i) - sum) / A.get(i, i);
                x.set(i, (1 - omega) * x.get(i) + omega * xi);
            }

            if (converged(xOld, x, tol)) {
                return new Object[]{x, iter + 1};
            }
        }

        return new Object[]{x, maxIter};
    }

    // =========================
    // Power method per massimo autovalore
    // =========================
    public static double maxEigenValue(SimpleMatrix A, int maxIter, double tol) {

        int n = A.numRows();

        SimpleMatrix q = new SimpleMatrix(n, 1);
        q.set(1, 1);
        SimpleMatrix q_old;
        SimpleMatrix z;
        double mi = 0;

        for (int i = 0; i < maxIter; i++){
            q_old = q.copy();
            z = A.mult(q);
            q = z.divide(z.normF());
            mi = q.transpose().mult(A).mult(q).get(0);
            if(converged(q_old, q, tol)){
                return mi;
            }
        }

        return mi;
    }

    public static double minEigenValue(SimpleMatrix A, int maxIter, double tol) {

        int n = A.numRows();

        SimpleMatrix q = new SimpleMatrix(n, 1);
        q.set(1, 1);

        SimpleMatrix q_old;
        SimpleMatrix z;
        double mi = 0;

        // LU UNA SOLA VOLTA
        SimpleMatrix[] lu = luDecomposition(A);
        SimpleMatrix L = lu[0];
        SimpleMatrix U = lu[1];

        for (int i = 0; i < maxIter; i++) {
            q_old = q.copy();
            SimpleMatrix y = forwardSubstitution(L, q);
            z = backwardSubstitution(U, y);
            q = z.divide(z.normF());
            mi = q.transpose().mult(A).mult(q).get(0);
            if (converged(q_old, q, tol)) {
                return mi;
            }
        }

        return mi;
    }

    private static boolean converged(SimpleMatrix xOld, SimpleMatrix xNew, double tol) {

        double diff = xNew.minus(xOld).normF();
        double norm = xNew.normF();

        if (norm < 1e-15) {
            return diff < tol;
        }

        return diff / norm < tol;
    }

    // =========================
    // Print
    // =========================
    public static void printMatrix(SimpleMatrix M) {

        for (int i = 0; i < M.numRows(); i++) {
            for (int j = 0; j < M.numCols(); j++) {
                System.out.printf("%10.6f ", M.get(i, j));
            }
            System.out.println();
        }
        System.out.println();
    }

    public static void printMatrix(String name, SimpleMatrix M) {
        System.out.println(name);
        printMatrix(M);
    }
}