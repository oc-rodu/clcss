function h=add_squeezelines_lonlat...
    (dirr,filename,lon0,lat0,varargin)
% add_squeezelines(dirr,filename,lon0,lat0,linewidth)
% loads LCS in file filename within directory dirr 
% adds squeezelines to current figure plotting them in black
% lon0 and lat0 is just some longitude and latitude value (one number) in your domain
% it is used to transform x y to lon lat. For example, use lon0=min(lonx0(:)); lat0=min(latx0(:)); 
% see also add_colored_squeezelines add_squeezelines add_colored_squeezelines_lonlat
disp('   Begin adding squeezelines ...      =====================')
ttic=tic;

switch nargin
    case 4
        lw=1;%linewidth=1     
    case 5
        lw=varargin{1};
end

if numel(lon0)>1
    lon0=min(lon0(:));
end
if numel(lat0)>1
    lat0=min(lat0(:));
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

ind=1; % use ind>1 if you want to skip plotting some cLCS
% xx=aa.pxt;
% yy=aa.pyt;
for kk = 1:ind:nLCS
%     xs=xx(:,kk);
%     ys=yy(:,kk);
    
    xs=aa.pxt(:,kk);
    ys=aa.pyt(:,kk);


    [xs, ys]=xy2sph(xs*1e3, lon0, ys*1e3, lat0);
    h.(['c',num2str(kk)])=plot(xs, ys,'k','LineWidth',lw);
%     h=plot(xs, ys,'k','LineWidth',lw);
%     uistack(h,'bottom');

end
drawnow
disp('   Done  adding squeezelines ...      =====================')
disp(['   adding squeezelines took ',num2str(toc(ttic)/60),' min'])
cd(dirr2)
