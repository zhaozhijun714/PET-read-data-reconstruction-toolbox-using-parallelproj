function image_recon = OSEM_parallelproj(libname, subsets, iset, image_recon, img_origin, voxel_size, img_dim, sens, xstart, xend, sino_measured, nlors, use_psf, g_dim_x, g_dim_y, g_dim_z, gaussK)
[xstart_temp, xend_temp, nlors_temp, sino_measured_temp] = Get_subset_data(xstart, xend, sino_measured, subsets, iset);
sino_fwd = proj_forw_parallelproj(libname, xstart_temp, xend_temp, image_recon, img_origin, voxel_size, sino_measured_temp, nlors_temp, img_dim, use_psf, g_dim_x, g_dim_y, g_dim_z, gaussK);
Ratio_factor_sino = sino_measured_temp ./ sino_fwd;
Ratio_factor_sino(isnan(Ratio_factor_sino)) = 0;
Ratio_factor_sino(isinf(Ratio_factor_sino)) = 0;
Ratio_factor_image = proj_back_parallelproj(libname, xstart_temp, xend_temp, image_recon, img_origin, voxel_size, Ratio_factor_sino, nlors_temp, img_dim, use_psf, g_dim_x, g_dim_y, g_dim_z, gaussK);
image_recon = image_recon ./ sens ./ subsets .* Ratio_factor_image;
image_recon(isnan(image_recon)) = 0;
image_recon(isinf(image_recon)) = 0;
end