function sino_fwd = proj_forw_parallelproj(libname, xstart, xend, image_recon, img_origin, voxel_size, sino_init, nlors, img_dim, use_psf, g_dim_x, g_dim_y, g_dim_z, gaussK)
image_size_xy = img_dim(1);
image_size_z = img_dim(3);
if use_psf
    image_recon = computeConvolution(image_recon, g_dim_x, g_dim_y, g_dim_z, image_size_xy, image_size_xy, image_size_z, gaussK);
    image_recon = image_recon(:);
else
    image_recon = image_recon(:);
end
image_recon = reshape(image_recon, [image_size_xy, image_size_xy, image_size_z]);
image_recon = permute(image_recon, [3, 2, 1]);
image_recon = single(image_recon(:));
% sino_init = single(sino_init(:));
sino_init = zeros(size(sino_init), 'single');

[~, ~, ~, ~, ~, sino_fwd, ~] = calllib(libname, 'joseph3d_fwd', xstart, xend, image_recon, img_origin, voxel_size, sino_init, nlors, img_dim);
sino_fwd = single(sino_fwd(:));