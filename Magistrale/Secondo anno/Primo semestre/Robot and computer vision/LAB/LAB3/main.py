import cv2
import numpy as np

from pathlib import Path

from pipeline import stereo_pipeline


# ==================================================
# 1. IMPORT IMAGES
# ==================================================

BASE_DIR = Path(__file__).resolve().parent

left = cv2.imread(
    str(BASE_DIR / "images" / "left" / "1.jpeg")
)

right = cv2.imread(
    str(BASE_DIR / "images" / "right" / "1.jpeg")
)

assert left is not None, "Cannot load left image"
assert right is not None, "Cannot load right image"


# Resize right proportionally to match left height
scale = left.shape[0] / right.shape[0]

right = cv2.resize(
    right,
    None,
    fx=scale,
    fy=scale
)

# Convert BGR to RGB
left_rgb = cv2.cvtColor(
    left,
    cv2.COLOR_BGR2RGB
)

right_rgb = cv2.cvtColor(
    right,
    cv2.COLOR_BGR2RGB
)


# ==================================================
# 2. STEREO PIPELINE
# ==================================================

results = stereo_pipeline(
    left_rgb,
    right_rgb
)

F = results["F"]

kp1 = results["keypoints1"]
kp2 = results["keypoints2"]

matches = results["matches"]
mask = results["inlier_mask"]

pts1_inliers = results["pts1_inliers"]
pts2_inliers = results["pts2_inliers"]


# ==================================================
# 3. SIFT KEYPOINTS
# ==================================================

left_keypoints = cv2.drawKeypoints(
    left_rgb,
    kp1,
    None,
    flags=cv2.DRAW_MATCHES_FLAGS_DRAW_RICH_KEYPOINTS
)

right_keypoints = cv2.drawKeypoints(
    right_rgb,
    kp2,
    None,
    flags=cv2.DRAW_MATCHES_FLAGS_DRAW_RICH_KEYPOINTS
)


# ==================================================
# 4. FEATURE MATCHING
# ==================================================

good_matches_img = cv2.drawMatches(
    left_rgb,
    kp1,
    right_rgb,
    kp2,
    matches,
    None,
    flags=cv2.DrawMatchesFlags_NOT_DRAW_SINGLE_POINTS
)


# ==================================================
# 5. RANSAC INLIERS AND OUTLIERS
# ==================================================

inlier_matches = [
    m for m, valid in zip(matches, mask)
    if valid
]

outlier_matches = [
    m for m, valid in zip(matches, mask)
    if not valid
]


# --------------------------------------------------
# INLIERS
# --------------------------------------------------

inliers_img = cv2.drawMatches(
    left_rgb,
    kp1,
    right_rgb,
    kp2,
    inlier_matches,
    None,
    matchColor=(0, 255, 0),
    flags=cv2.DrawMatchesFlags_NOT_DRAW_SINGLE_POINTS
)


# --------------------------------------------------
# OUTLIERS
# --------------------------------------------------

outliers_img = cv2.drawMatches(
    left_rgb,
    kp1,
    right_rgb,
    kp2,
    outlier_matches,
    None,
    matchColor=(255, 0, 0),
    flags=cv2.DrawMatchesFlags_NOT_DRAW_SINGLE_POINTS
)


# ==================================================
# 6. UNCALIBRATED STEREO RECTIFICATION
# ==================================================

image_size = (
    left.shape[1],
    left.shape[0]
)

retval, H1, H2 = cv2.stereoRectifyUncalibrated(
    pts1_inliers.astype(np.float32),
    pts2_inliers.astype(np.float32),
    F,
    image_size,
    threshold=5.0
)

assert retval, "Stereo rectification failed"

print("\n========== RECTIFICATION ==========")

print("\nLeft homography H1:")
print(H1)

print("\nRight homography H2:")
print(H2)


# ==================================================
# 7. APPLY HOMOGRAPHIES
# ==================================================

left_rect = cv2.warpPerspective(
    left_rgb,
    H1,
    image_size,
    flags=cv2.INTER_LINEAR
)

right_rect = cv2.warpPerspective(
    right_rgb,
    H2,
    image_size,
    flags=cv2.INTER_LINEAR
)


# ==================================================
# 8. RECTIFICATION GUIDELINES
# ==================================================

rectified_pair = np.hstack([
    left_rect,
    right_rect
])

# Copy to avoid modifying original rectified images
rectified_guidelines = rectified_pair.copy()

height = rectified_guidelines.shape[0]
width = left_rect.shape[1]

for y in range(0, height, 50):

    cv2.line(
        rectified_guidelines,
        (0, y),
        (rectified_guidelines.shape[1], y),
        (255, 255, 0),
        1
    )

cv2.line(
    rectified_guidelines,
    (width, 0),
    (width, height),
    (255, 0, 0),
    2
)


# ==================================================
# 9. RECTIFIED IMAGES OVERLAY
# ==================================================

overlay = cv2.addWeighted(
    left_rect,
    0.5,
    right_rect,
    0.5,
    0
)


# ==================================================
# 10. RECTIFICATION ERROR
# ==================================================

pts1_rect = cv2.perspectiveTransform(
    pts1_inliers.astype(np.float32).reshape(-1, 1, 2),
    H1
).reshape(-1, 2)

pts2_rect = cv2.perspectiveTransform(
    pts2_inliers.astype(np.float32).reshape(-1, 1, 2),
    H2
).reshape(-1, 2)

vertical_error = np.abs(
    pts1_rect[:, 1] - pts2_rect[:, 1]
)

mean_error = np.mean(vertical_error)
median_error = np.median(vertical_error)
max_error = np.max(vertical_error)

print("\n========== RECTIFICATION ERROR ==========")

print(f"Mean:   {mean_error:.4f} px")
print(f"Median: {median_error:.4f} px")
print(f"Maximum: {max_error:.4f} px")


# ==================================================
# 11. SUMMARY
# ==================================================

print("\n========== STEREO PIPELINE SUMMARY ==========")

print("Left keypoints:", len(kp1))
print("Right keypoints:", len(kp2))

print("Good matches:", len(matches))

print("RANSAC inliers:", len(inlier_matches))
print("RANSAC outliers:", len(outlier_matches))

print(
    "Inlier ratio:",
    f"{100 * len(inlier_matches) / len(matches):.2f}%"
)

print("\nFundamental Matrix:")
print(F)

print("\nStereo rectification successful:", retval)
