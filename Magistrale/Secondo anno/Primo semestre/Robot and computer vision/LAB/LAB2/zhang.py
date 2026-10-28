
import os
import glob
import cv2 as cv
import numpy as np

# --------------------------------------------------
# 1. Configuration
# --------------------------------------------------

chessboard_size = (9, 6)  # Inner corners: columns, rows
square_size = 3.7         # Real-world square size

photos_dir = "photos"
detection_dir = "detection"
max_images = 6

criteria = (
    cv.TERM_CRITERIA_EPS + cv.TERM_CRITERIA_MAX_ITER,
    30,
    0.001
)

os.makedirs(detection_dir, exist_ok=True)

# --------------------------------------------------
# 2. Generate the 3D chessboard points
# --------------------------------------------------

objp = np.zeros(
    (chessboard_size[0] * chessboard_size[1], 3),
    np.float32
)

objp[:, :2] = (
    np.mgrid[
        0:chessboard_size[0],
        0:chessboard_size[1]
    ].T.reshape(-1, 2) * square_size
)

# --------------------------------------------------
# 3. Load images
# --------------------------------------------------

images = sorted(
    p for p in glob.glob(os.path.join(photos_dir, "*"))
    if p.lower().endswith(
        (".jpg", ".jpeg", ".png", ".bmp", ".tif", ".tiff")
    )
)[:max_images]

if len(images) != max_images:
    raise ValueError(
        f"Expected {max_images} images in '{photos_dir}', "
        f"found {len(images)}."
    )

objpoints = []
imgpoints = []
valid_images = []
image_size = None

# --------------------------------------------------
# 4. Detect and visualize chessboard corners
# --------------------------------------------------

# BGR palette: a different color for each row.
row_colors = [
    (210, 90, 155),   # Purple
    (230, 190, 40),   # Cyan
    (80, 190, 90),    # Green
    (40, 145, 255),   # Orange
    (210, 100, 50),   # Blue
    (180, 80, 220),   # Pink
]

dark = (35, 30, 35)
white = (255, 255, 255)

# Create CLAHE once and reuse it for all images.
clahe = cv.createCLAHE(
    clipLimit=3.0,
    tileGridSize=(8, 8)
)

flags = (
    cv.CALIB_CB_EXHAUSTIVE
    | cv.CALIB_CB_ACCURACY
    | cv.CALIB_CB_NORMALIZE_IMAGE
)

for fname in images:
    img = cv.imread(fname)

    if img is None:
        print(f"Could not read: {fname}")
        continue

    gray = cv.cvtColor(img, cv.COLOR_BGR2GRAY)

    if image_size is None:
        image_size = gray.shape[::-1]
    elif gray.shape[::-1] != image_size:
        raise ValueError(
            "All images must have the same resolution."
        )

    enhanced = clahe.apply(gray)

    # Robust chessboard detection.
    ret, corners = cv.findChessboardCornersSB(
        enhanced,
        chessboard_size,
        flags=flags
    )

    # Fallback to the classic detector.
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

    corners = corners.astype(np.float32)

    objpoints.append(objp.copy())
    imgpoints.append(corners)
    valid_images.append(fname)

    # --------------------------------------------------
    # Draw a colorful grid: one color per row
    # --------------------------------------------------

    preview = img.copy()
    points = corners.reshape(-1, 2)

    for r in range(chessboard_size[1]):
        color = row_colors[r % len(row_colors)]

        start = r * chessboard_size[0]
        row_points = points[
            start:start + chessboard_size[0]
        ]

        # Draw horizontal segments.
        for c in range(chessboard_size[0] - 1):
            p1 = tuple(
                np.round(row_points[c]).astype(int)
            )
            p2 = tuple(
                np.round(row_points[c + 1]).astype(int)
            )

            cv.line(
                preview, p1, p2,
                dark, 7, cv.LINE_AA
            )
            cv.line(
                preview, p1, p2,
                color, 4, cv.LINE_AA
            )

        # Draw markers and labels for this row.
        for c in range(chessboard_size[0]):
            i = r * chessboard_size[0] + c
            x, y = np.round(points[i]).astype(int)

            # Dark outer border.
            cv.circle(
                preview, (x, y),
                10, dark, -1, cv.LINE_AA
            )

            # Row-specific colored center.
            cv.circle(
                preview, (x, y),
                7, color, -1, cv.LINE_AA
            )

            # Small white center.
            cv.circle(
                preview, (x, y),
                2, white, -1, cv.LINE_AA
            )

            # Numbered labels.
            label = str(i + 1)
            label_pos = (x + 11, y - 10)

            cv.putText(
                preview, label, label_pos,
                cv.FONT_HERSHEY_SIMPLEX,
                0.65, dark, 4, cv.LINE_AA
            )
            cv.putText(
                preview, label, label_pos,
                cv.FONT_HERSHEY_SIMPLEX,
                0.65, white, 1, cv.LINE_AA
            )

    # Save visualization in a separate folder.
    output_name = (
        os.path.splitext(os.path.basename(fname))[0]
        + "_detected.png"
    )
    output_path = os.path.join(
        detection_dir, output_name
    )

    if not cv.imwrite(output_path, preview):
        print(f"Could not save: {output_path}")
    else:
        print(f"Detected: {fname}")
        print(f"Saved visualization: {output_path}")

# --------------------------------------------------
# 5. Validate detections
# --------------------------------------------------

if len(objpoints) < 3:
    raise RuntimeError(
        f"Only {len(objpoints)} images were detected successfully. "
        "At least 3 valid views are recommended."
    )

print(
    f"\nSuccessfully detected {len(valid_images)} "
    f"out of {len(images)} images."
)

# --------------------------------------------------
# 6. Calibrate the camera
# --------------------------------------------------

rms, K, dist_coeffs, rvecs, tvecs = cv.calibrateCamera(
    objpoints,
    imgpoints,
    image_size,
    None,
    None
)

print("\n========== CALIBRATION RESULTS ==========")
print("Number of valid images:", len(valid_images))
print(f"RMS reprojection error: {rms:.6f} pixels")
print("\nIntrinsic matrix K:\n", K)
print("\nDistortion coefficients:\n", dist_coeffs)

# --------------------------------------------------
# 7. Compute extrinsic parameters for each image
# --------------------------------------------------

rotation_matrices = []

for i, fname in enumerate(valid_images):
    R, _ = cv.Rodrigues(rvecs[i])
    t = tvecs[i]

    rotation_matrices.append(R)

    print(f"\n========== {fname} ==========")
    print("\nRotation matrix R:\n", R)
    print("\nTranslation vector t:\n", t)
    print("\nR @ R.T:\n", R @ R.T)
    print("det(R):", np.linalg.det(R))

# --------------------------------------------------
# 8. Calculate reprojection errors
# --------------------------------------------------

all_errors = []

print("\n========== REPROJECTION ERRORS ==========")

for i, fname in enumerate(valid_images):
    projected, _ = cv.projectPoints(
        objpoints[i],
        rvecs[i],
        tvecs[i],
        K,
        dist_coeffs
    )

    measured = imgpoints[i].reshape(-1, 2)
    projected = projected.reshape(-1, 2)

    errors = np.linalg.norm(
        measured - projected,
        axis=1
    )

    all_errors.extend(errors.tolist())

    print(f"\nImage: {fname}")
    print(f"Mean error: {errors.mean():.4f} pixels")
    print(f"Maximum error: {errors.max():.4f} pixels")

print("\n========== OVERALL ERROR ==========")
print(
    f"Mean reprojection error: "
    f"{np.mean(all_errors):.4f} pixels"
)
print(
    f"Maximum reprojection error: "
    f"{np.max(all_errors):.4f} pixels"
)

# --------------------------------------------------
# 9. Save calibration results
# --------------------------------------------------

np.savez(
    "calibration_results.npz",
    K=K,
    dist_coeffs=dist_coeffs,
    rvecs=np.array(rvecs),
    tvecs=np.array(tvecs),
    rotation_matrices=np.array(rotation_matrices),
    rms=rms,
    image_names=np.array(valid_images)
)

print("\nCalibration saved to calibration_results.npz")
print(f"Detected images saved in '{detection_dir}/'")
