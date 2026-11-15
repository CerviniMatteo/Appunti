
import cv2
import numpy as np
import matplotlib.pyplot as plt

from pathlib import Path
from pipeline import stereo_pipeline


BASE_DIR = Path(__file__).resolve().parent


# ==================================================
# 1. IMPORT IMAGES
# ==================================================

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
left_rgb = cv2.cvtColor(left, cv2.COLOR_BGR2RGB)
right_rgb = cv2.cvtColor(right, cv2.COLOR_BGR2RGB)


# ==================================================
# 2. STEREO PIPELINE
# ==================================================

results = stereo_pipeline(left_rgb, right_rgb)

F = results["F"]

pts1_inliers = results["pts1_inliers"]
pts2_inliers = results["pts2_inliers"]


# ==================================================
# 3. UNCALI​​BRATED STEREO RECTIFICATION
# ==================================================

image_size = (left.shape[1], left.shape[0])

retval, H1, H2 = cv2.stereoRectifyUncalibrated(
    points1=pts1_inliers.astype(np.float32),
    points2=pts2_inliers.astype(np.float32),
    F=F,
    imgSize=image_size,
    threshold=5.0
)

assert retval, "Stereo rectification failed"

print("\nLeft homography H1:")
print(H1)

print("\nRight homography H2:")
print(H2)


# ==================================================
# 4. APPLY RECTIFICATION HOMOGRAPHIES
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
# 5. DISPLAY RECTIFIED IMAGES
# ==================================================

fig, ax = plt.subplots(1, 2, figsize=(16, 7))

ax[0].imshow(left_rect)
ax[0].set_title("Rectified Left")
ax[0].axis("off")

ax[1].imshow(right_rect)
ax[1].set_title("Rectified Right")
ax[1].axis("off")

plt.tight_layout()
plt.show()


# ==================================================
# 6. DISPLAY RECTIFIED IMAGES WITH EPIPOLAR LINES
# ==================================================

rectified_pair = np.hstack([
    left_rect,
    right_rect
])

fig, ax = plt.subplots(figsize=(18, 9))

ax.imshow(rectified_pair)

for y in range(0, image_size[1], 50):

    ax.axhline(
        y,
        color="yellow",
        linestyle="--",
        linewidth=0.8
    )

ax.axvline(
    image_size[0],
    color="red",
    linewidth=1
)

ax.set_title("Uncalibrated Stereo Rectification")
ax.axis("off")

plt.tight_layout()
plt.show()


# ==================================================
# 7. RECTIFICATION ERROR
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

print("\n========== RECTIFICATION ERROR ==========")

print("Mean:", np.mean(vertical_error))
print("Median:", np.median(vertical_error))
print("Maximum:", np.max(vertical_error))
