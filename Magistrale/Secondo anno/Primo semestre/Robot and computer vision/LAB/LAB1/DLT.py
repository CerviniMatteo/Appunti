import numpy as np
import pandas
import pandas as pd
from numpy.linalg import svd
from numpy.linalg import qr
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
    [12.5, 0, -12, 1],
    [17.7, 5.5, -25.3, 1],
    [59.6, 0, -44.4, 1],
    [22.6, 14.3, -57, 1],
    [52.4, 0, -108.3, 1],
    [73.1, 22.9, -91.9, 1]
], dtype=float)

# Matrix containing the corresponding 2D image points
q = np.array([
    [124.26, 3196, 1],
    [2963.84, 3132, 1],
    [149.60, 3254.21, 1],
    [1000, 1269, 1],
    [1949, 2949, 1],
    [2262, 2672.45, 1],
    [715.76, 2695.87, 1],
    [873.34, 2446.53, 1],
    [1995.64, 2237.91, 1],
    [1132, 1810.34, 1],
    [1708.47, 1631.24, 1],
    [2154.44, 1330, 1]
], dtype=float)

print("3D points:", I.shape)
print("2D points:", q.shape)

# Each row i is [-I_i, 0, x_i I_i], where x_i is the first image
# coordinate associated with the 3D point I_i.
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

# Perform Singular Value Decomposition (SVD) on the matrix M
U, S, V_t = svd(M)

# The last row of Vt (or the last column of V) corresponds to the smallest singular value
P = V_t[-1, :].reshape(3, 4)

# The first three columns of P correspond to the camera matrix, and the last column corresponds to the translation vector
H_inf = P[:, :3]
t = P[:, 3]

R_inv, K_inv = qr(np.linalg.inv(H_inf))

R = np.linalg.inv(R_inv)
K = np.linalg.inv(K_inv)

K = K / K[2, 2]  # Normalize K so that K[2, 2] = 1

print(K)
print(R)
print(t)

Rt = np.hstack((R, t.reshape(3, 1)))

q_prime = (K @ Rt @ I.T).T

# Convert homogeneous coordinates to 2D coordinates
q_2d = q[:, :2]
q_prime_2d = q_prime[:, :2]

# Load the original image
img = mpimg.imread("scene.jpg")

# Display image and points
plt.figure(figsize=(14, 8))
plt.imshow(img)

plt.scatter(
    q_2d[:, 0], q_2d[:, 1],
    c="lime", marker="o", s=1,
    label="Observed points"
)

plt.legend()
plt.xlim(0, img.shape[1])
plt.ylim(img.shape[0], 0)
plt.tight_layout()

# Save the figure before displaying it
plt.savefig("scene_with_points.jpg", bbox_inches="tight", pad_inches=0, dpi=300)

plt.show()
plt.close()