% compute_squeeze_lines_yearly
% Load yearly-averaged C-G, and compute squeezelines
% see also cLCScrho_yearly for plotting

disp(datestr(now))

T2vec=-7;
% choose directory where you would like to save your results, for now it uses pwd  
dirr1=pwd;
dirr=[dirr1,filesep];
    
disp('===========================================================================')  
disp('                         Just began yearly cLCS ')
disp('===========================================================================')  

ticmonth=tic;
dirr2=[dirr,'ode45',filesep,'fullyear'];
% dirr2=[dirr,'ode2',filesep,'fullyear'];    
cd(dirr2)
disp('compute_squeeze_lines_yearly will be using data in:            ')
disp(dirr2)
disp('===========================================================================')                          



for T2=T2vec
load([dirr2,filesep,'yearly-averaged-CG','-',num2str(-T2)]...
    ,'C11year','C12year','C22year','x0','y0','Tvec1','count_year')

N=count_year;
% N=length(Tvec1);
% assert(N==count_year,'There is a problem, make sure meanC_year was run correctly')
C11=C11TOT/N;
C22=C22TOT/N;
C12=C12TOT/N;
[pxt,pyt] = squeezeline(C11,C12,C22,x0,y0,[0 1000]);

save('cLCS_yearly','pxt','pyt')
disp([newline,'Just saved cLCS in',newline,pwd,newline])
disp(['Search for ','cLCS_yearly.mat with variables :']) 
whos('pxt','pyt')

end %Tvec loop (usually only T=-7)
disp(['Finished, total time for year was ',num2str(toc(ticmonth)/60),' min.'])
disp('===========================================================================')  

