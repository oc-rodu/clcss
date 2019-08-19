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
cx=[0.1 1];
lw=1; %linewidth for cLCS, might want to adjust
T2=-7;
dirr='C:\Users\Rodrigo\OneDrive\transit\clcss';      
for monthnum=monthvec
dirr2=[dirr,filesep,'ode45',filesep,num2str(monthnum)];

load([dirr2,filesep,'TOT-',num2str(monthnum),'-',...
    num2str(-T2)])%#ok
lonmin=min(lonx0(:));%#ok
latmin=min(latx0(:));%#ok
lonmax=max(lonx0(:));
latmax=max(latx0(:));
m_proj('lambert','long',[lonmin,lonmax],'lat',[latmax latmin]...
    ,'rectbox','on');
z=log(sqrtlda2TOT/length(Tvec1));
add_colored_squeezelines(dirr2,['cLCS_',num2str(monthnum)]...
    ,z,x0,y0,lonmin,latmin,lw) %,x0,y0,lon0,lat0,varargin
% m_usercoast('GoM_coast_i','patch',0.55*[1 1 1],'edgecolor','black');
m_coast('patch',0.55*[1 1 1],'edgecolor','black');
% m_grid('tickdir','out','yaxisloc','left','xticklabel','','yticklabel','');
m_grid('tickdir','out','yaxisloc','left');
colormap shadden
% colormap bone

caxis(cx)

end
