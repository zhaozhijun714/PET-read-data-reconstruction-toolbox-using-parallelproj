function valid_lor = Get_valid_lor_listmode_data_single_layer(listmode_crystal_id, crystal_per_ring, min_crystal_diffenrence, max_ring_difference)
listmode_crystal_id = single(listmode_crystal_id);
listmode_crystal_id = listmode_crystal_id - 1;
data_length = length(listmode_crystal_id);
ring1 = double(zeros(data_length, 1));
ring2 = double(zeros(data_length, 1));
crystal1 = double(zeros(data_length, 1));
crystal2 = double(zeros(data_length, 1));
phi = double(zeros(data_length, 1));
u = double(zeros(data_length, 1));
for i = 1 : data_length
    ring1(i) = floor(listmode_crystal_id(i, 1) / crystal_per_ring);
    ring2(i) = floor(listmode_crystal_id(i, 2) / crystal_per_ring);
    crystal1(i) = mod(listmode_crystal_id(i, 1), crystal_per_ring);
    crystal2(i) = mod(listmode_crystal_id(i, 2), crystal_per_ring);
    phi(i) = floor((mod((crystal1(i) + crystal2(i) + floor(crystal_per_ring / 2)), crystal_per_ring)) / 2);
    if (((crystal1(i) + crystal2(i)) < (floor(3 * crystal_per_ring / 2 ))) && ((crystal1(i) + crystal2(i)) >= floor(crystal_per_ring / 2 )))
        u(i) = abs(crystal1(i) - crystal2(i)) -  floor(crystal_per_ring / 2) + floor((crystal_per_ring - 1) / 2);
    else
        u(i) = -abs(crystal1(i) - crystal2(i)) +  floor(crystal_per_ring / 2) + floor((crystal_per_ring - 1) / 2);
    end
end
ring_difference = abs(ring2 - ring1);
valid_lor_index = (u < (crystal_per_ring - min_crystal_diffenrence)) & (u > min_crystal_diffenrence) & (ring_difference < max_ring_difference);
valid_lor = listmode_crystal_id(valid_lor_index, :) + 1;
end