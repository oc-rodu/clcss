% this is an example of how to compute the climatology from 22 years of
% data. CAUTION: it assumes all years have velocity at the same points (lon,lat)
% and on the same days. You might need to interpolate to make this true 
% (e.g. if there are temporal gaps) 
% see also get_hycom_global 
clearvars
datestr(now)

ind=1;

%the following line will need to be modified to match the size of your
%velocity
U=nan(421,348,360,22); % dimensions are lon x lat x time (days of year) x number of years
% I have 22 years of data from 1994 to 2015 
% each year of data has dimensions 421x348x360 yours will probably have
% different size. The last dimension (360) is the number of days in each
% year.
V=U;
lastind=360; %using 360 days for simplicity
% NOTE:
% You might run out of memory by doing the average this way,
% but at least you get the idea of how to compute climatology.
% An alternative way of computing the climatology is to add each velocity
% as you load it, then clear the loaded vel, so you dont have to store all 22 years at the same time.
for yeari=1994:2015 
    disp('================================================')
disp(['Started year = ',num2str(yeari)])
disp(['Loading hycom_global_',num2str(yeari)])
tic
% Assuming velocity for, say, 1994 is saved in a file named hycom_global_1994.mat
% this file contains: lon lat u v
load(['hycom_global_',num2str(yeari)])
toc
disp('Done loading!')

U(:,:,:,ind)=data.water_u(:,:,1:lastind);%U is 4D array data.water_u is 3D array, 
% the fourth dimension of U is the year number, the climatology 
% is computed by averaging over year numbers
V(:,:,:,ind)=data.water_v(:,:,1:lastind);
ind=ind+1;
end
clear u v 
U=single(U); 
V=single(V);
u=nanmean(U,4);% can also use u=mean(U,4,'omitnan');
v=nanmean(V,4);
% clear V
% clear U
time=1:lastind; % one time per day.
% averaging has been completed, you now have a climatology. You can save it as:
save mean_1994_2015 u v lon lat time