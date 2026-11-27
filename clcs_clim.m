function cx = clcs_clim(src,plo,phi,zfloor)
% cx = clcs_clim(src)  returns [clim_min clim_max] for plotting cRHO (and cLCS colored by cRHO).
% Every cLCS plotting routine should call this instead of a fixed color range, so that figures
% look good for any region, model and resolution.
%
%   src     folder of a cLCS run (the one containing CG\; the CG\, CG\fullyear or CG\<month> folder
%           also works), or a numeric array of cRHO values, e.g. clcs_clim(log(sqrtlda2TOT/length(Tvec1)))
%   plo     percentile for the lower limit (default 5)
%   phi     percentile for the upper limit (default 80)
%   zfloor  smallest allowed lower limit (default 0, i.e. none)
%
% cRHO = log(mean principal stretching over the integration time T), so exp(cRHO) is the stretching
% factor. Its distribution depends strongly on resolution: West HyCOM (1/12 deg) has a median near 0.19,
% CIOPS-W near 0.34, so one fixed range cannot suit all products.
%   upper limit: percentile phi of cRHO over ocean cells, rounded up to 0.1 (the strongest 100-phi % saturate)
%   lower limit: percentile plo (small, so that intermediate values stay visible), not below zfloor, rounded to 0.05. Values below it are white in maps and invisible in cLCS plots.
% With a folder, the distribution comes from CG\fullyear\yearly-averaged-CG.mat (months 1,4,7,10 of CG\
% if that file is missing or mostly NaN), so all months and figure types of one product share the same
% limits. Results are cached per folder in the MATLAB session.
if nargin<2 || isempty(plo),    plo=5; end
if nargin<3 || isempty(phi),    phi=80; end
if nargin<4 || isempty(zfloor), zfloor=0; end

persistent cache
if isempty(cache), cache=containers.Map('KeyType','char','ValueType','any'); end

if isnumeric(src)
    z=src(:);
else
    dirr=char(src);
    while ~isempty(dirr) && (dirr(end)=='\' || dirr(end)=='/'), dirr(end)=[]; end
    [p,n]=fileparts(dirr); [pp,nn]=fileparts(p);
    if strcmp(n,'CG')                                  % ...\CG
        dirr=p;
    elseif strcmp(nn,'CG')                             % ...\CG\fullyear or ...\CG\<month>
        dirr=pp;
    end
    fy=fullfile(dirr,'CG','fullyear','yearly-averaged-CG.mat');
    stamp=0; if isfile(fy), d_=dir(fy); stamp=round(d_.datenum*1e3); end   % cache is refreshed when the yearly file changes
    key=sprintf('%s|%g|%g|%g|%d',dirr,plo,phi,zfloor,stamp);
    if isKey(cache,key), cx=cache(key); return, end
    z=[];
    if isfile(fy)
        S=load(fy,'sqrtlda2year','count_year');
        z=log(S.sqrtlda2year(:)/S.count_year);
        z=z(isfinite(z) & abs(z)>1e-6);          % land has cRHO = 0
    end
    if numel(z)<1000
        z=[];
        for m=[1 4 7 10]
            f=fullfile(dirr,'CG',num2str(m),['TOT-',num2str(m),'.mat']);
            if isfile(f)
                S=load(f,'sqrtlda2TOT','Tvec1');
                zz=log(S.sqrtlda2TOT(:)/numel(S.Tvec1));
                z=[z; zz(isfinite(zz) & abs(zz)>1e-6)]; %#ok<AGROW>
            end
        end
    end
end
z=z(isfinite(z) & abs(z)>1e-6);
if numel(z)<1000
    warning('clcs_clim: not enough data to choose limits, using [0.3 1.8]')
    cx=[0.3 1.8]; return
end
z=sort(z);
pct=@(p) z(max(1,min(numel(z),round(p/100*numel(z)))));
lo=round(max(pct(plo),zfloor)*20)/20;
hi=ceil(pct(phi)*10)/10;
if hi<lo+0.3, hi=lo+0.3; end
cx=[lo hi];
if ~isnumeric(src), cache(key)=cx; end
end
