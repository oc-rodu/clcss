function compute_squeeze_lines(monthvec)
% compute_squeeze_lines(monthvec)
% LOAD averaged C-G, and then run tensorlines saving
% results in current directory, next clean results 
% and save them in mat with cleanLCS
% this is the program you want to use to compute squeezelines
% see also add_colored_squeezelines for plotting

disp(datestr(now))


T2vec=-7;
  
% choose directory where you would like to save your results, for now it uses pwd  
if ispc     
%use following for windows
  dirr=[pwd,'\'];    
else
  %use following for linux
    dirr=[pwd,'/'];
end
    
load('mean_1994_2015','time','lon','lat') %load time from climatological velocity 


for monthnum=monthvec%1:12;
disp('===========================================================================================')  
disp(['Just began new month ',num2str(monthnum) ])
ticmonth=tic;
if ispc     
%use following for windows
  dirr2=[dirr,'ode45\',num2str(monthnum)];
else
  %use following for linux
  dirr2=[dirr,'ode45/',num2str(monthnum)];
end
    
% dirr2=[dirr,num2str(yearnum),'ode2\',num2str(monthnum)];
% dirr2=pwd;
cd(dirr2)
disp(dirr2)
for T2=T2vec
    Tvec1=(T2:-2:-30);
    Tvec=Tvec1-((monthnum-1)*30);%same length as Tvec1
    T=Tvec(1);
    iniday=abs(T); 
    ddt=1;dataperday=1;
    timeindex=((iniday+T2+ddt)*dataperday:1:(iniday)*dataperday);
    tspan=time(timeindex); 
    t0=tspan(end);

load([dirr2,'/TOT-',num2str(monthnum),'-',num2str(-T2)],'C11TOT','C12TOT','C22TOT','lonx0','latx0')
[x0, y0]=sph2xy(lonx0, min(lon), latx0, min(lat)); 
x0=x0*1e-3; %[km]
y0=y0*1e-3; %[km]

disp('Finished loading  =============')
disp('move on to ICs now  =============')
squeezelines_ics(C11TOT,C22TOT,C12TOT,x0,y0)
% squeezelines_ics2(C11TOT,C22TOT,C12TOT,x0,y0) %another option for initial conditions
disp('==============================================================')    
disp('And move on to squeezelines now =============')
tenstic=tic;
% modify directory to match where your executable is:
    !cp /cygdrive/c/Users/Rodrigo/OneDrive/transit/clcsgom/tensorline11.exe . 
    !tensorline11.exe
% if using linux perhaps use:
% ! /this/is/my/directory/tensorline11 .

disp(['  it took ',num2str(toc(tenstic)/60),' min. to get squeezelines'])
disp('==============================================================')    

disp('Finally cleanLCS')
cleanLCS(dirr2)
    
disp('ALL RIGHT!!! Everything should be ready. Do ''rm -f curve*'' if you''d like to delete txt files...')

end %Tvec loop (usually only T=-7)
disp(['Total time for this month ',num2str(toc(ticmonth)/60),' min.'])
disp('===========================================================================================')    

end %month loop
