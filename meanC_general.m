% meanC_general
% to load your own velocity, you might need to revise lines see comment in
% meanC and find equivalent lines here.
% to compute squeezelines see compute_squeeze_lines.
%
datestr(now)
clearvars

T2vec=-7;% -7 is the value for the T described in paper, however this variable admits a vector of values for T in case you want to 
% test different values.
monthvec=1:12;% compute cLCSs for these month
    % choose directory where you would like to save your results.  
        %use following for linux
        dirr=[pwd,'/'];
        %use following for windows
%       dirr=[pwd,'\'];

yearvec=2001:2015;% my data spans 2003:2014 so I named my climatology 2015 for ease of reading data.
for yearnum=yearvec
    close all
    ticyear=tic;
    
    %use following for linux
    dirr2=[dirr,num2str(yearnum),'ode45/',num2str(monthnum)];
%   dirr2=[dirr,num2str(yearnum),'ode23/',num2str(monthnum)];

%     %use following for windows
%     dirr2=[dirr,num2str(yearnum),'ode45\',num2str(monthnum)];
% %   dirr2=[dirr,num2str(yearnum),'ode23\',num2str(monthnum)];
 
load(['vel',num2str(yearnum)]) %load velocity with variables: lon lat u v time

    assert(isvector(lon) & isvector(lat),'lon and lat should be vectors')
    if iscolumn(lon) %lon lat must be column vectors
    lon=lon.';
    end

    if iscolumn(lat)
        lat=lat.';
    end
    

    %prepare boundary conditions
u(1:4,:,:)=0;  v(1:4,:,:)=0; 
u(:,1:4,:)=0;  v(:,1:4,:)=0;
u(end-4:end,:,:)=0;  v(end-4:end,:,:)=0;
u(:,end-4:end,:)=0;  v(:,end-4:end,:)=0;


u=permute(u,[2 1 3]); %vel should have dimensions Ny x Nx x Nt; units should be m/s, it will be converted to km/day below.
v=permute(v,[2 1 3]); %vel should have dimensions Ny x Nx x Nt; units should be m/s, it will be converted to km/day below.
lon=double(lon);lat=double(lat); %hycom data writes lon lat in single precision, need double.
dt=diff(time);% units should be day
assert(max(abs(diff(dt)))<1e-6,'Error dt is not uniform, please use constant dt')% if time is single precision and dt is uniform, the difference between dts should not be greater than 1e-6, i think --- might need to tweek this
dataperday=1/dt(1);
assert(round(dataperday)==dataperday,'dataperday should be an integer')
ddt=dt(1);

for monthnum=monthvec%1:12;
    close all
ticmonth=tic;
    %add correct ending to directory depending on integration method in compute_C
    dirr2=[dirr,num2str(yearnum),'ode45\',num2str(monthnum)];
%   dirr2=[dirr,num2str(yearnum),'ode2\',num2str(monthnum)];

mkdir(dirr2)
for T2=T2vec
Tvec1=(T2:-2:-30)-1;
Tvec=Tvec1-((monthnum-1)*30);%same length as Tvec1, note that each month has 30 days.
lda2TOT=0;
sqrtlda2TOT=0;
ftleTOT=0;
C11TOT=0;
C22TOT=0;
C12TOT=0;
for Tind=1:length(Tvec)
    T=Tvec(Tind);
    iniday=abs(T); 
    numdays=abs(T2)*dataperday;
    timeindex=((iniday+T2+ddt)*dataperday:dataperday:(iniday)*dataperday);
    tspan=time(timeindex)'+datenum('1900-12-31','yyyy-mm-dd'); %convert from HyCOM GoM format i.e. days since 1900-12-31. This will need to change
    % see examples for HyCOM Global and from HyCOM GoM from get_any_hycom_data.m
    % Recently time is in hours when it used to be in days so I had to divide
    % by 24 to convert back to days.
    % in this code time variable has been loaded along with velocity
    disp(['New iniday ',num2str(iniday),' -- month ',num2str(monthnum),...
        ' -- year ',num2str(yearnum),' = = = = = = = = = = = = = = = = = ='])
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
disp(['total time for full MONTH with year ',num2str(yearnum),' and month ',num2str(monthnum),' was ',num2str(toc(ticmonth)/60),' minutes'])
lb2

% comment if you don't want to plot
figure
[lonx0, latx0]=xy2sph(x0*1e3, -98, y0*1e3, 18.1);
pcolor(lonx0, latx0, log(lda2TOT/length(Tvec1)))
colormap shadden


%now save data
save([dirr2,'\TOT-',num2str(monthnum),'-',num2str(yearnum),'-',num2str(-T2)]...
    ,'lonx0','latx0','lda2TOT','sqrtlda2TOT','Tvec1','T2','ftleTOT','C11TOT','C22TOT','C12TOT','x0','y0')
disp('just saved')
disp([dirr2,'\TOT-',num2str(monthnum),'-',num2str(yearnum),'-',num2str(-T2)])
disp('with variables')
whos('lonx0','latx0','lda2TOT','sqrtlda2TOT','Tvec1','T2','ftleTOT','C11TOT','C22TOT','C12TOT')
end %T loop
end %month loop
end %year loop
lb2
disp(['total time year ',num2str(yearnum),' and months ',num2str(monthvec),' was ',num2str(toc(ticyear)/60),' minutes'])
lb2

function lb2
disp('================================================')
end