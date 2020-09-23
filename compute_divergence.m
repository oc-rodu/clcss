%compute_divergence

datestr(now)
clearvars
load('mean2003-2014.mat') %load climatological velocity 

% load('C:\Users\Rodrigo\Documents\Work\GoM\hor_vel_year_2014')

[xspan, yspan] = sph2xy(lon, lon(1), lat, lat(1));


x=double(cumsum(xspan));
y=double(cumsum(yspan))';
u2=permute(u,[2 1 3]);
v2=permute(v,[2 1 3]);

for kk=size(u,3):-1:1
divt(:,:,kk)=divergence(u2(:,:,kk),v2(:,:,kk),x,y);% divergence is Matlab built in
end

save divergence_clim