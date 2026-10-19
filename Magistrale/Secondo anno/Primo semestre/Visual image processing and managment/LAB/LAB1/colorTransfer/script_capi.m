bg = im2double(imread("output/segmented_im1.png"));

figure, imshow(bg);

fg = im2double(imread("capybara.png"));

figure, imshow(fg);

mask = imread("output/mask_final.png");

result = bg + (fg .* (~mask));

figure, imshow(result);