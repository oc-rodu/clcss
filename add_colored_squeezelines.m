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
load LCSclean%#ok6t
catch
   error('Could not find LCSclean.mat, run cleanLCS.m in this directory first')
end

Nxs0 = length(xs0);%#ok loaded xs0 from LCSclean
Nys0 = length(ys0);%#ok

nnLCS=fieldnames(LCS);

[mm,nn]=size(z);
hold on
ind=1;
for kk = 1:ind:length(nnLCS)/2

 
    xs=LCS.(['xs',num2str(kk)]);
    ys=LCS.(['ys',num2str(kk)]);

    indz=sub2ind([mm,nn],round(ys),round(xs));

    
   xs = interp1((1:Nxs0)', xs0(:), xs(:)); % xs are the indices of x0/xs0 
   ys = interp1((1:Nys0)', ys0(:), ys(:));  % ys are the indices of y0/ys0 

   [xs, ys]=xy2sph(xs*1e3, lon0, ys*1e3, lat0);
   
zs=z(indz);
[x,y]=m_ll2xy(xs,ys);
h=colorline(x, y, zs,lw);
uistack(h,'bottom');

end
drawnow
disp('Done adding squeezelines ...')
cd(dirr2)
