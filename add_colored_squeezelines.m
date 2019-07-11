function add_colored_squeezelines(dirr,z,lon0,lat0,varargin)
% add_colored_squeezelines(dirr,z,lon0,lat0,marker_size)
% using colorline(x, y, z)
% use the minimum longitude and minimum latitude in your domain for lon0, lat0 
% adds squeezelines found in dirr (LCSclean.mat) to current figure
% and plots them colored according to z which should be defined as a
% function of x0 and y0. 
% z is usually cRHO


switch nargin
    case 4
        lw=1;%linewidth=1     
    case 5
        lw=varargin{1};
end


dirr2=pwd;
cd(dirr)

try 
aa=load('LCSclean');
catch
   error('Could not find LCSclean.mat, run cleanLCS.m in this directory first')
end

Nxs0 = length(aa.xs0);
Nys0 = length(aa.ys0);

nnLCS=fieldnames(aa.LCS);

[mm,nn]=size(z);
hold on
ind=1;
for kk = 1:ind:length(nnLCS)/2

 
    xs=aa.LCS.(['xs',num2str(kk)]);
    ys=aa.LCS.(['ys',num2str(kk)]);

    indz=sub2ind([mm,nn],round(ys),round(xs));

    
   xs = interp1((1:Nxs0)', aa.xs0(:), xs(:)); % xs are the indices of x0/xs0 
   ys = interp1((1:Nys0)', aa.ys0(:), ys(:));  % ys are the indices of y0/ys0 

   [xs, ys]=xy2sph(xs*1e3, lon0, ys*1e3, lat0);
   
zs=z(indz);
[x,y]=m_ll2xy(xs,ys); % comment this line if you are not using m_map to plot.
h=colorline(x, y, zs,lw);
uistack(h,'bottom');

end
drawnow
disp('Done adding squeezelines ...')
cd(dirr2)
