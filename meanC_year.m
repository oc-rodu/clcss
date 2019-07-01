% meanC_year
% computes yearly average of CG tensor, instead of monthly averages 
% which are done in meanC. meanC can be modified to compute monthly and
% yearly averages at the same time but that will have to wait for now
% to load your own velocity, you might need to revise line 25 to read your velocity
% and lines 15--21 and 60--68. Check velocity dimensions in lines 35--36
% to compute squeezelines see compute_squeeze_lines.

disp(['starting meanC_year ' datestr(now)])
clearvars

T2=-7;% -7 is the value for the T described in paper, computation is probably not sensitive to this value.
    
    % choose directory where you would like to save your results, for now it uses pwd  
    if ispc     
    %use following for windows
      dirr=[pwd,'\'];    
    else
      %use following for linux
        dirr=[pwd,'/'];
    end
    
    

load('mean_1994_2015') %load climatological velocity with variables: lon lat u v time 
assert(isvector(lon) & isvector(lat),'lon and lat should be vectors, not arrays')

    if iscolumn(lon) %lon lat must be column vectors
    lon=lon.';
    end
    if iscolumn(lat)
        lat=lat.';
    end
    
    u=permute(u,[2 1 3]); %vel should have dimensions Ny x Nx x Nt; units should be m/s, it will be converted to km/day below.
    v=permute(v,[2 1 3]); %vel should have dimensions Ny x Nx x Nt; units should be m/s, it will be converted to km/day below.


%prepare boundary conditions
numBC=3;
u(1:numBC,:,:)=0;v(1:numBC,:,:)=0; %south
u(end-numBC:end,:,:)=0;v(end-numBC:end,:,:)=0;%north

u(:,1:numBC,:)=0;v(:,1:numBC,:)=0; %west
u(:,end-numBC:end,:)=0;v(:,end-numBC:end,:)=0;%east


lon=double(lon);lat=double(lat); %hycom writes lon lat in single precision, need double.

dt=diff(time);% units should be day
assert(max(abs(diff(dt)))<1e-6,'Error dt is not uniform, please use constant dt')% if time is single precision and dt is uniform, the difference between dts should not be greater than 1e-6, i think --- might need to tweek this
dataperday=1/dt(1);
assert(round(dataperday)==dataperday,'dataperday should be an integer')
ddt=dt(1);

    close all
ticyear=tic;

%add correct ending to directory depending on integration method in compute_C
    if ispc     
    %use following for windows
    dirr2=[dirr,'ode45\fullyear'];
%   dirr2=[dirr,'ode23\fullyear'];
    else
    %use following for linux
    dirr2=[dirr,'ode45/fullyear'];
%   dirr2=[dirr,'ode23/fullyear'];
     end

mkdir(dirr2)

Tvec1=(T2:-2:-360)-1;
lda2TOT=0;
sqrtlda2TOT=0;
ftleTOT=0;
C11TOT=0;
C22TOT=0;
C12TOT=0;
for Tind=1:length(Tvec1)
    T=Tvec1(Tind);
    iniday=abs(T); 
    numdays=abs(T2)*dataperday;
    timeindex=((iniday+T2+ddt)*dataperday:dataperday:(iniday)*dataperday);
    tspan=time(timeindex); 
    disp(['New iniday: ',num2str(iniday),' to ',num2str(min(timeindex))...
        '  = = = = = = = = = = = = = = = = = ='])
    disp(datestr(tspan))
    umonth=u(:,:,timeindex);
    vmonth=v(:,:,timeindex);
 
    iu=isnan(umonth);
    iv=isnan(vmonth);
    umonth(iu)=0;
    umonth(iv)=0;
    vmonth(iu)=0;
    vmonth(iv)=0;
    
    umonth=umonth*86.4; % m/s --> km/day
    vmonth=vmonth*86.4;
    lb2

    ticC=tic;
    [C11,C22,C12,x0,y0]=compute_C(lon,lat,umonth,vmonth,T2,tspan,dirr2);
    disp(['Total time for compute_C was: minutes = ',num2str(toc(ticC)/60)])


% % FTLE, rho, C, lambda2 and their averaging. TOT will be for total sum 
detC = C11.*C22 - C12.^2;
trC = C11 + C22;
C11TOT=C11+C11TOT; 
C22TOT=C22+C22TOT;
C12TOT=C12+C12TOT;
lda2 = real(.5*trC + sqrt(.25*trC.^2 - detC));
ftle=log(lda2)/(2*abs(T2));
lda2TOT=lda2TOT+lda2;
sqrtlda2TOT=sqrtlda2TOT+sqrt(lda2);
ftleTOT=ftle+ftleTOT;


end %ini day loop

lb2
disp(['Finished averaging CG, total time for full YEAR, it was ',num2str(toc(ticyear)/60),' minutes'])
lb2

% comment if you don't want to plot
figure
[lonx0, latx0]=xy2sph(x0*1e3, min(lon), y0*1e3, min(lat));
pcolor(lonx0, latx0, log(lda2TOT/length(Tvec1)))
colormap shadden

note='to get average do e.g. lda2TOT/length(Tvec1)';
%now save data
if ispc
save([dirr2,'\TOT-',num2str(monthnum),'-',num2str(-T2)]...
    ,'lonx0','latx0','lda2TOT','sqrtlda2TOT','Tvec1','T2','ftleTOT','C11TOT','C22TOT','C12TOT','x0','y0')
disp('just saved')
disp([dirr2,'\TOT-',num2str(monthnum),'-',num2str(-T2)])
else
save([dirr2,'/TOT-',num2str(monthnum),'-',num2str(-T2)]...
    ,'lonx0','latx0','lda2TOT','sqrtlda2TOT','Tvec1','T2','ftleTOT','C11TOT','C22TOT','C12TOT','x0','y0')
disp('just saved')
disp([dirr2,'/TOT-',num2str(monthnum),'-',num2str(-T2)])    
end

disp('with variables')
whos('lonx0','latx0','lda2TOT','sqrtlda2TOT','Tvec1','T2','ftleTOT','C11TOT','C22TOT','C12TOT')

lb2
disp(['total time for climatological year was ',num2str(toc(ticyear)/60),' minutes'])
lb2

function lb2
disp('====================================================')
end