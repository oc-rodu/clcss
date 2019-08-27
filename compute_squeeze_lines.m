function compute_squeeze_lines(monthvec)
% compute_squeeze_lines(monthvec)
% Load averaged C-G, and compute squeezelines
% see also add_colored_squeezelines for plotting

disp(datestr(now))
T2vec=-7;
% choose directory where you would like to save your results, for now it uses pwd  
% dirr1='C:\Users\Rodrigo\OneDrive\transit\clcss';
dirr1=pwd;
dirr=[dirr1,filesep];
    
for monthnum=monthvec%1:12;
disp('===========================================================================')  
disp(['                         Just began new month ',num2str(monthnum) ])
disp('===========================================================================')                          
ticmonth=tic;
%choose one of the two following options:
dirr2=[dirr,'ode45',filesep,num2str(monthnum)];
% dirr2=[dirr,'ode45',filesep,'fullyear'];
    
% dirr2=pwd;
cd(dirr2)
disp('compute_squeeze_lines will be using data in:            ')
disp(dirr2)

for T2=T2vec
load([dirr2,filesep,'TOT-',...
    num2str(monthnum),'-',num2str(-T2)],...
    'C11TOT','C12TOT','C22TOT','x0','y0','Tvec1')

N=length(Tvec1);
C11=C11TOT/N;
C22=C22TOT/N;
C12=C12TOT/N;
ArcLength=1000;
disp([newline,'The length of squeezelines is ',num2str(ArcLength)])
disp('===========================================================================')                          
[pxt,pyt] = squeezeline(C11,C12,C22,x0,y0,[0 ArcLength]);
save(['cLCS_',num2str(monthnum)],'pxt','pyt')
disp(['===========================================================================',newline])  
disp(['Just saved cLCS in',newline,pwd,newline])
disp(['Search for ','cLCS_',num2str(monthnum),'.mat with variables :']) 
whos('pxt','pyt')

end %Tvec loop (usually only T=-7)
disp([newline,'Total time for this month ',num2str(toc(ticmonth)/60),' min.',newline])
disp('===========================================================================')  
cd(dirr1)
end %month loop
