% cLCScrho_yearly
cx=[0.1 1];
lw=1; %linewidth for cLCS might want to adjust
T2=-7;
dirr2=pwd;%may need to adapt this directory

disp('=============================================================')
disp('cLCScrho_yearly using data in:               ')
disp(dirr2)
disp('=============================================================')          

load([dirr2,filesep,'yearly-averaged-CG','-',num2str(-T2)]...
    ,'C11year','C12year','C22year','x0','y0','lonx0','latx0','Tvec1')
lonmin=min(lonx0(:));
latmin=min(latx0(:));
lonmax=max(lonx0(:));
latmax=max(latx0(:));
z=log(sqrtlda2year/length(Tvec1));


% % use following lines if not using m_map ================================
% % colored squeezelines
% add_colored_squeezelines_lonlat(dirr2,'cLCS_yearly'...
%     ,z,x0,y0,lonmin,latmin,lw)
% %========================================================================


% % use following lines if not using m_map ================================
% % black squeezelines
% add_squeezelines_lonlat(dirr2,'cLCS_yearly'...
%     ,lonmin,latmin,lw)
% %========================================================================


% % use following lines if  using m_map ====================================
m_proj('lambert','long',[lonmin,lonmax],'lat',[latmin latmax]... % choose your projection here
    ,'rectbox','on');
add_colored_squeezelines(dirr2,'cLCS_yearly'...
    ,z,x0,y0,lonmin,latmin,lw) %,x0,y0,lon0,lat0,varargin
% m_usercoast('GoM_coast_i','patch',0.55*[1 1 1],'edgecolor','black');
m_coast('patch',0.55*[1 1 1],'edgecolor','black');
% m_grid('tickdir','out','yaxisloc','left','xticklabel','','yticklabel','');
m_grid('tickdir','out','yaxisloc','left');
colorbar
colormap shadden
caxis(cx)
% %========================================================================

disp('=============================================================')          
