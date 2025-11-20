function coordiante_rotate = Rotate_coordinate(angle, origin_coordinate)
M_PI = 3.141592654;
angle = angle * M_PI / 180;
rotation_mtx(1, 1) = cos(angle);
rotation_mtx(1, 2) = sin(angle);
rotation_mtx(1, 3) = 0;
rotation_mtx(2, 1) = -sin(angle);
rotation_mtx(2, 2) = cos(angle);
rotation_mtx(2, 3) = 0;
rotation_mtx(3, 1) = 0;
rotation_mtx(3, 2) = 0;
rotation_mtx(3, 3) = 1;
coordiante_rotate = rotation_mtx * origin_coordinate;
end