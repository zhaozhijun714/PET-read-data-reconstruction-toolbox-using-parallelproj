function image_conv = computeConvolution(image, g_dim_x, g_dim_y, g_dim_z, Nx, Ny, Nz, gaussK)
vec = image(:);
vec = reshape(vec, Nx, Ny, Nz);
gaussK = reshape(gaussK, g_dim_x * 2 + 1, g_dim_y * 2 + 1, g_dim_z * 2 + 1);
vec = padding(vec, [g_dim_x g_dim_y g_dim_z]);
vec = convn(vec, gaussK, 'valid');
vec = vec(:);
image_conv = reshape(vec, Nx, Ny, Nz);
end