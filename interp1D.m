function xi=interp1D(t,x,ti)
% xi=interp1D(t,x,ti)
% interpolates a 3D array x along the third dimension only
% t is the coordinate for the third dimension
% assumes that in the time direction either everything is NaN (masked
% points) or nothing is NaN
%
% Example:
% % create an array with 2 days from previous year, 365 days from year of
% % interest and 2 days of next year in the third dimension (2+365+2=369
% % days in third dimension)
% x=rand(100,100,369); 
% t=-1:367;
% % interpolate to 360 values between days 1 and 365
% ti=linspace(1,365,360);
% xi=interp1D(t,x,ti);
% % verify that x and xi are the same on days 1 and 365
% figure
% pcolor(xi(:,:,1)-x(:,:,1+2))% add 2 for added initial two days
% shading flat
% colorbar
% figure
% pcolor(xi(:,:,end)-x(:,:,365+2))% add 2 for added initial two days
% shading flat
% colorbar
ti=ti(:);
t=t(:);
ii=isnan(x);
ii=all(ii,3);%find points that are NaN for all time (3rd dimension), leave other (intermittent) nan alone
ii=ii(:);% collapse 2D to 1D
x2=reshape(x,size(x,1)*size(x,2),size(x,3));% collapse first 2D to 1D
x2(ii,:)=-999;% get rid of nan in land points
x=reshape(x2,size(x,1),size(x,2),size(x,3)); %back to original dimensions of x
clear x2;% get rid of dummy variable

x=permute(x,[3 1 2]);% prepare for interpolation which must happen along 1st dimension

method='makima';% pchip, makima and spline will interpolate NaNs i.e. xi will 
% not contain NaN even if x does
% spline is the more computationally expensive of the three, pchip and
% makima are C1 while spline is C2
xi=interp1(t,x,ti,method,NaN);% extrapolation set to NaN
xi=ipermute(xi,[3 1 2]);%back to original dimensions
xi(xi<-998)=NaN;% set intermittent nans back to nan
end
