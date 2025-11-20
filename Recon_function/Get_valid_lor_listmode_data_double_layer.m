function valid_lor = Get_valid_lor_listmode_data_double_layer(listmode_crystal_id, ring_num_inner, ring_num_outer, crystal_per_ring_inner, crystal_per_ring_outer, min_crystal_diffenrence, max_ring_difference)
listmode_crystal_id = single(listmode_crystal_id);
listmode_crystal_id = listmode_crystal_id - 1;
crystal_inner = crystal_per_ring_inner * ring_num_inner;
crystal_outer = crystal_per_ring_outer * ring_num_outer;
data_length = length(listmode_crystal_id);
ring1 = double(zeros(data_length, 1));
ring2 = double(zeros(data_length, 1));
crystal1 = double(zeros(data_length, 1));
crystal2 = double(zeros(data_length, 1));
for i = 1 : data_length
    ID1 = crystal_pair(i, 1) - 1;
    if ID1 <= crystal_inner - 1
        ring1(i) = floor(ID1 / crystal_per_ring_inner);
        crystal1(i) = mod(ID1, crystal_per_ring_inner);
    else
        ring1(i) = floor((ID1 - crystal_inner) / crystal_per_ring_outer);
        crystal1(i) = mod((ID1 - crystal_inner), crystal_per_ring_outer);
    end
    ID2 = crystal_pair(i, 2) - 1;
    if ID2 <= crystal_inner - 1
        ring2(i) = floor(ID2 / crystal_per_ring_inner);
        crystal2(i) = mod(ID2, crystal_per_ring_inner);
    else
        ring2(i) = floor((ID2 - crystal_inner) / crystal_per_ring_outer);
        crystal2(i) = mod((ID2 - crystal_inner), crystal_per_ring_outer);
    end
end
crystal_difference = abs(crystal2 - crystal1);
ring_difference = abs(ring2 - ring1);
valid_lor_index = (crystal_difference <= (crystal_per_ring - min_crystal_diffenrence)) & (crystal_difference >= min_crystal_diffenrence) & (ring_difference <= max_ring_difference);
valid_lor = listmode_crystal_id(valid_lor_index, :) + 1;
end