function [xstart_temp, xend_temp, nlors_temp, sino_measured_temp] = Get_subset_data(xstart, xend, sino_measured, subsets, iset)
nn = 2 ^ ceil(log2(subsets));
ii = bin2dec(fliplr(dec2bin((0 : (nn - 1)))));
ii = ii(ii < subsets);
subs_start = 1 + ii;
clear nn ii
na = length(sino_measured);
xstart = reshape(xstart, [3, length(xstart) / 3])';
xend = reshape(xend, [3, length(xend) / 3])';
istart = subs_start(iset);
ia = (istart : subsets : na)';
nlors_temp = length(ia);
xstart_temp = xstart(ia, :)';
xstart_temp = xstart_temp(:);
xend_temp = xend(ia, :)';
xend_temp = xend_temp(:);
sino_measured_temp = sino_measured(ia);
end