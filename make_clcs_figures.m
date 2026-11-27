function make_clcs_figures(dirr,monthvec,what,cx,redo)
% make_clcs_figures(dirr,monthvec,what,cx,redo)
%   dirr     : folder with CG\1 ... CG\12 and CG\fullyear
%   monthvec : months for the monthly figures (default 1:12, [] for none)
%   what     : any of 'monthly','yearly','annual' (default all)
%   cx       : color limits for cRHO: [] or 'auto' (default) picks them from the data of this product
%              (see clcs_clim.m), or give numbers, e.g. [0.3 1.8]. Values below cx(1) are white (blank).
%   redo     : true to remake PNGs that already exist (default false)
% Saves PNGs in dirr\Figures: cRHO_month_NN, cLCS_cRHO_month_NN, cRHO_yearly,
% cLCS_cRHO_yearly, annual_cLCS_cRHO_12panels.
% Self-contained plotting (does not use crho, cLCScrho, plot_annual_cLCScRHO):
% figure size follows the domain shape, white background, outer boundary cells
% (zero boundary condition) are masked. Needs m_map, shadden, colorline,
% add_colored_squeezelines. Computes CG\fullyear\cLCS_yearly.mat if missing.
if nargin<2, monthvec=1:12; end
if nargin<3 || isempty(what), what={'monthly','yearly','annual'}; end
if nargin<4 || isempty(cx), cx='auto'; end
if nargin<5, redo=false; end
if ischar(what), what={what}; end
dirr=char(dirr); if dirr(end)==filesep, dirr(end)=[]; end
figdir=fullfile(dirr,'Figures'); if ~exist(figdir,'dir'), mkdir(figdir), end
if ischar(cx) || isstring(cx)
    cx=clcs_clim(dirr);
    fid=fopen(fullfile(figdir,'color_limits.txt'),'w');
    if fid>0, fprintf(fid,'cRHO color limits (auto): %.2f %.2f\n',cx); fclose(fid); end
end
fprintf('make_clcs_figures: cRHO color limits %.2f to %.2f\n',cx)
oldvis=get(0,'DefaultFigureVisible'); set(0,'DefaultFigureVisible','off');
restore=onCleanup(@() set(0,'DefaultFigureVisible',oldvis)); %#ok<NASGU>

if ismember('monthly',what)
    for m=monthvec
        tot=fullfile(dirr,'CG',num2str(m),['TOT-',num2str(m),'.mat']);
        cl =fullfile(dirr,'CG',num2str(m),['cLCS_',num2str(m),'.mat']);
        f1=fullfile(figdir,sprintf('cRHO_month_%02d.png',m));
        f2=fullfile(figdir,sprintf('cLCS_cRHO_month_%02d.png',m));
        if ~isfile(tot)
            fprintf('month %d: no TOT file, skipped\n',m); continue
        end
        if redo || ~isfile(f1), trysave(@() fig_one(dirr,m,'crho',cx),f1,200), end
        if ~isfile(cl)
            fprintf('month %d: no cLCS_%d.mat, cLCS figure skipped\n',m,m)
        elseif redo || ~isfile(f2)
            trysave(@() fig_one(dirr,m,'clcs',cx),f2,200)
        end
    end
end

fy=fullfile(dirr,'CG','fullyear');
if ismember('yearly',what)
    if ~isfile(fullfile(fy,'yearly-averaged-CG.mat'))
        disp('no yearly-averaged-CG.mat, yearly figures skipped')
    else
        if ~isfile(fullfile(fy,'cLCS_yearly.mat')), compute_squeeze_lines_yearly(dirr), end
        f1=fullfile(figdir,'cRHO_yearly.png');
        f2=fullfile(figdir,'cLCS_cRHO_yearly.png');
        if redo || ~isfile(f1), trysave(@() fig_one(dirr,0,'crho',cx),f1,200), end
        if redo || ~isfile(f2), trysave(@() fig_one(dirr,0,'clcs',cx),f2,200), end
    end
end

if ismember('annual',what)
    miss=[];
    for m=1:12
        if ~isfile(fullfile(dirr,'CG',num2str(m),['cLCS_',num2str(m),'.mat'])), miss(end+1)=m; end %#ok<AGROW>
    end
    f=fullfile(figdir,'annual_cLCS_cRHO_12panels.png');
    if ~isempty(miss)
        fprintf('annual 12-panel figure skipped, missing cLCS for months %s\n',mat2str(miss))
    elseif redo || ~isfile(f)
        trysave(@() fig_annual(dirr,cx),f,150,true)
    end
end
end


function trysave(fun,file,dpi,useexport)
if nargin<4, useexport=false; end
fh=[];
try
    fh=fun();
    disp('   saving PNG ...'); drawnow
    if useexport
        exportgraphics(fh,file,'Resolution',dpi,'BackgroundColor','white');
    else
        print(fh,file,'-dpng',['-r',num2str(dpi)]);
    end
    disp(['saved ',file])
catch ME
    warning('make_clcs_figures: failed %s : %s',file,ME.message)
end
if ~isempty(fh) && isgraphics(fh), close(fh), end
end


function D=load_data(dirr,m)
% m=0 is the yearly average
nb=8;   % outer cells masked (zero boundary condition artifact)
if m==0
    d2=fullfile(dirr,'CG','fullyear');
    S=load(fullfile(d2,'yearly-averaged-CG'),'sqrtlda2year','x0','y0','lonx0','latx0','count_year');
    z=log(S.sqrtlda2year/S.count_year);
    D.clfile='cLCS_yearly';
else
    d2=fullfile(dirr,'CG',num2str(m));
    S=load(fullfile(d2,['TOT-',num2str(m)]),'sqrtlda2TOT','x0','y0','lonx0','latx0','Tvec1');
    z=log(S.sqrtlda2TOT/numel(S.Tvec1));
    D.clfile=['cLCS_',num2str(m)];
end
nbS=max(nb,round(0.04*size(z,1)));   % south edge: squeezelines run along the boundary, mask a wider band
z(1:nbS,:)=NaN; z(end-nb+1:end,:)=NaN; z(:,1:nb)=NaN; z(:,end-nb+1:end)=NaN;
D.z=z; D.x0=S.x0; D.y0=S.y0; D.lonx0=S.lonx0; D.latx0=S.latx0; D.d2=d2;
D.lonlim=[min(S.lonx0(:)) max(S.lonx0(:))];
D.latlim=[min(S.latx0(:)) max(S.latx0(:))];
end


function ar=get_ar(lonlim,latlim)
t=figure('Visible','off'); ax=axes(t);
m_proj('lambert','long',lonlim,'lat',latlim,'rectbox','on');
m_grid('tickdir','out');   % m_grid sets the final axis limits
ar=diff(get(ax,'YLim'))/diff(get(ax,'XLim'));
close(t)
end


function t=xt_noedge(lim)
% ticks without the one at the left edge (its label collides with the neighbouring panel)
t=nice_ticks(lim); t(t<=lim(1)+0.02*diff(lim))=[];
end


function t=nice_ticks(lim)
% round tick values (3 to 8 ticks) inside lim
span=diff(lim); st=[0.05 0.1 0.2 0.25 0.5 1 2 5 10 20];
k=find(span./st<=8,1); if isempty(k), k=numel(st); end
t=ceil(lim(1)/st(k))*st(k):st(k):floor(lim(2)/st(k))*st(k);
end


function draw_panel(ax,D,kind,cx,lw)
set(ancestor(ax,'figure'),'CurrentAxes',ax);
m_proj('lambert','long',D.lonlim,'lat',D.latlim,'rectbox','on');
hold(ax,'on')
colormap(ax,shadden)
if strcmp(kind,'crho')
    m_pcolor(D.lonx0,D.latx0,D.z); shading(ax,'flat')
else
    add_colored_squeezelines(D.d2,D.clfile,D.z,D.x0,D.y0,D.lonlim(1),D.latlim(1),lw);
end
m_coast('patch',0.55*[1 1 1],'edgecolor','black');
set(ax,'CLim',cx)
end


function fh=fig_one(dirr,m,kind,cx)
mths={'January','February','March','April','May','June','July','August','September','October','November','December'};
D=load_data(dirr,m);
ar=get_ar(D.lonlim,D.latlim);
S=900; if ar>=1, ph=S; pw=S/ar; else, pw=S; ph=S*ar; end
W=round(pw+110+140); H=round(ph+60+70);
fh=figure('Color','w','InvertHardcopy','off','Units','pixels','Position',[20 20 W H],'PaperPositionMode','auto');
ax=axes(fh,'Units','pixels','Position',[110 60 pw ph]);
draw_panel(ax,D,kind,cx,1.2);
m_grid('tickdir','out','xaxisloc','bottom','yaxisloc','left','FontSize',12,'xtick',nice_ticks(D.lonlim),'ytick',nice_ticks(D.latlim));
set(ax,'Units','pixels','Position',[110 60 pw ph])
cb=colorbar(ax,'Location','eastoutside'); cb.FontSize=12; cb.Label.String='c\rho'; cb.Label.FontSize=14;
set(ax,'Units','pixels','Position',[110 60 pw ph])
set(cb,'Units','pixels','Position',[110+pw+25 60 22 ph])
if m==0, tm='Annual mean'; else, tm=mths{m}; end
if strcmp(kind,'crho'), tk='cRHO'; else, tk='cLCS colored by cRHO'; end
title(ax,[tm,': ',tk],'FontSize',16,'FontWeight','bold')
set(ax,'Units','pixels','Position',[110 60 pw ph])
end


function fh=fig_annual(dirr,cx)
mths={'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'};
D0=load_data(dirr,1);
ar=get_ar(D0.lonlim,D0.latlim);
gap=10; L=80; R=25; T=30; B=150;
ph=340; pw=ph/ar; if pw>420, pw=420; ph=pw*ar; end   % keep figure height near 1200 px (larger figures get clipped by the screen size)
W=round(L+4*pw+3*gap+R); H=round(T+3*ph+2*gap+B);
fh=figure('Color','w','InvertHardcopy','off','Units','pixels','Position',[20 20 W H],'PaperPositionMode','auto');
for r=1:3
    for c=1:4
        m=(c-1)*3+r;
        fprintf('   annual: panel %d of 12\n',m)
        D=load_data(dirr,m);
        pos=[L+(c-1)*(pw+gap), B+(3-r)*(ph+gap), pw, ph];
        ax=axes(fh,'Units','pixels','Position',pos);
        draw_panel(ax,D,'clcs',cx,0.6);
        args={'tickdir','out','xaxisloc','bottom','yaxisloc','left','FontSize',11,'xtick',xt_noedge(D.lonlim),'ytick',nice_ticks(D.latlim)};
        if c>1, args=[args,{'yticklabels',''}]; end %#ok<AGROW>
        if r<3, args=[args,{'xticklabels',''}]; end %#ok<AGROW>
        m_grid(args{:});
        set(ax,'Units','pixels','Position',pos)
        text(ax,0.04,0.04,mths{m},'Units','normalized','FontSize',20,'FontWeight','bold');
        drawnow
    end
end
disp('   annual: panels done, adding colorbar ...')
cax=axes(fh,'Units','pixels','Position',[W*0.3 85 W*0.4 22]);
colormap(cax,shadden)
imagesc(cax,[cx(1) cx(2)],[0 1],linspace(cx(1),cx(2),256))
colormap(cax,shadden)
set(cax,'CLim',cx,'YTick',[],'XTick',nice_ticks(cx),'FontSize',16,'FontWeight','bold','TickDir','out','Box','on','Layer','top')
xlabel(cax,'c\rho','FontSize',18)
end
