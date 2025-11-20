image_size_xy = 128;
image_size_z = 180;
voxel_size = single([0.429, 0.429, 0.46]);

crystal_number_all = 29424;
% Attention:  num_parts must be exact devision by total_detectors !!!!!
% total_detectors can be calculated by total_detectors = sum(1 : detector_num) - detector_num;
num_parts = 12;
ring_num_inner = 68; 
ring_num_outer = 72;
crystal_per_ring_inner = 204;
crystal_per_ring_outer = 216;
min_crystal_diffenrence = 40;
max_ring_difference = ring_num_outer - 1;
Rsector_rotation_angle = -15;
calculate_sens_name_bin = '.\sensitivity_image\sens_animal.bin';
calculate_sens_name_nii = '.\sensitivity_image\sens_animal.nii';
crtstal_lut_name_path = '.\crystal_lut\crystal_lut_small_animal.mat';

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

sens_all = single(zeros(prod([image_size_xy, image_size_xy, image_size_z]), 1));
for i_part = 1 : num_parts
    disp(['Calculate all possible lor_part' num2str(i_part)])
    tic
    sino_id = Get_valid_lor_calculate_sens_double_layer(ring_num_inner, ring_num_outer, crystal_per_ring_inner, crystal_per_ring_outer, min_crystal_diffenrence, max_ring_difference, num_parts, i_part);
    toc
    load(crtstal_lut_name_path)
    coor_sinoid1 = crystal_LUT(sino_id(:, 1), :);
    coor_sinoid2 = crystal_LUT(sino_id(:, 2), :);
    xstart = coor_sinoid1';
    xend = coor_sinoid2';
    xstart = Rotate_coordinate(Rsector_rotation_angle, xstart);
    xend = Rotate_coordinate(Rsector_rotation_angle, xend);
    xstart = xstart(:);
    xend = xend(:);
    clear coor_sinoid1 coor_sinoid2
    img_dim = int32([image_size_xy, image_size_xy, image_size_z]);
    n0 = single(img_dim(1));
    n1 = single(img_dim(2));
    n2 = single(img_dim(3));
    img_origin = single([(-(n0 / 2 - 0.5)) * voxel_size(1), (-(n1 / 2 - 0.5)) * voxel_size(2), (-(n2 / 2 - 0.5)) * voxel_size(3)]);
    clear n0 n1 n2
    nlors = single(size(xstart, 1) / 3);
    sino_init = single(ones((size(xstart, 1)) / 3, 1));
    % image_init = single(ones(img_dim));
    image_init = single(zeros(img_dim));
    image_init = image_init(:);
    disp(['Calculate sens_part' num2str(i_part)])
    tic
    sens = proj_back_parallelproj(libname, xstart, xend, image_init, img_origin, voxel_size, sino_init, nlors, img_dim, 0, [], [], [], []);
    toc
    clear sino_init xstart xend image_init
    sens_all = sens_all + sens;
    disp(['The ' num2str(i_part) ' part is over.' ])
    clear sens
end
data = make_nii(reshape(sens_all, img_dim), voxel_size);
save_nii(data, calculate_sens_name_nii);
clear data
fid = fopen(calculate_sens_name_bin, 'wb');
fwrite(fid, sens_all, 'float32');
fclose(fid);
clear fid