
import cv2
import numpy as np


# ==================================================
# POINT NORMALIZATION
# ==================================================

def normalize_points(points):

    points = np.asarray(points, dtype=np.float64)

    centroid = np.mean(points, axis=0)
    centered = points - centroid

    mean_distance = np.mean(
        np.linalg.norm(centered, axis=1)
    )

    assert mean_distance > 0, "Invalid point distribution"

    scale = np.sqrt(2) / mean_distance

    T = np.array([
        [scale, 0, -scale * centroid[0]],
        [0, scale, -scale * centroid[1]],
        [0, 0, 1]
    ])

    points_h = np.column_stack([
        points,
        np.ones(len(points))
    ])

    normalized = (T @ points_h.T).T

    return normalized[:, :2], T


# ==================================================
# NORMALIZED 8-POINT ALGORITHM
# ==================================================

def estimate_fundamental_matrix(points1, points2):

    assert len(points1) == len(points2), \
        "Point arrays must have the same length"

    assert len(points1) >= 8, \
        "At least 8 correspondences are required"

    # Normalize points
    points1_norm, T1 = normalize_points(points1)
    points2_norm, T2 = normalize_points(points2)

    # Construct matrix A
    A = np.zeros((len(points1), 9))

    for i in range(len(points1)):

        x1, y1 = points1_norm[i]
        x2, y2 = points2_norm[i]

        A[i] = [
            x2 * x1,
            x2 * y1,
            x2,
            y2 * x1,
            y2 * y1,
            y2,
            x1,
            y1,
            1
        ]

    # SVD of A
    _, _, Vh = np.linalg.svd(A)

    # Extract solution
    f = Vh[-1, :]

    F_norm = f.reshape(3, 3)

    # Enforce rank-2 constraint
    U, S, Vh = np.linalg.svd(F_norm)

    S[-1] = 0

    F_norm = U @ np.diag(S) @ Vh

    # Denormalize
    F = T2.T @ F_norm @ T1

    # Normalize F
    norm = np.linalg.norm(F)

    assert norm > 0, "Invalid fundamental matrix"

    F = F / norm

    return F


# ==================================================
# STEREO PIPELINE
# ==================================================

def stereo_pipeline(left, right):

    # ==================================================
    # 1. IMAGE PREPROCESSING
    # ==================================================

    assert left is not None and right is not None, \
        "Invalid input images"

    gray1 = cv2.cvtColor(
        left,
        cv2.COLOR_RGB2GRAY
    )

    gray2 = cv2.cvtColor(
        right,
        cv2.COLOR_RGB2GRAY
    )

    # ==================================================
    # 2. SIFT FEATURE EXTRACTION
    # ==================================================

    sift = cv2.SIFT_create()

    kp1, des1 = sift.detectAndCompute(gray1, None)
    kp2, des2 = sift.detectAndCompute(gray2, None)

    print("\n========== SIFT ==========")

    print("Left keypoints:", len(kp1))
    print("Right keypoints:", len(kp2))

    assert des1 is not None and des2 is not None, \
        "No descriptors found"

    # ==================================================
    # 3. FEATURE MATCHING
    # ==================================================

    bf = cv2.BFMatcher(
        cv2.NORM_L2,
        crossCheck=False
    )

    matches = bf.knnMatch(
        des1,
        des2,
        k=2
    )

    # Lowe's ratio test
    good = []

    for pair in matches:

        if len(pair) < 2:
            continue

        m, n = pair

        if m.distance < 0.75 * n.distance:
            good.append(m)

    print("\n========== MATCHING ==========")

    print("Good matches:", len(good))

    assert len(good) >= 8, \
        "At least 8 matches are required"

    # ==================================================
    # 4. EXTRACT MATCHED POINTS
    # ==================================================

    pts1 = np.float64([
        kp1[m.queryIdx].pt for m in good
    ])

    pts2 = np.float64([
        kp2[m.trainIdx].pt for m in good
    ])

    # ==================================================
    # 5. MANUAL NORMALIZED 8-POINT ALGORITHM
    # ==================================================

    F_manual = estimate_fundamental_matrix(
        pts1,
        pts2
    )

    print("\n========== MANUAL 8-POINT ==========")

    print(F_manual)

    # ==================================================
    # 6. RANSAC
    # ==================================================

    F_ransac, mask = cv2.findFundamentalMat(
        pts1.astype(np.float32),
        pts2.astype(np.float32),
        cv2.FM_RANSAC,
        1.0,
        0.99
    )

    assert F_ransac is not None and mask is not None, \
        "RANSAC estimation failed"

    assert F_ransac.shape == (3, 3), \
        "Unexpected fundamental matrix dimensions"

    mask = mask.ravel().astype(bool)

    pts1_inliers = pts1[mask]
    pts2_inliers = pts2[mask]

    print("\n========== RANSAC ==========")

    print("Initial matches:", len(pts1))
    print("Inliers:", len(pts1_inliers))
    print("Outliers:", np.sum(~mask))

    assert len(pts1_inliers) >= 8, \
        "Not enough RANSAC inliers"

    # ==================================================
    # 7. RECOMPUTE F USING ONLY INLIERS
    # ==================================================

    F_refined = estimate_fundamental_matrix(
        pts1_inliers,
        pts2_inliers
    )

    print("\n========== REFINED FUNDAMENTAL MATRIX ==========")

    print(F_refined)

    # ==================================================
    # 8. EPIPOLAR LINE EXAMPLE
    # ==================================================

    # Example point in left image
    x1 = np.array([
        [500],
        [300],
        [1]
    ])

    # Corresponding epipolar line in right image
    l_right = F_refined @ x1

    print("\nEpipolar line in right image:")
    print(l_right.ravel())

    # ==================================================
    # 9. RETURN RESULTS
    # ==================================================

    return {

        "F": F_refined,
        "F_manual": F_manual,
        "F_ransac": F_ransac,

        "pts1": pts1,
        "pts2": pts2,

        "pts1_inliers": pts1_inliers,
        "pts2_inliers": pts2_inliers,

        "keypoints1": kp1,
        "keypoints2": kp2,

        "matches": good,
        "inlier_mask": mask

    }
