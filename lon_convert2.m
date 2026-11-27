function lon2=lon_convert2(lon)
% lon1=lon_convert2(lon)
% converts from 0--360 to -180--180 or leaves as is

lon2 = lon;
lon2(lon2 > 180) = lon2(lon2 > 180) - 360;

end