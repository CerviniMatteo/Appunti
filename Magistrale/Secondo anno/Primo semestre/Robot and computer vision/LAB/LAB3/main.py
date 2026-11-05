import cv2
import matplotlib.pyplot as plt
import pipeline as pl
import stitching as st

left = cv2.imread("images/left/1.jpeg")
right = cv2.imread("images/right/1.jpeg")

# Estimate epipolar geometry
results = pl.stereo_pipeline(left, right)

# Load rectified images
left_rect = cv2.imread("images/left/3.jpeg")
right_rect = cv2.imread("images/right/3.jpeg")

# Stitch rectified images
stitched = st.image_stitching(left_rect, right_rect)

plt.figure(figsize=(16, 8))
plt.imshow(stitched)
plt.title("Rectified Image Stitching")
plt.axis("off")
plt.show()