function valid_lor = Get_valid_lor_calculate_sens_double_layer(ring_num_inner, ring_num_outer, crystal_per_ring_inner, crystal_per_ring_outer, min_crystal_diffenrence, max_ring_difference, num_parts, current_part)
crystal_pair = formDetectorIndices_partial(ring_num_inner * crystal_per_ring_inner + ring_num_outer * crystal_per_ring_outer, num_parts, current_part);
crystal_pair = single(crystal_pair - 1);
crystal_inner = crystal_per_ring_inner * ring_num_inner;
data_length = length(crystal_pair);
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
valid_lor_index = (crystal_difference <= (crystal_per_ring_outer - min_crystal_diffenrence)) & (crystal_per_ring_outer >= min_crystal_diffenrence) & (ring_difference <= max_ring_difference);
valid_lor = crystal_pair(valid_lor_index, :) + 1;
end
function L_part = formDetectorIndices_partial(det_per_ring, num_parts, current_part)

total_detectors = sum(1 : det_per_ring) - det_per_ring;
detectors_per_part = ceil(total_detectors / num_parts);
start_idx = (current_part - 1) * detectors_per_part + 1;
end_idx = min(current_part * detectors_per_part, total_detectors);
L_part = zeros(end_idx - start_idx + 1, 2, 'uint32');
current_indices = zeros(floor(detectors_per_part * 1.5), 2, 'uint32');
idx = zeros(det_per_ring, 1);
idx(1) = 1;
for i = 1 : det_per_ring
    idx(i + 1) = idx(i) + det_per_ring - i;
end
clear i
lower_threshold = find(idx <= start_idx);
upper_threshold = find(idx >= end_idx);
start_crystal = lower_threshold(end);
end_crystal = upper_threshold(1);
current_idx = 1;
for i = start_crystal : end_crystal
    current_indices(current_idx : current_idx + det_per_ring - i - 1, :) = [repelem(i, det_per_ring - i)', (i + 1 : det_per_ring)'];
    current_idx = current_idx + det_per_ring - i;
end
L_part(1 : end_idx - start_idx + 1, :) = current_indices((start_idx - idx(start_crystal) + 1) : (start_idx - idx(start_crystal) + detectors_per_part), :);
end


