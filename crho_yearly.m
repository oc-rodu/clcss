% crho_yearly
cx=[0.4 1.3];% A suggestion is that values of 0.4 are visualized in light green so
% values less than about 0.4 are blanked, this will show crho of about 1.5 and greater
T2=-7;
dirr2=pwd;%will need to adapt this directory
load([dirr2,filesep,'TOT-yearly'],'C11TOT','C12TOT','C22TOT','x0','y0','lonx0','latx0')
lonmin=min(lonx0(:));
latmin=min(latx0(:));
lonmax=max(lonx0(:));
latmax=max(latx0(:));
m_proj('lambert','long',[lonmin,lonmax],'lat',[latmax latmin],'rectbox','on');
z=log(sqrtlda2TOT/length(Tvec1));
m_pcolor(lonx0,latx0,z)
shading flat
% m_usercoast('GoM_coast_i','patch',0.55*[1 1 1],'edgecolor','black');
m_coast('patch',0.55*[1 1 1],'edgecolor','black');
% m_grid('tickdir','out','yaxisloc','left','xticklabel','','yticklabel','');
m_grid('tickdir','out','yaxisloc','left');
colormap shadden
% colormap bone

caxis(cx)