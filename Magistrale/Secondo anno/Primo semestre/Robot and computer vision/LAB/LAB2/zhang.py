
import os
import glob
import cv2 as cv
import numpy as np
from detect_chessboard_corners import detect_chessboard_corners

# ==================================================
# 1. CONFIGURATION
# ==================================================

chessboard_size = (9, 6)
square_size = 3.7

photos_dir = "photos"
detection_dir = "detection"
reprojection_dir = "reprojection"

max_images = 8

os.makedirs(detection_dir, exist_ok=True)
os.makedirs(reprojection_dir, exist_ok=True)

objpoints, imgpoints, valid_images, image_size = (
    detect_chessboard_corners(
        photos_dir,
        chessboard_size,
        square_size,
        max_images,
        detection_dir
    )
)

# ==================================================
# 4. ZHANG: POINT NORMALIZATION
# ==================================================

def normalize_points(points):

    centroid = np.mean(points, axis=0)
    centered = points - centroid

    mean_distance = np.mean(
        np.linalg.norm(centered, axis=1)
    )

    scale = np.sqrt(2) / mean_distance

    T = np.array([
        [scale, 0, -scale * centroid[0]],
        [0, scale, -scale * centroid[1]],
        [0, 0, 1]
    ])

    points_h = np.column_stack((
        points,
        np.ones(len(points))
    ))

    normalized = (T @ points_h.T).T[:, :2]

    return normalized, T


# ==================================================
# 5. ZHANG: HOMOGRAPHY ESTIMATION USING DLT + SVD
# ==================================================

def estimate_homography(obj_points, img_points):

    src, T_src = normalize_points(obj_points)
    dst, T_dst = normalize_points(img_points)

    D = []

    for (X, Y), (u, v) in zip(src, dst):

        D.extend([
            [-X, -Y, -1, 0, 0, 0, u*X, u*Y, u],
            [0, 0, 0, -X, -Y, -1, v*X, v*Y, v]
        ])

    _, _, VT = np.linalg.svd(D)

    H_normalized = VT[-1].reshape(3, 3)

    H = np.linalg.inv(T_dst) @ H_normalized @ T_src

    return H / H[2, 2]


homographies = [
    estimate_homography(obj[:, :2], img)
    for obj, img in zip(objpoints, imgpoints)
]


# ==================================================
# 6. ZHANG: CONSTRUCT V AND SOLVE Vb = 0
# ==================================================

def v_ij(H, i, j):

    hi = H[:, i]
    hj = H[:, j]

    return np.array([
        hi[0] * hj[0],
        hi[0] * hj[1] + hi[1] * hj[0],
        hi[1] * hj[1],
        hi[2] * hj[0] + hi[0] * hj[2],
        hi[2] * hj[1] + hi[1] * hj[2],
        hi[2] * hj[2]
    ])


V = np.vstack([
    row
    for H in homographies
    for row in (
        v_ij(H, 0, 1),
        v_ij(H, 0, 0) - v_ij(H, 1, 1)
    )
])

_, S, VT = np.linalg.svd(V)

b = VT[-1]

B = np.array([
    [b[0], b[1], b[3]],
    [b[1], b[2], b[4]],
    [b[3], b[4], b[5]]
])

# Ensure positive definiteness.
if np.all(np.linalg.eigvalsh(B) < 0):
    B = -B

if np.any(np.linalg.eigvalsh(B) <= 0):
    raise RuntimeError("B is not positive definite.")


# ==================================================
# 7. ZHANG: RECOVER INTRINSIC MATRIX K
# ==================================================

L = np.linalg.cholesky(B)

K = np.linalg.inv(L.T)
K /= K[2, 2]


# ==================================================
# 8. ZHANG: RECOVER EXTRINSIC PARAMETERS
# ==================================================

R_matrices = []
t_vectors = []

K_inv = np.linalg.inv(K)

for H, obj in zip(homographies, objpoints):

    # K^(-1) H = [r1, r2, t] up to scale.
    extrinsic = K_inv @ H

    r1, r2, t = extrinsic.T

    # Scale normalization.
    lam = 1 / np.linalg.norm(r1)

    r1 = lam * r1
    r2 = lam * r2
    t = lam * t

    # Ensure positive depth.
    depths = (
        r1[2] * obj[:, 0]
        + r2[2] * obj[:, 1]
        + t[2]
    )

    if np.mean(depths) < 0:
        r1, r2, t = -r1, -r2, -t

    # Complete the rotation matrix.
    r3 = np.cross(r1, r2)

    R_approx = np.column_stack((r1, r2, r3))

    # Project onto the nearest valid rotation matrix.
    U, _, VT = np.linalg.svd(R_approx)

    D = np.diag([
        1,
        1,
        np.linalg.det(U @ VT)
    ])

    R = U @ D @ VT

    R_matrices.append(R)
    t_vectors.append(t.reshape(3, 1))


# ==================================================
# 9. DISPLAY CALIBRATION RESULTS
# ==================================================

print("\nSingular values of V:")
print(S)

print("\nIntrinsic matrix K:")
print(K)

for i, (R, t) in enumerate(zip(R_matrices, t_vectors)):

    print(f"\nImage {i + 1}")
    print("Rotation matrix R:")
    print(R)

    print("Translation vector t:")
    print(t)


# ==================================================
# 10. REPROJECTION
# ==================================================

total_squared_error = 0
total_points = 0

for i, (obj, original_points) in enumerate(
    zip(objpoints, imgpoints)
):

    # Apply extrinsic transformation.
    camera_points = (
        R_matrices[i] @ obj.T
        + t_vectors[i]
    )

    # Project onto image plane.
    projected_homogeneous = K @ camera_points

    projected_points = (
        projected_homogeneous[:2]
        / projected_homogeneous[2]
    ).T

    # Euclidean reprojection errors.
    errors = np.linalg.norm(
        original_points - projected_points,
        axis=1
    )

    image_rmse = np.sqrt(np.mean(errors ** 2))

    total_squared_error += np.sum(errors ** 2)
    total_points += len(errors)

    print(
        f"\nImage {i + 1} RMSE: "
        f"{image_rmse:.4f} pixels"
    )

    # Draw reprojection results.
    img = cv.imread(valid_images[i])

    for original, projected in zip(
        original_points,
        projected_points
    ):

        p1 = tuple(np.round(original).astype(int))
        p2 = tuple(np.round(projected).astype(int))

        # Detected points: green.
        cv.circle(img, p1, 5, (0, 255, 0), -1)

        # Reprojected points: red.
        cv.circle(img, p2, 3, (0, 0, 255), -1)

        # Reprojection error.
        cv.line(img, p1, p2, (255, 0, 0), 1)

    cv.imwrite(
        os.path.join(
            reprojection_dir,
            f"reprojection_{i + 1}.png"
        ),
        img
    )


# ==================================================
# 11. FINAL REPROJECTION ERROR
# ==================================================

global_rmse = np.sqrt(
    total_squared_error / total_points
)

print("\n================================")
print("FINAL CALIBRATION RESULTS")
print("================================")

print("\nIntrinsic matrix K:")
print(K)

print("\nGlobal reprojection RMSE:")
print(f"{global_rmse:.4f} pixels")

print("\nReprojection images saved in:", reprojection_dir)
