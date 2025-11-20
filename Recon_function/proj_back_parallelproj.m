function Ratio_factor_image = proj_back_parallelproj(libname, xstart, xend, image_recon, img_origin, voxel_size, Ratio_factor_sino, nlors, img_dim, use_psf, g_dim_x, g_dim_y, g_dim_z, gaussK)
image_size_xy = img_dim(1);
image_size_z = img_dim(3);
% image_recon = single(image_recon(:));
image_recon = zeros(size(image_recon(:)), 'single');

Ratio_factor_sino = single(Ratio_factor_sino(:));
[~, ~, Ratio_factor_image, ~, ~, ~, ~] = calllib(libname, 'joseph3d_back', xstart, xend, image_recon, img_origin, voxel_size, Ratio_factor_sino, nlors, img_dim);
Ratio_factor_image = reshape(Ratio_factor_image, [image_size_z, image_size_xy, image_size_xy]);
Ratio_factor_image = permute(Ratio_factor_image, [3, 2, 1]);
Ratio_factor_image = single(Ratio_factor_image(:));
if use_psf
    Ratio_factor_image = computeConvolution(Ratio_factor_image, g_dim_x, g_dim_y, g_dim_z, img_dim(1), img_dim(2), img_dim(3), gaussK);
    Ratio_factor_image = Ratio_factor_image(:);
else
    Ratio_factor_image = Ratio_factor_image(:);
end
