function cleanLCS(varargin)
% cleanLCS(dirr)
% in a nutshell eliminates repeated points and interpolates to equidistant points.
% dirr should be a string
%
% loads LCS computed with tensoreline11.exe (curve_XXXX.txt) from directory dirr 
% eliminates repeated points (xs,ys) and saves the tensorlines
% in a mat file in the same directory (dirr). If no directory is specified then
% the current directory is used.
% LCS are also interpolated to equidistant points along
% the LCS. This further reduces the size of LCS by 90% without loss of
% smoothness (check your particular application and modify line 81 if needed)
% if you dont want the interpolation then comment lines
% Interpolation uses function interparc available in file exchange but you can also
% comment interparc and uncomment lines for interpolation just above gives an equivalent result.
% with 606 curves the size of all curve_XXXX.txt reduced from 144Mb to a
% 4.5Mb mat file, with the interpolation the mat file goes from 4.5Mb to 1.6Mb
% 
% EXAMPLES:
% for kk=1:12
% tic
% cleanLCS(['C:\Users\Rodrigo\Documents\Work\GoM\2015ode45\',num2str(kk)])
% toc
% end
%
% yearvec=2003:2014;
% monthvec=7;
% dirr='C:\Users\Rodrigo\Documents\Work\GoM\';
% for yearnum=yearvec
%     for monthnum=monthvec
%     dirr2=[dirr,num2str(yearnum),'ode2\',num2str(monthnum)];
%    cleanLCS(dirr2) 
%     end
% end


datestr(now)

switch nargin
 
    case 1
        dirr=varargin{1};
        dirr2=pwd;
    case 0
        dirr=pwd;    
        dirr2=dirr;
    otherwise
        error('provide no argument or a directory as only argument')
        help cleanLCS%#ok
end

disp('=======================================')
disp('cleanLCS will be working within: ')
disp(dirr)
disp('=======================================')
cd(dirr)

try 
    a=dir('*xy0.mat'); 
    a=a(1).name;
    load(a)%#ok
catch
    try
    cd ..
    a=dir('*xy0.mat'); 
    a=a(1).name;
    load(a)%#ok
    cd(dirr)
    catch
    error('Could not find a file for  *xy0.mat, copy the initial position file saved by compute_C and used by tensorline11.exe to this directory')
    end
end

 xs0 = x0;
 ys0 = y0;
% Nxs0 = length(xs0);
% Nys0 = length(ys0);

load  tensorline11.incl%#ok
Ncurve = tensorline11(3)-1;

count=0;
for icurve = 1:Ncurve
   eval(['load curve_' num2str(icurve,'%.5i\n') '.txt'])
   eval(['xs = curve_' num2str(icurve,'%.5i\n') '(:,1);'])
   eval(['ys = curve_' num2str(icurve,'%.5i\n') '(:,2);'])
   3;
   
   repeated=find(diff(xs)==0 & diff(ys)==0)+1;% add one to get rid of the rest of the repeated 
%    points but not the first one, also consider that when doing diff indices are shifted, adding one solves that.
% Using | instead of & takes care of some spurious stairs but I rather have
% interparc or any interpolation take care of that, instead of eliminating it here.

%get rid of repeated
xs(repeated)=[];%#ok
ys(repeated)=[];%#ok

%get rid of origin
    Izeros =  find(xs == 0 & ys == 0);
    xs(Izeros) = [];%#ok
    ys(Izeros) = [];%#ok


N=length(xs);
  if N>1 % this ignores when all points are repeats i.e. only one point survives, also ignores empty ones
   
% INTERPOLATION SECTION   ========================================   
% NN=round(0.2*N); 
NN=300; %con 250 Javier dice que funciona bien en el sentido de no trabarse.

% % this gives the same result as interparc but it is slighlty slower
% s = cumsum(sqrt([0,diff(xs.')].^2 + [0,diff(ys.')].^2));
% si = linspace(0, max(s), NN);
% xs = interp1(s, xs, si);
% ys = interp1(s, ys, si);

xyi = interparc(NN, xs, ys, 'linear');
xs = xyi(:,1);
ys = xyi(:,2);
% INTERPOLATION SECTION   ========================================
      
        
      
      count=count+1;
      nstr=num2str(count);
      LCS.(['xs',nstr])=xs;
      LCS.(['ys',nstr])=ys;
  end

end


save LCSclean LCS xs0 ys0
disp('  Just saved LCS interpolated to equidistant points along the curve')
disp('  Search for LCSclean.mat the in appropriate directory with variables LCS xs0 ys0')    

lb2
cd(dirr2)
