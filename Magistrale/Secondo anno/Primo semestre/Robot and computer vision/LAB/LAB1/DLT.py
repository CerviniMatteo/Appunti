import numpy as np
from numpy.linalg import svd, qr, inv, norm, det
import matplotlib.pyplot as plt
import matplotlib.image as mpimg

# Matrix containing the 12 collected 3D points (homogeneous coordinates)
I = np.array([
    [0, 0, 0, 1],
    [80, 0, 0, 1],
    [0, -2.7, 0, 1],
    [0, 0, -180, 1],
    [51.7, 1.8, -5.9, 1],
    [64.4, 0, -19, 1],
    [12.5, 0, -19.2, 1],
    [17.7, 5.5, -25.3, 1],
    [59.6, 0, -44.4, 1],
    [22.6, 14.3, -57, 1],
    [52.4, 0, -108.3, 1],
    [73.1, 22.9, -91.9, 1]
], dtype=float)

# Corresponding 2D image points (homogeneous coordinates)
q = np.array([
    [124.26, 3196, 1],
    [2963.84, 3132, 1],
    [149.60, 3254.21, 1],
    [1000, 1269, 1],
    [1949, 2949, 1],
    [2262, 2672.45, 1],
    [721.39, 2700, 1],
    [871.97, 2445, 1],
    [1995.64, 2237.91, 1],
    [1132, 1810.34, 1],
    [1708.47, 1631.24, 1],
    [2154.44, 1330, 1]
], dtype=float)

print("3D points:", I.shape)
print("2D points:", q.shape)

# --------------------------------------------------
# 1. Construct the DLT matrix
# --------------------------------------------------

a_x = np.hstack((
    -I,
    np.zeros_like(I),
    I * q[:, [0]]
))

a_y = np.hstack((
    np.zeros_like(I),
    -I,
    I * q[:, [1]]
))

M = np.vstack((a_x, a_y))

print("DLT matrix:", M.shape)

# --------------------------------------------------
# 2. Estimate the projection matrix using SVD
# --------------------------------------------------

U, S, V_t = svd(M, full_matrices=True)
P = V_t[-1, :].reshape(3, 4)

print("\nProjection matrix P:\n", P)

# --------------------------------------------------
# 3. Decompose P using QR of the inverse
# --------------------------------------------------

H = P[:, :3]

# inv(H) = Q @ U_qr
Q, U_qr = qr(inv(H))

# Since Q is orthogonal, inv(Q) = Q.T
# Correct the determinant to obtain a proper rotation
R = det(Q) * Q.T

# Recover K consistently with the corrected rotation
K = H @ R.T

# Normalize K so that K[2, 2] = 1
scale = K[2, 2]
K = K / scale
P = P / scale

# Recover translation from P = K [R | t]
t = inv(K) @ P[:, 3]

print("\nIntrinsic matrix K:\n", K)
print("\nRotation matrix R:\n", R)
print("\nTranslation vector t:\n", t)

print("\nR @ R.T:\n", R @ R.T)
print("det(R):", det(R))

# --------------------------------------------------
# 4. Reproject the 3D points
# --------------------------------------------------

Rt = np.hstack((R, t.reshape(3, 1)))
q_prime = (K @ Rt @ I.T).T

# Convert homogeneous coordinates to 2D
q_2d = q[:, :2] / q[:, [2]]
q_prime_2d = q_prime[:, :2] / q_prime[:, [2]]

# --------------------------------------------------
# 5. Compute reprojection errors
# --------------------------------------------------

errors = norm(q_2d - q_prime_2d, axis=1)

print("\nReprojection errors (pixels):")
for i, error in enumerate(errors):
    print(f"Point {i + 1}: {error:.4f}")

print(f"\nMean reprojection error: {np.mean(errors):.4f} pixels")
print(f"Maximum reprojection error: {np.max(errors):.4f} pixels")

# --------------------------------------------------
# 6. Display measured and reprojected points
# --------------------------------------------------

img = mpimg.imread("scene.jpg")

fig, ax = plt.subplots(figsize=(14, 8))
ax.imshow(img, origin="upper")

ax.scatter(
    q_2d[:, 0], q_2d[:, 1],
    c="lime", marker="o", s=25,
    label="Measured points (q)"
)

ax.scatter(
    q_prime_2d[:, 0], q_prime_2d[:, 1],
    c="red", marker="x", s=40,
    label="Reprojected points"
)

# Connect each measured point to its corresponding reprojected point
for i in range(len(q_2d)):
    ax.plot(
        [q_2d[i, 0], q_prime_2d[i, 0]],
        [q_2d[i, 1], q_prime_2d[i, 1]],
        color="yellow",
        linewidth=1,
        label="Reprojection error" if i == 0 else None
    )

# Label measured points
for i in range(len(q_2d)):
    ax.annotate(
        str(i + 1),
        (q_2d[i, 0], q_2d[i, 1]),
        color="lime",
        fontsize=8,
        xytext=(4, 4),
        textcoords="offset points"
    )

ax.set_xlim(0, img.shape[1])
ax.set_ylim(img.shape[0], 0)
ax.set_aspect("equal")
ax.set_title("Measured vs. Reprojected Image Points")
ax.legend()

fig.tight_layout()
fig.savefig(
    "scene_with_points.png",
    bbox_inches="tight",
    pad_inches=0,
    dpi=300
)

plt.show()
plt.close(fig)