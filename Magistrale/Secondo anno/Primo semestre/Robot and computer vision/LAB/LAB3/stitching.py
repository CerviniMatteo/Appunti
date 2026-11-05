
import cv2
import numpy as np


def image_stitching(left, right):

    assert left is not None and right is not None, \
        "Invalid input images"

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

    assert len(good) >= 4, \
        "Not enough matches for stitching"

    print("Good matches:", len(good))

    # Extract corresponding points
    pts1 = np.float32([
        kp1[m.queryIdx].pt for m in good
    ])

    pts2 = np.float32([
        kp2[m.trainIdx].pt for m in good
    ])

    # Estimate homography from right to left
    H, mask = cv2.findHomography(
        pts2,
        pts1,
        cv2.RANSAC,
        5.0
    )

    assert H is not None, \
        "Homography estimation failed"

    print("\nStitching Homography:")
    print(H)

    # Compute output canvas
    h1, w1 = left.shape[:2]
    h2, w2 = right.shape[:2]

    corners_left = np.float32([
        [0, 0],
        [w1, 0],
        [w1, h1],
        [0, h1]
    ]).reshape(-1, 1, 2)

    corners_right = np.float32([
        [0, 0],
        [w2, 0],
        [w2, h2],
        [0, h2]
    ]).reshape(-1, 1, 2)

    corners_right_transformed = cv2.perspectiveTransform(
        corners_right,
        H
    )

    all_corners = np.concatenate(
        (corners_left, corners_right_transformed),
        axis=0
    )

    x_min, y_min = np.int32(
        all_corners.min(axis=0).ravel() - 0.5
    )

    x_max, y_max = np.int32(
        all_corners.max(axis=0).ravel() + 0.5
    )

    translation = np.array([
        [1, 0, -x_min],
        [0, 1, -y_min],
        [0, 0, 1]
    ], dtype=np.float64)

    output_size = (
        x_max - x_min,
        y_max - y_min
    )

    # Warp images
    warped_right = cv2.warpPerspective(
        right,
        translation @ H,
        output_size
    )

    warped_left = cv2.warpPerspective(
        left,
        translation,
        output_size
    )

    # Create masks
    mask_left = cv2.warpPerspective(
        np.ones((h1, w1), dtype=np.uint8),
        translation,
        output_size
    ).astype(bool)

    mask_right = cv2.warpPerspective(
        np.ones((h2, w2), dtype=np.uint8),
        translation @ H,
        output_size
    ).astype(bool)

    only_left = mask_left & ~mask_right
    only_right = mask_right & ~mask_left
    overlap = mask_left & mask_right

    # Blend images
    stitched = np.zeros_like(warped_left)

    stitched[only_left] = warped_left[only_left]
    stitched[only_right] = warped_right[only_right]

    stitched[overlap] = (
        (
            warped_left[overlap].astype(np.float32) +
            warped_right[overlap].astype(np.float32)
        ) / 2
    ).astype(np.uint8)

    return stitched
