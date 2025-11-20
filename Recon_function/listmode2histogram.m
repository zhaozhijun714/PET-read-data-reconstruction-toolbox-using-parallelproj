function [coin_id_unique, sino_measured] = listmode2histogram(listmode_data)
for i = 1 : length(listmode_data)
    if listmode_data(i, 1) > listmode_data(i, 2)
       temp = listmode_data(i, 1);
       listmode_data(i, 1) = listmode_data(i, 2);
       listmode_data(i, 2) = temp;
    end
end
clear i
[coin_id_unique, ~, ic] = unique(listmode_data, 'rows', 'sorted');
sino_measured = accumarray(ic, 1);
clear listmode_data ic
end