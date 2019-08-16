function add_colored_squeezelines(dirr,filename,z,lon0,lat0,varargin)
% add_colored_squeezelines(dirr,name,z,lon0,lat0,marker_size)
% loads LCS in file filename within directory dirr 
%  adds squeezelines to current figure using colorline(x, y, z)
% and plots them colored according to z which should be defined as a
% function of lon0 and lat0. 
% z is usually cRHO
%


switch nargin
    case 5
        lw=1;%linewidth=1     
    case 6
        lw=varargin{1};
end


dirr2=pwd;
cd(dirr)

try 
aa=load(filename);
catch
   error(['Could not find mat file ',filename,' in ',dirr])
end

nLCS = size(aa.pxt,2);

ind=1;%use ind>1 if you want to skip plotting come cLCS
for kk = 1:ind:nLCS

 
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
