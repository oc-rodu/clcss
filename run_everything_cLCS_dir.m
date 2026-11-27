function run_everything_cLCS_dir(dirr2,monthvec,nwaves,trajmode,dx)
% optional: trajmode ('full' default, or 'half') and dx (movie tracer grid spacing in degrees, default 0.04; use 0.08 if movies run out of memory)
% run_everything_cLCS_dir(dirr2)
% Runs the whole cLCS pipeline for ONE product folder (start one MATLAB per folder to run several at once):
% tensors (meanC_clim; months whose TOT-m.mat exists are skipped and still enter the yearly average),
% monthly and yearly squeezelines, movies, PNG figures (automatic color limits).
% A month that fails is reported and the run continues. Climatology file is found by load_clim.m.
% Example: run_everything_cLCS_dir('D:\data\OceanVelocity\Canada_ECCC\EAST\East_CIOPS_daily')
if nargin<2 || isempty(monthvec), monthvec=1:12; end
if nargin<3 || isempty(nwaves), nwaves=3.5; end
if nargin<4 || isempty(trajmode), trajmode='full'; end
if nargin<5 || isempty(dx), dx=0.04; end
dirr2=char(dirr2); if dirr2(end)~=filesep, dirr2=[dirr2 filesep]; end
tt=tic;
diary([dirr2,'diary_run_everything_cLCS_dir.txt'])
disp(['run_everything_cLCS_dir started ',datestr(now),' in ',dirr2])
meanC_clim(monthvec,dirr2)
for mm=monthvec
    try
        compute_squeeze_lines(mm,dirr2)
    catch ME
        warning('compute_squeeze_lines failed for month %d: %s',mm,ME.message)
    end
end
compute_squeeze_lines_yearly(dirr2)
make_clcs_figures(dirr2,1:12,[],[],true)   % [] = automatic color limits; figures before movies (minutes vs hours)
try
    cLCS_vis_clim(dirr2,nwaves,monthvec,trajmode,dx)
catch ME
    warning('cLCS_vis_clim failed (%s), retrying month by month',ME.message)
    for mm=monthvec
        try
            cLCS_vis_clim(dirr2,nwaves,mm,trajmode,dx)
        catch ME2
            warning('cLCS_vis_clim failed for month %d: %s',mm,ME2.message)
        end
    end
end
disp(['========================================================================',newline])
disp(['     done with ',dirr2,'  total time ',num2str(toc(tt)/60),' minutes'])
disp(['========================================================================',newline])
diary off
end
