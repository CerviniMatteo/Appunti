import os
import glob
import cv2 as cv
import numpy as np

def detect_chessboard_corners(
    photos_dir,
    chessboard_size,
    square_size,
    max_images,
    detection_dir="detection"
):
    os.makedirs(detection_dir, exist_ok=True)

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

    criteria = (
        cv.TERM_CRITERIA_EPS + cv.TERM_CRITERIA_MAX_ITER,
        30,
        0.001
    )

    flags = (
        cv.CALIB_CB_EXHAUSTIVE
        | cv.CALIB_CB_ACCURACY
        | cv.CALIB_CB_NORMALIZE_IMAGE
    )

    clahe = cv.createCLAHE(
        clipLimit=3.0,
        tileGridSize=(8, 8)
    )

    objpoints, imgpoints, valid_images = [], [], []
    image_size = None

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
                    gray,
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

    return objpoints, imgpoints, valid_images, image_size