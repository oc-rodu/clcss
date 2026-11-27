function [u,v,time,lon,lat,f]=load_clim(dirr,climfile)
% [u,v,time,lon,lat,f]=load_clim(dirr,climfile)   (f = full path of the file loaded)
% Loads the velocity climatology found in dirr: hycom_clim.mat | hycom_clim.nc |
% CIOPS_daily_clim.mat | hycom_clim_EastCoast.nc | CIOPSW_clim.nc | WCOFS_clim_365d.nc (or climfile). Variables water_u/water_v or u/v.
% A 365-slice climatology is linearly resampled to 360 steps (time=1:360).
if nargin<2, climfile=''; end
if ~isempty(climfile)
    cands={climfile};
else
    cands={'hycom_clim.mat','hycom_clim.nc','CIOPS_daily_clim.mat','hycom_clim_EastCoast.nc','CIOPSW_clim.nc','WCOFS_clim_365d.nc'};
end
f='';
for k=1:numel(cands)
    if exist(fullfile(dirr,cands{k}),'file')==2, f=fullfile(dirr,cands{k}); break, end
end
if isempty(f), error('Could not find a climatology file (%s) in %s',strjoin(cands,', '),dirr), end
[~,~,ext]=fileparts(f);
if strcmpi(ext,'.mat')
    load(f,'u','v','time','lon','lat')
else
    names={ncinfo(f).Variables.Name};
    if any(strcmp(names,'water_u')), un='water_u'; vn='water_v'; else, un='u'; vn='v'; end
    u=ncread(f,un); v=ncread(f,vn);
    lon=double(ncread(f,'lon')); lat=double(ncread(f,'lat'));
    time=ncread(f,'time');
end
disp(['Loaded ',f])
[u,nu]=despike(u,5); [v,nv]=despike(v,5); %#ok<ASGLU> corrupt values (e.g. East CIOPS v day 127 has 5.8e32) would give NaN tensors
nt=size(u,3);
if nt==365
    warning('365 time slices: linearly resampling to 360 steps')
    tq=linspace(1,365,360);
    i0=min(floor(tq),364); w=reshape(single(tq-i0),1,1,[]);
    u=resample360(u,i0,w); v=resample360(v,i0,w);
    time=1:360;
elseif nt~=360
    warning('Expected 360 time slices, found %d',nt)
end
end


function y=resample360(x,i0,w)
y=zeros(size(x,1),size(x,2),numel(i0),'like',x);
for k=1:numel(i0)
    y(:,:,k)=(1-w(k))*x(:,:,i0(k))+w(k)*x(:,:,i0(k)+1);
end
end


function [x,nbad]=despike(x,vmax)
% values with |x|>vmax (m/s) are unphysical: replace by the mean of the previous and next day (0 if those are bad too)
bad=abs(x)>vmax; nbad=nnz(bad);
if nbad==0, return, end
days=find(squeeze(any(any(bad,1),2))).';
warning('despike: %d corrupt velocity values on day(s) %s, replaced by neighbouring days',nbad,num2str(days))
for t=days
    r=(x(:,:,max(t-1,1))+x(:,:,min(t+1,size(x,3))))/2;
    r(abs(r)>vmax)=0;
    s=x(:,:,t); b=bad(:,:,t); s(b)=r(b); x(:,:,t)=s;
end
end
