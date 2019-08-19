function add_squeezelines(dirr,filename,lon0,lat0,varargin)
% add_squeezelines(dirr,filename,lon0,lat0,linewidth)
% loads LCS in file filename within directory dirr 
% adds squeezelines to current figure plotting them in black
% lon0 and lat0 is just some longitude and latitude in your domain
% it is used to transform x y to lon lat
% see also add_colored_squeezelines.m
disp('             Begin adding squeezelines ...      =====================')
disp(datestr(now))

switch nargin
    case 4
        lw=1;%linewidth=1     
    case 5
        lw=varargin{1};
end

hold on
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

 
    xs=aa.pxt(:,kk);
    ys=aa.pyt(:,kk);



[xs, ys]=xy2sph(xs*1e3, lon0, ys*1e3, lat0);
   
% zs=z(indz);
[x,y]=m_ll2xy(xs,ys); % comment this line if you are not using m_map to plot.
h=plot(x, y,'k','LineWidth',lw);
uistack(h,'bottom');

end
drawnow
disp('             Done  adding squeezelines ...       ====================')
disp(datestr(now))
cd(dirr2)
