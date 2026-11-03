
import os
import glob
import cv2 as cv
import numpy as np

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

# ==================================================
# 2. GENERATE 3D CHESSBOARD POINTS
# ==================================================

objp = np.zeros(
    (chessboard_size[0] * chessboard_size[1], 3),
    np.float64
)

objp[:, :2] = (
    np.mgrid[
        0:chessboard_size[0],
        0:chessboard_size[1]
    ].T.reshape(-1, 2) * square_size
)

# ==================================================
# 3. LOAD IMAGES
# ==================================================

images = sorted(
    p for p in glob.glob(os.path.join(photos_dir, "*"))
    if p.lower().endswith(
        (".jpg", ".jpeg", ".png", ".bmp", ".tif", ".tiff")
    )
)[:max_images]

if len(images) != max_images:
    raise ValueError(
        f"Expected {max_images} images, found {len(images)}."
    )

objpoints = []
imgpoints = []
valid_images = []
image_size = None

criteria = (
    cv.TERM_CRITERIA_EPS + cv.TERM_CRITERIA_MAX_ITER,
    30,
    0.001
)

clahe = cv.createCLAHE(
    clipLimit=3.0,
    tileGridSize=(8, 8)
)

flags = (
    cv.CALIB_CB_EXHAUSTIVE
    | cv.CALIB_CB_ACCURACY
    | cv.CALIB_CB_NORMALIZE_IMAGE
)

# ==================================================
# 4. CHESSBOARD DETECTION
# ==================================================

for fname in images:

    img = cv.imread(fname)

    if img is None:
        print(f"Could not read: {fname}")
        continue

    gray = cv.cvtColor(img, cv.COLOR_BGR2GRAY)

    if image_size is None:
        image_size = gray.shape[::-1]

    elif gray.shape[::-1] != image_size:
        raise ValueError("Different image resolutions.")

    enhanced = clahe.apply(gray)

    ret, corners = cv.findChessboardCornersSB(
        enhanced,
        chessboard_size,
        flags=flags
    )

    if not ret:
        ret, corners = cv.findChessboardCorners(
            enhanced,
            chessboard_size,
            None
        )

        if ret:
            corners = cv.cornerSubPix(
                enhanced,
                corners,
                (11, 11),
                (-1, -1),
                criteria
            )

    if not ret:
        print(f"Chessboard not detected: {fname}")
        continue

    corners = corners.astype(np.float64)

    objpoints.append(objp.copy())
    imgpoints.append(corners.reshape(-1, 2))
    valid_images.append(fname)

    # Save detected corners visualization.
    preview = img.copy()

    cv.drawChessboardCorners(
        preview,
        chessboard_size,
        corners.astype(np.float32),
        True
    )

    output_name = (
        os.path.splitext(os.path.basename(fname))[0]
        + "_detected.png"
    )

    cv.imwrite(
        os.path.join(detection_dir, output_name),
        preview
    )

    print(f"Detected: {fname}")

if len(objpoints) < 3:
    raise RuntimeError("At least 3 valid views are required.")

print(f"\nValid images: {len(objpoints)}")

# ==================================================
# 5. NORMALIZATION FOR DLT
# ==================================================

def normalize_points(points):
    centroid = np.mean(points, axis=0)
    centered = points - centroid
    scale = np.sqrt(2) / np.mean(np.linalg.norm(centered, axis=1))

    T = np.array([
        [scale, 0, -scale * centroid[0]],
        [0, scale, -scale * centroid[1]],
        [0, 0, 1]
    ])

    points_h = np.column_stack((points, np.ones(len(points))))
    return (T @ points_h.T).T[:, :2], T


# --------------------------------------------------
# 5. Estimate homographies using DLT
# --------------------------------------------------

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
    H = np.linalg.inv(T_dst) @ VT[-1].reshape(3, 3) @ T_src
    return H / H[2, 2]


homographies = [
    estimate_homography(obj[:, :2], img)
    for obj, img in zip(objpoints, imgpoints)
]


# --------------------------------------------------
# 6. Construct A and solve Ab = 0
# --------------------------------------------------

def v_ij(H, i, j):
    h1, h2, h3 = H.T
    return np.array([
        h1[i]*h1[j],
        h1[i]*h2[j] + h2[i]*h1[j],
        h2[i]*h2[j],
        h3[i]*h1[j] + h1[i]*h3[j],
        h3[i]*h2[j] + h2[i]*h3[j],
        h3[i]*h3[j]
    ])


A = np.vstack([
    row
    for H in homographies
    for row in (v_ij(H, 0, 1), v_ij(H, 0, 0) - v_ij(H, 1, 1))
])

_, S, VT = np.linalg.svd(A)
b = VT[-1]

B = np.array([
    [b[0], b[1], b[3]],
    [b[1], b[2], b[4]],
    [b[3], b[4], b[5]]
])

if np.all(np.linalg.eigvalsh(B) < 0):
    B = -B

if np.any(np.linalg.eigvalsh(B) <= 0):
    raise RuntimeError("B is not positive definite.")


# --------------------------------------------------
# 7. Recover intrinsic matrix K
# --------------------------------------------------

K = np.linalg.cholesky(np.linalg.inv(B)).T
K /= K[2, 2]


# --------------------------------------------------
# 8. Recover extrinsic parameters
# --------------------------------------------------

R_matrices, t_vectors = [], []
K_inv = np.linalg.inv(K)

for H in homographies:
    h1, h2, h3 = H.T

    lam = 1 / np.linalg.norm(K_inv @ h1)
    r1, r2, t = lam * K_inv @ h1, lam * K_inv @ h2, lam * K_inv @ h3

    if t[2] < 0:
        r1, r2, t = -r1, -r2, -t

    R_approx = np.column_stack((r1, r2, np.cross(r1, r2)))
    U_R, _, VT_R = np.linalg.svd(R_approx)

    D = np.diag([1, 1, np.linalg.det(U_R @ VT_R)])
    R = U_R @ D @ VT_R

    R_matrices.append(R)
    t_vectors.append(t.reshape(3, 1))


print("Singular values:", S)
print("\nIntrinsic matrix K:\n", K)

for i, (R, t) in enumerate(zip(R_matrices, t_vectors)):
    print(f"\nImage {i + 1}")
    print("R:\n", R)
    print("t:\n", t)
# ==================================================
# 9. REPROJECTION
# ==================================================

total_squared_error = 0
total_points = 0

for i in range(len(objpoints)):

    # Convert board coordinates to homogeneous coordinates.
    points_3D = objpoints[i].T

    # Apply extrinsic transformation.
    camera_points = (
        R_matrices[i] @ points_3D
        + t_vectors[i]
    )

    # Project onto image plane.
    projected_homogeneous = K @ camera_points

    projected_points = (
        projected_homogeneous[:2]
        / projected_homogeneous[2]
    ).T

    original_points = imgpoints[i]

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
        original_points, projected_points
    ):

        p1 = tuple(np.round(original).astype(int))
        p2 = tuple(np.round(projected).astype(int))

        # Detected points: green.
        cv.circle(img, p1, 5, (0, 255, 0), -1)

        # Reprojected points: red.
        cv.circle(img, p2, 3, (0, 0, 255), -1)

        # Difference between detected and projected.
        cv.line(img, p1, p2, (255, 0, 0), 1)

    output_path = os.path.join(
        reprojection_dir,
        f"reprojection_{i + 1}.png"
    )

    cv.imwrite(output_path, img)


# ==================================================
# 10. FINAL REPROJECTION ERROR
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

print("\nReprojection images saved in:", detection_dir)
