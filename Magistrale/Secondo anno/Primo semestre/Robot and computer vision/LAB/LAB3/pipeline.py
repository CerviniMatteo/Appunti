
import cv2
import numpy as np


def normalize_points(points):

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


def estimate_fundamental_matrix(points1, points2):

    points1_norm, T1 = normalize_points(points1)
    points2_norm, T2 = normalize_points(points2)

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

    U, S, Vh = np.linalg.svd(A)

    F_norm = Vh[-1].reshape(3, 3)

    # Enforce rank-2 constraint
    U, S, Vh = np.linalg.svd(F_norm)

    S[-1] = 0

    F_norm = U @ np.diag(S) @ Vh

    # Denormalize
    F = T2.T @ F_norm @ T1

    return F / np.linalg.norm(F)


def stereo_pipeline(left, right):

    assert left is not None and right is not None, \
        "Invalid input images"

    # Resize right proportionally to match left height
    scale = left.shape[0] / right.shape[0]

    right = cv2.resize(
        right,
        None,
        fx=scale,
        fy=scale
    )

    # Convert BGR to RGB
    left = cv2.cvtColor(left, cv2.COLOR_BGR2RGB)
    right = cv2.cvtColor(right, cv2.COLOR_BGR2RGB)

    # SIFT feature extraction
    sift = cv2.SIFT_create()

    kp1, des1 = sift.detectAndCompute(left, None)
    kp2, des2 = sift.detectAndCompute(right, None)

    assert des1 is not None and des2 is not None, \
        "No descriptors found"

    # Feature matching
    bf = cv2.BFMatcher()

    matches = bf.knnMatch(des1, des2, k=2)

    good = []

    for pair in matches:

        if len(pair) < 2:
            continue

        m, n = pair

        if m.distance < 0.75 * n.distance:
            good.append(m)

    print("Good matches:", len(good))

    assert len(good) >= 8, \
        "At least 8 matches are required"

    # Extract matched points
    pts1 = np.float64([
        kp1[m.queryIdx].pt for m in good
    ])

    pts2 = np.float64([
        kp2[m.trainIdx].pt for m in good
    ])

    # Normalized 8-Point Algorithm
    F_manual = estimate_fundamental_matrix(
        pts1,
        pts2
    )

    print("\nManual Fundamental Matrix:")
    print(F_manual)

    # RANSAC outlier rejection
    F_ransac, mask = cv2.findFundamentalMat(
        pts1.astype(np.float32),
        pts2.astype(np.float32),
        cv2.FM_RANSAC,
        1.0,
        0.99
    )

    assert F_ransac is not None and mask is not None, \
        "RANSAC estimation failed"

    pts1_inliers = pts1[mask.ravel() == 1]
    pts2_inliers = pts2[mask.ravel() == 1]

    print("\nInitial matches:", len(pts1))
    print("RANSAC inliers:", len(pts1_inliers))

    assert len(pts1_inliers) >= 8, \
        "Not enough inliers"

    # Fundamental matrix refinement
    F = estimate_fundamental_matrix(
        pts1_inliers,
        pts2_inliers
    )

    print("\nRefined Fundamental Matrix:")
    print(F)

    return {
        "left": left,
        "right": right,
        "keypoints_left": kp1,
        "keypoints_right": kp2,
        "matches": good,
        "points_left": pts1,
        "points_right": pts2,
        "inliers_left": pts1_inliers,
        "inliers_right": pts2_inliers,
        "F_manual": F_manual,
        "F_ransac": F_ransac,
        "F": F
    }
