function [gaussK, g_dim_x, g_dim_y, g_dim_z] = PSFKernel(voxel_size, FWHM)
if numel(FWHM) == 2
    FWHM(3) = 0;
end
dx = voxel_size(1);
dy = voxel_size(2);
dz = voxel_size(3);
g_pituus_x = ceil(3*(FWHM(1) / (2 * sqrt(2 * log(2)))) / dx);
g_pituus_y = ceil(3*(FWHM(2) / (2 * sqrt(2 * log(2)))) / dy);
g_pituus_z = ceil(3*(FWHM(3) / (2 * sqrt(2 * log(2)))) / dz);
g_x = linspace(-g_pituus_x * dx, g_pituus_x * dx, 2*g_pituus_x + 1)';
g_y = linspace(-g_pituus_y * dy, g_pituus_y * dy, 2*g_pituus_y + 1);
g_z = zeros(1,1,g_pituus_z*2+1);
g_z(1,1,:) = linspace(-g_pituus_z * dz, g_pituus_z * dz, 2*g_pituus_z + 1);
gaussK = gaussianKernel(g_x, g_y, g_z, FWHM(1) / (2 * sqrt(2 * log(2))), FWHM(2) / (2 * sqrt(2 * log(2))), FWHM(3) / (2 * sqrt(2 * log(2))));
g_dim_x = uint32(g_pituus_x);
g_dim_y = uint32(g_pituus_y);
g_dim_z = uint32(g_pituus_z);
end
function gaussK = gaussianKernel(x, y, z, sigma_x, sigma_y, sigma_z)
gaussK = exp(-bsxfun(@plus, bsxfun(@plus, x.^2 / (2*sigma_x^2), y.^2 / (2*sigma_y^2)), z.^2 / (2*sigma_z^2)));
gaussK = gaussK ./  sum(gaussK(:));
end