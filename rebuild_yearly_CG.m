function rebuild_yearly_CG(dirr,monthvec)
% rebuild_yearly_CG(dirr,monthvec)  (default monthvec=1:12)
% Recreates CG\fullyear\yearly-averaged-CG.mat from the monthly CG\m\TOT-m.mat files.
% Use it when the yearly file was overwritten by a run that did not include all months
% (e.g. West HyCOM: it holds only May). The old file is kept as yearly-averaged-CG_previous.mat.
% Afterwards run compute_squeeze_lines_yearly(dirr) to refresh cLCS_yearly.mat.
if nargin<2, monthvec=1:12; end
dirr=char(dirr); if dirr(end)~=filesep, dirr=[dirr filesep]; end
lda2year=0; sqrtlda2year=0; ftleyear=0; C11year=0; C22year=0; C12year=0; count_year=0;
used=[];
for m=monthvec
    f=[dirr,'CG',filesep,num2str(m),filesep,'TOT-',num2str(m),'.mat'];
    if ~isfile(f)
        warning('no %s, month %d not included',f,m); continue
    end
    S=load(f,'lonx0','latx0','x0','y0','T2','lda2TOT','sqrtlda2TOT','ftleTOT','C11TOT','C22TOT','C12TOT','Tvec1');
    lonx0=S.lonx0; latx0=S.latx0; x0=S.x0; y0=S.y0; T2=S.T2; %#ok<NASGU>
    lda2year=lda2year+S.lda2TOT;
    sqrtlda2year=sqrtlda2year+S.sqrtlda2TOT;
    ftleyear=ftleyear+S.ftleTOT;
    C11year=C11year+S.C11TOT;
    C22year=C22year+S.C22TOT;
    C12year=C12year+S.C12TOT;
    count_year=count_year+numel(S.Tvec1);
    used(end+1)=m; %#ok<AGROW>
end
monthvec=used; %#ok<NASGU>
note{1}='to get average do e.g. sqrtlda2year/count_year'; %#ok<NASGU>
note{2}=['rebuilt by rebuild_yearly_CG from monthly TOT files on ',datestr(now)]; %#ok<NASGU>
dirr2=[dirr,'CG',filesep,'fullyear'];
if ~exist(dirr2,'dir'), mkdir(dirr2), end
ff=[dirr2,filesep,'yearly-averaged-CG.mat'];
prev=[dirr2,filesep,'yearly-averaged-CG_previous.mat'];
if isfile(ff) && ~isfile(prev), copyfile(ff,prev), end
save(ff,'lonx0','latx0','lda2year','sqrtlda2year','T2','ftleyear','C11year', ...
    'C22year','C12year','x0','y0','note','monthvec','count_year','-v7.3')
disp(['saved ',ff,'   months used: ',num2str(monthvec),'   count_year = ',num2str(count_year)])
end
