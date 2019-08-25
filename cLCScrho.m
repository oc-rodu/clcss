function cLCScrho(monthvec)
% cLCScrho(monthvec)
% this  plots cLCS colores with cRHO
% change directory so dirr matches where you monthly directories are (line 15)
% monthvec is a vector of all months for which you want to plot cLCS
% colored by crho.
% Example:
% for kk=1:12
%     cLCScrho(kk)
% end
% see also crho
cx=[0.2 1];% i suggest  that values of 0.4 are visualized in light green so
% values less than 0.4 are blanked
lw=1; %linewidth for cLCS, might want to adjust
T2=-7;
% 
% choose directory where you would like to save your results, for now it uses pwd  
% dirr='C:\Users\Rodrigo\OneDrive\transit\clcss';
dirr=pwd;

for monthnum=monthvec
dirr2=[dirr,filesep,'ode45',filesep,num2str(monthnum)];
disp('=============================================================')
disp('                   cLCScrho using data in:                   ')
disp(dirr2)
disp('=============================================================')

load([dirr2,filesep,'TOT-',num2str(monthnum),'-',...
    num2str(-T2)])%#ok
lonmin=min(lonx0(:));%#ok
latmin=min(latx0(:));%#ok
lonmax=max(lonx0(:));
latmax=max(latx0(:));
z=log(sqrtlda2TOT/length(Tvec1));

% % use following line if not using m_map ================================
% % colored squeezelines
% add_colored_squeezelines_lonlat(dirr2,['cLCS_',num2str(monthnum)]...
%     ,z,lonmin,latmin,lonmin,latmin,lw)
% ========================================================================


% % use following line if not using m_map ================================
% % black squeezelines
% add_squeezelines_lonlat(dirr2,['cLCS_',num2str(monthnum)]...
%     ,z,lonmin,latmin,lonmin,latmin,lw)
% ========================================================================


% use following lines if  using m_map ====================================
m_proj('lambert','long',[lonmin,lonmax],'lat',[latmin latmax]... % choose your projection here
    ,'rectbox','on');
add_colored_squeezelines(dirr2,['cLCS_',num2str(monthnum)]...
    ,z,x0,y0,lonmin,latmin,lw) %,x0,y0,lon0,lat0,varargin
% m_usercoast('GoM_coast_i','patch',0.55*[1 1 1],'edgecolor','black');
m_coast('patch',0.55*[1 1 1],'edgecolor','black');
% m_grid('tickdir','out','yaxisloc','left','xticklabel','','yticklabel','');
m_grid('tickdir','out','yaxisloc','left');
colorbar
colormap shadden
% colormap bone
caxis(cx)
% ========================================================================



end
