%%%%%%%%%%%%%%%%%%%%%%% Generate crystal coordinate %%%%%%%%%%%%%%%%%%%%%%
nbLayers = 2;
radius_lyr(1) = 39.22;
radius_lyr(2) = 45.75;
nb_rsectors_lyr(1) = 12;
nb_trans_mod_lyr(1) = 1;
nb_axial_mod_lyr(1) = 4;
nb_trans_submod_lyr(1) = 1;
nb_axial_submod_lyr(1) = 1;
nb_trans_crystal_lyr(1) = 17;
nb_axial_crystal_lyr(1) = 17;
nb_rsectors_lyr(2) = 12;
nb_trans_mod_lyr(2) = 1;
nb_axial_mod_lyr(2) = 4;
nb_trans_submod_lyr(2) = 1;
nb_axial_submod_lyr(2) = 1;
nb_trans_crystal_lyr(2) = 18;
nb_axial_crystal_lyr(2) = 18;
gap_trans_mod_lyr(1) = 0;
gap_axial_mod_lyr(1) = 1.2;
gap_trans_submod_lyr(1) = 0;
gap_axial_submod_lyr(1) = 0;
gap_trans_crystal_lyr(1) = 0.12;
gap_axial_crystal_lyr(1) = 0.12;
gap_trans_mod_lyr(2) = 0;
gap_axial_mod_lyr(2) = 0.2;
gap_trans_submod_lyr(2) = 0;
gap_axial_submod_lyr(2) = 0;
gap_trans_crystal_lyr(2) = 0.12;
gap_axial_crystal_lyr(2) = 0.12;
crystal_size_depth_lyr(1) = 6.5;
crystal_size_trans_lyr(1) = 1;
crystal_size_axial_lyr(1) = 1;
crystal_size_depth_lyr(2) = 9.5;
crystal_size_trans_lyr(2) = 1;
crystal_size_axial_lyr(2) = 1;
mean_depth_of_interaction_lyr(1) = - 1;
mean_depth_of_interaction_lyr(2) = - 1;
DOI_lyr(1) = crystal_size_depth_lyr(1) / 2;
DOI_lyr(2) = crystal_size_depth_lyr(2) / 2;
angular_span = 360;
rsector_first_angle = 0;
nb_rsctr_axial_shift = 1;



rsctr_zshift = zeros(nb_rsctr_axial_shift, 1);
if(nb_rsctr_axial_shift > 1)
    for zs = 1 : nb_rsctr_axial_shift
        rsctr_zshift(zs) = 0;
    end
else
    rsctr_zshift(1) = 0;
end
nb_elts = zeros(nbLayers, 1);
for lyr= 1 : nbLayers
    nb_elts(lyr) = nb_elts(lyr) + nb_rsectors_lyr(lyr) * nb_trans_mod_lyr(lyr) * nb_axial_mod_lyr(lyr)...
        * nb_trans_submod_lyr(lyr) * nb_axial_submod_lyr(lyr)...
        * nb_trans_crystal_lyr(lyr) * nb_axial_crystal_lyr(lyr);
end
nb_cry_cur = 0;
nb_crystals_lyr = zeros(nbLayers, 1);
M_PI = 3.141592654;
crystal_positionX = single(zeros(sum(nb_elts), 1));
crystal_positionY = single(zeros(sum(nb_elts), 1));
crystal_positionZ = single(zeros(sum(nb_elts), 1));
crystal_orientationX = single(zeros(sum(nb_elts), 1));
crystal_orientationY = single(zeros(sum(nb_elts), 1));
crystal_orientationZ = single(zeros(sum(nb_elts), 1));
crystal_number = 1;
cryID = uint32(zeros(sum(nb_elts), 1));
for lyr = 1 : nbLayers
    nb_rsectors = nb_rsectors_lyr(lyr);
    nb_trans_mod = nb_trans_mod_lyr(lyr);
    nb_axial_mod = nb_axial_mod_lyr(lyr);
    nb_trans_submod = nb_trans_submod_lyr(lyr);
    nb_axial_submod = nb_axial_submod_lyr(lyr);
    nb_trans_crystal = nb_trans_crystal_lyr(lyr);
    nb_axial_crystal = nb_axial_crystal_lyr(lyr);
    radius = radius_lyr(lyr);
    gap_trans_mod = gap_trans_mod_lyr(lyr);
    gap_axial_mod = gap_axial_mod_lyr(lyr);
    gap_trans_submod = gap_trans_submod_lyr(lyr);
    gap_axial_submod = gap_axial_submod_lyr(lyr);
    gap_trans_crystal = gap_trans_crystal_lyr(lyr);
    gap_axial_crystal = gap_axial_crystal_lyr(lyr);
    crystal_size_trans = crystal_size_trans_lyr(lyr);
    crystal_size_axial = crystal_size_axial_lyr(lyr);
    crystal_size_depth = DOI_lyr(lyr);
    size_trans_submod = nb_trans_crystal * crystal_size_trans + (nb_trans_crystal - 1) * gap_trans_crystal;
    size_axial_submod = nb_axial_crystal * crystal_size_axial + (nb_axial_crystal - 1) * gap_axial_crystal;
    size_trans_mod = nb_trans_submod * size_trans_submod + (nb_trans_submod - 1) * gap_trans_submod;
    size_axial_mod = nb_axial_submod * size_axial_submod + (nb_axial_submod - 1) * gap_axial_submod;
    nb_mod = nb_axial_mod * nb_trans_mod;
    nb_submod = nb_axial_submod * nb_trans_submod;
    nb_crystal = nb_trans_crystal * nb_axial_crystal;
    nb_cry_in_layer = nb_rsectors * nb_mod * nb_submod * nb_crystal;
    nb_crystals_lyr(lyr) = nb_cry_in_layer;
    number_crystals_in_ring = nb_rsectors * nb_trans_mod * nb_trans_submod * nb_trans_crystal;
    nb_rings = floor(nb_crystals_lyr(lyr) / number_crystals_in_ring);
    crystal_center = zeros(nb_rsectors + 1, nb_mod, nb_submod, nb_crystal, 3);
    angular_span_rad = angular_span * M_PI / 180;
    rsector_first_angle_rad = rsector_first_angle * M_PI / 180;
    rotation_mtx = zeros(nb_rsectors, 3, 3);
    angle = zeros(nb_rsectors, 1);
    for  i = 0 : nb_rsectors - 1
       angle(i + 1) = rsector_first_angle_rad + (i) * angular_span_rad / nb_rsectors; 
       rotation_mtx(i + 1, 1, 1) = cos(angle(i + 1));
       rotation_mtx(i + 1, 2, 1) = sin(angle(i + 1));
       rotation_mtx(i + 1, 3, 1) = 0;
       rotation_mtx(i + 1, 1, 2) = -sin(angle(i + 1));
       rotation_mtx(i + 1, 2, 2) = cos(angle(i + 1));
       rotation_mtx(i + 1, 3, 2) = 0;
       rotation_mtx(i + 1, 1, 3) = 0;
       rotation_mtx(i + 1, 2, 3) = 0;
       rotation_mtx(i + 1, 3, 3) = 1;
    end
    for i = 0 : nb_mod - 1
        y_start_m = (nb_trans_mod * size_trans_mod + (nb_trans_mod - 1) * gap_trans_mod) / 2;
        z_start_m = -(nb_axial_mod * size_axial_mod + (nb_axial_mod - 1) * gap_axial_mod) / 2 ;
        y_start_m = y_start_m - mod(i , nb_trans_mod) *  (size_trans_mod + gap_trans_mod);
        z_start_m = z_start_m + floor((i) / nb_trans_mod) * (size_axial_mod + gap_axial_mod);
        for j = 0 : nb_submod - 1
            y_start_sm = y_start_m;
            z_start_sm = z_start_m;
            y_start_sm = y_start_sm - mod(j , nb_trans_submod) *  (size_trans_submod + gap_trans_submod);
            z_start_sm = z_start_sm + floor((j) / nb_trans_submod) * (size_axial_submod + gap_axial_submod);
            for k = 0 : nb_crystal - 1
                Xcrist = radius + crystal_size_depth;
                Ycrist = y_start_sm - mod(k, nb_trans_crystal) * (crystal_size_trans + gap_trans_crystal) - crystal_size_trans / 2;
                Zcrist = z_start_sm + floor((k) / nb_trans_crystal) * (crystal_size_axial + gap_axial_crystal) + crystal_size_axial / 2;
                crystal_center(1, i + 1, j + 1, k + 1, 1) = Xcrist;
                crystal_center(1, i + 1, j + 1, k + 1, 2) = Ycrist;
                crystal_center(1, i + 1, j + 1, k + 1, 3) = Zcrist;
            end
        end
    end
    for rsa = 0 : nb_rsectors - 1        
        for m = 0 : nb_mod - 1
            for sm = 0 : nb_submod - 1
                for c =0 : nb_crystal - 1
                    cryID(crystal_number) = floor(m / nb_trans_mod) * nb_axial_submod  * nb_axial_crystal * number_crystals_in_ring...
                        + floor(sm / nb_trans_submod) * nb_axial_crystal * number_crystals_in_ring...
                        + floor(c / nb_trans_crystal) * number_crystals_in_ring...
                        + rsa * nb_trans_mod * nb_trans_submod * nb_trans_crystal...
                        + mod(m, nb_trans_mod) * nb_trans_submod * nb_trans_crystal...
                        + mod(sm, nb_trans_submod) * nb_trans_crystal...
                        + mod(c, nb_trans_crystal)...
                        + nb_cry_cur;
                    rotation_mtx_temp = squeeze(rotation_mtx(rsa + 1, :, :))';
                    crystal_center(rsa + 2, m + 1, sm + 1, c + 1, :) = rotation_mtx_temp * squeeze(crystal_center(1, m + 1, sm + 1, c + 1, :));
                    crystal_positionX(cryID(crystal_number) + 1) = crystal_center(rsa + 2, m + 1, sm + 1, c + 1, 1);
                    crystal_positionY(cryID(crystal_number) + 1) = crystal_center(rsa + 2, m + 1, sm + 1, c + 1, 2);
                    crystal_positionZ(cryID(crystal_number) + 1) = crystal_center(rsa + 2, m + 1, sm + 1, c + 1, 3);
                    crystal_positionZ(cryID(crystal_number) + 1) = crystal_positionZ(cryID(crystal_number) + 1) + rsctr_zshift(mod(rsa + 2, nb_rsctr_axial_shift) + 1);
                    crystal_orientationX(cryID(crystal_number) + 1) = rotation_mtx_temp(1, 1);
                    crystal_orientationY(cryID(crystal_number) + 1) = rotation_mtx_temp(2, 1);
                    crystal_orientationZ(cryID(crystal_number) + 1) = 0;
                    crystal_number = crystal_number + 1;
                end
            end
        end
    end    
    nb_cry_cur = nb_cry_cur + nb_crystals_lyr(lyr);
end
clear k c crystal_center crystal_number i j l lyr m rsa rsector_first_angle_rad size_axial_mod size_trans_mod size_trans_submod...
    sm Xcrist y_start_m y_start_sm Ycrist z_start_m z_start_sm Zcrist rotation_mtx nb_rsectors nb_trans_mod nb_axial_mod nb_trans_submod...
    nb_axial_submod nb_trans_crystal nb_axial_crystal radius gap_trans_mod gap_axial_mod gap_trans_submod gap_axial_submod gap_trans_crystal...
    gap_axial_crystal crystal_size_trans crystal_size_axial crystal_size_depth nb_cry_cur nb_cry_in_layer nb_crystal nb_mod nb_submod...
    number_crystals_in_ring orientation_angle size_axial_submod angle angular_span angular_span_rad
figure
scatter3(crystal_positionX, crystal_positionY, crystal_positionZ)
figure
quiver(crystal_positionX, crystal_positionY, crystal_orientationX, crystal_orientationY, 'LineWidth', 2, 'MaxHeadSize', 2, 'Color', 'r');
crystal_LUT = [crystal_positionX, crystal_positionY, crystal_positionZ];
save('.\crystal_lut\crystal_lut_small_animal.mat', 'crystal_LUT')