%plot_annual_cRHO
%plots cRHO for each month as in paper figure.
%uses m_map library by Rich Pawlowicz for plotting
%will need to revise lines 16, 21, 30
clearvars
load mths
load cont50GOM
mths{6}='Jun';
mths{7}='Jul';
figure
monthi=1;
cx=[0.4 1.3];
for month=[1 4 7 10 2 5 8 11 3 6 9 12] %1:12  % [12 3 6 9 1 4 7 10 2 5 8 11];%
    monthnum=num2str(month);
    lb
dirr=['C:\Users\Rodrigo\Documents\Work\GoM\2015ode45\',monthnum,'\']; 
load([dirr,'TOT-',monthnum,'-2015-7.mat'])
disp(dirr)
disp(monthnum)

subplot(3,4,monthi)
m_proj('lambert','long',[-97.6,-81.35],'lat',[18.2 30.5],'rectbox','on'); %full gulf
z=log(sqrtlda2TOT/length(Tvec1));
m_pcolor(lonx0,latx0,z)
shading flat
colormap shadden
caxis(cx)
hold on
% add_squeezelines(dirr,'b',1,0.45) 
m_plot(xc50,yc50,'k','linewidth',1.25)
m_usercoast('GoM_coast_i','patch',0.655*[1 1 1],'edgecolor','none');
if month ==3%2
m_grid('tickdir','out','yaxisloc','left');
else
m_grid('tickdir','out','yticklabels','','xticklabels','');
end
m_text(-90.55,20,mths{month},'fontsize',22.5,'fontweight','bold','color',0*[1 1 1])

drawnow
monthi=monthi+1;
end
packboth2(3,4) %packrows--dd=0.0105;  and packcols--dd=-0.141;
% colorbar_fun
hh=colorbar('hor','Position',...
[0.385 0.0862445414847162 0.431770833333333 0.0164699719993741],...
    'Ticks',[0.2 0.4 0.6 0.8 1 1.2 1.4],...
    'FontWeight','bold',...
    'FontSize',16);
if min(cx) < 0.5
hh.Ticks=0.4:0.1:1.3;
else
hh.Ticks=[ 0.5 0.75 1 1.25 1.5];
hh.TickLabels={ '0.5' '0.75' '1' '1.25' '1.5'};
end
    
hh.TickDirection='in';
hh.TickLength=0.013;
hh.LineWidth=1.75;


