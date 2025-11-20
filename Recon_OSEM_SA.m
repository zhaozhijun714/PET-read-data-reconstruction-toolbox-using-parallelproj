voxel_size = single([0.429, 0.429, 0.46]);
img_dim = int32([128, 128, 180]);
Rsector_rotation_angle = -15;
FWHM = [1, 1, 1];
use_psf = 1;
maxiter = 2;
subsets = 8;
sensitivity_image_path_name = '.\sensitivity_image\sens_animal.bin';
recon_image_path_name = '.\osem_test.bin';
recon_image_path_name_nii = '.\osem_test.nii';
castor_cdf_path_name = '.\data.cdf';
crystal_id_lut_path_name = '.\crystal_lut\crystal_lut_small_animal.mat';
post_gaussian_filter = false;

%%%%% Windows %%%%%
libname = 'parallelproj_c';
tf = libisloaded(libname);
if ~tf
    loadlibrary(libname, 'parallelproj_c.h');
end
%%%%% Windows %%%%%
%%%%% Linux %%%%%
% libname = 'libparallelproj_c';
% tf = libisloaded(libname); 
% if ~tf
%     loadlibrary(libname, 'parallelproj_c.h');
% end
%%%%% Linux %%%%%

load(crystal_id_lut_path_name)
fid = fopen(castor_cdf_path_name, 'rb');
coincidences_id = fread(fid, 'uint32');
data_length = length(coincidences_id);
coincidences_id = reshape(coincidences_id, [3, data_length / 3])';
coincidences_id = coincidences_id(:, 2 : 3) + 1;
fclose(fid);
coor_coincidences_id_1 = crystal_LUT(coincidences_id(:, 1), :);
coor_coincidences_id_2 = crystal_LUT(coincidences_id(:, 2), :);
sino_measured = single(ones(length(coincidences_id), 1));
xstart = coor_coincidences_id_1';
xend = coor_coincidences_id_2';
xstart = Rotate_coordinate(Rsector_rotation_angle, xstart);
xend = Rotate_coordinate(Rsector_rotation_angle, xend);
xstart = xstart(:);
xend = xend(:);
clear fid crystal_LUT coincidences_id coor_coincidences_id_1 coor_coincidences_id_2 data_length
n0 = single(img_dim(1));
n1 = single(img_dim(2));
n2 = single(img_dim(3));
img_origin = single([(-(n0 / 2 - 0.5)) * voxel_size(1), (-(n1 / 2 - 0.5)) * voxel_size(2), (-(n2 / 2 - 0.5)) * voxel_size(3)]);
clear n0 n1 n2
nlors = single(size(xstart, 1) / 3);
[gaussK, g_dim_x, g_dim_y, g_dim_z] = PSFKernel(voxel_size, FWHM);
fid = fopen(sensitivity_image_path_name, 'rb');
sens = single(fread(fid, 'float32'));
fclose(fid);
clear fid;
if use_psf
    sens = reshape(sens, [img_dim(1), img_dim(2), img_dim(3)]);
    sens = computeConvolution(sens, g_dim_x, g_dim_y, g_dim_z, img_dim(1), img_dim(2), img_dim(3), gaussK);
    sens = sens(:);
else
    sens = sens(:);
end
image_recon = single(ones(img_dim));
image_recon = image_recon(:);
for iter = 1 : maxiter
    for iset = 1 : subsets
        disp(['processing iteration: '  num2str(iter) ' subset: ' num2str(iset)]);
        image_recon = OSEM_parallelproj(libname, subsets, iset, image_recon, img_origin, voxel_size, img_dim, sens, xstart, xend, sino_measured, nlors, use_psf, g_dim_x, g_dim_y, g_dim_z, gaussK);
    end
end
image_recon = recon_image_mask(image_recon, img_dim, voxel_size, single(img_dim(1)) * voxel_size(1) * 0.85, single(img_dim(3)) * voxel_size(3) * 0.9);
if post_gaussian_filter
    image_recon = reshape(image_recon, [img_dim(1), img_dim(2), img_dim(3)]);
    image_recon = computeConvolution(image_recon, g_dim_x, g_dim_y, g_dim_z, img_dim(1), img_dim(2), img_dim(3), gaussK);
    image_recon = image_recon(:);
else
    image_recon = reshape(image_recon, [img_dim(1), img_dim(2), img_dim(3)]);
    image_recon = image_recon(:);
end
fid = fopen(recon_image_path_name, 'wb');
fwrite(fid, image_recon, 'float32');
fclose(fid);
clear fid
data = make_nii(reshape(image_recon, img_dim), voxel_size);
save_nii(data, recon_image_path_name_nii);
clear data nii_name