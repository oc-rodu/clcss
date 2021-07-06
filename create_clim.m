% create_clim cretes velocity climatology from yearly netcdf files
% modify name of u and v variables in lines  44,45
% modify climatology name in line 90, see also lines 83,84
%
clearvars
ttt=tic;
dirr='C:\Users\Rodrigo\OneDrive\transit\work\forecast'; % change to your directory =======================================

disp('====================================')
disp('     ==========================     ')
warning('This code assumnes all files have the same lon and lat vectors')
warning('This code expects one netcdf per year')
warning('This code assumes vel has 3 dimenions and time is the third dimension; if necessary, use permute.')
disp('     ==========================     ')
disp('====================================')

d=dir('*.nc');% only your velocity files should be the netcdf files in dirr =====================================
tot=length(d);
disp(' ')
disp('====================================')
disp(['Processing ',num2str(tot),' netcdf files spanning:'])
disp(d(1).name)
disp(' . . .')
disp(d(end).name)
disp('====================================')
disp(' ')



ut=0;
vt=0;
uy2=0;
vy2=0;
count=0;
c2=0;
cnote=1;


note1{cnote}='each year is interpolated to time=1:360 spanning 01-Jan-yyyy 12:00:00 to 31-Dec-yyyy 00:00:00, unless otherwise noted';
for kk=1:tot
    disp(kk)
   count=count+1;
   file=d(kk).name;
   u=squeeze(ncread(file,'water_u'));% change if your variable names are different =======================================
   v=squeeze(ncread(file,'water_v'));% change if your variable names are different =======================================
   t=timevec(file);
   a=datestr(t(1));
   b=datestr(t(end));
   yy=a(8:11); %select the year indices here
   c2=c2+length(t);
%    datestr(t([1 end]))
  
   ti=gimme_datevec(['01-Jan-',yy,' 12:00:00'],['31-Dec-',yy,' 00:00:00'],360);
   
   if ti(end)>t(end)+2*eps(t(end)) %avoid nan when missing value at end
   cnote=cnote+1;
   ti=gimme_datevec(['01-Jan-',yy,' 12:00:00'],datestr(t(end)),360);
   nn=['year ',yy,' had to change end point of ti to ',datestr(t(end)),'; consider loading next year and interpolating to get rid of missing values at the end of current year'];
   note1{cnote}=nn;
   disp(nn)
   disp('================')
   end
   
   if ti(1)>t(1)+2*eps(ti(1)) %avoid nan when missing value at beggining
   cnote=cnote+1;
   ti=gimme_datevec(datestr(t(1)),['31-Dec-',yy,' 00:00:00'],360);
   nn=['year ',yy,' had to change initial point of ti to ',datestr(t(1)),'; consider loading previous year and interpolating to get rid of missing values at beginning of current year'];
   note1{cnote}=nn;
   disp(nn)
   disp('================')
   end
   ui=interp1D(t,u,ti);
   vi=interp1D(t,v,ti);

   ut=ut+ui;
   vt=vt+vi;
    
end

u=ut./count;
v=vt./count;
time=1:360;
lon=double(ncread(file,'lon')); % change if your variable names are different =======================================
lat=double(ncread(file,'lat')); % change if your variable names are different =======================================
note{1}={['Climatology created with ',mfilename('fullpath'),'.m']; ['from data in ',dirr];['on ',datestr(now)]};
note{2}=note1;
files={ d(:).name}';
note{3}=['Files processed are:'; files];

nname='hycom_clim'; % modify climatology name here ==============================
save([dirr,filesep,nname],'u','v','time','lat','lon','note')
disp(' ')

disp('===========================================')
disp([nname,'.mat, data saved in:']) 
disp(dirr)
whos('u','v','time','lat','lon','note')
disp(' ')
disp(['it took me ',num2str(toc(ttt)/60), ' minutes'])
disp('===========================================')
disp(' ')
disp(note{1})
disp(note{2})
disp(note{3})
disp('===========================================')


function xData=gimme_datevec(Start,End,npoints)
% xData=gimme_datevec(Start,End,npoints)
startDate = datenum(Start);
endDate = datenum(End);
xData = linspace(startDate,endDate,npoints);
end

function xi=interp1D(t,x,ti)
% xi=interp1D(t,x,ti)
% interpolates a 3D array x along the third dimension only
% t is the coordinate for the third dimension
% assumes that in the time direction either everything is NaN (masked
% points) or nothing is NaN
%

ti=ti(:);
t=t(:);
ii=isnan(x);
x(ii)=-999;%ignore land points where values are NaN at each time, missing times will be interpolated
x=permute(x,[3 1 2]);

method='makima';% pchip, makima and spline will interpolate NaNs i.e. xi will not contain NaN even if x does
% spline is the more computationally expensive of the three, pchip and
% makima are C1 while spline is C2
% all three have continuous derivatives
xi=interp1(t,x,ti,method,NaN);% extrapolation set to NaN
xi=ipermute(xi,[3 1 2]);
xi(xi<-998)=NaN;% return land to NaN
end

function time=timevec(ncname,ind,numdays,stride)
% time=timevec(ncname,ind,num,stride)
% time=timevec(ncname)
% units days
% reads units from time vector in netcdf file
% named ncname and returns
% time=time+datenum(tt,'yyyy-mm-dd HH:MM:SS');
% in days
% where 'yyyy-mm-dd HH:MM:SS' comes from netcdf units (netcdf metadata)
% if time=timevec(ncname,ind,num,stride) is used
% ind is the index where to start
% num is the number of data points after ind you want
% stride is the step, e.g. use stride=2 to load every other data point
% between ind and ind+num
% This code is able to catch some exceptions
% but will probably need further cases in future
% if it can't catch metadata correctly
% see also time_vec gimme_datevec


% disp(' ... started timvec ...')
if nargin==1
    
    try
        time1=ncread(ncname,'time');
        tunit=ncreadatt(ncname,'time','units');
    catch %HyCOM GoM sometimes uses MT instead of time
        try
        time1=ncread(ncname,'MT');
        tunit=ncreadatt(ncname,'MT','units');
        catch
        
        time1=ncread(ncname,'ocean_time');
        tunit=ncreadatt(ncname,'ocean_time','units'); 
        
                   
        end
    end
    
elseif nargin>1
    
    try
        time1=ncread(ncname,'time',ind,numdays,stride);
        tunit=ncreadatt(ncname,'time','units');
    catch %HyCOM GoM sometimes uses MT instead of time
        time1=ncread(ncname,'MT',ind,numdays,stride);
        tunit=ncreadatt(ncname,'MT','units');
    end
end


thour=strfind(tunit,'hours');% hours
tday=strfind(tunit,'days');% days
tsec=strfind(tunit,'seconds');% seconds


tind1=strfind(tunit,'20');% since 2000
if isempty(tind1)
   tind1=strfind(tunit,'19');% before 2000s (1900s)
end

tt=tunit(tind1:end);

if thour %units hours
    
    try
    time=double(time1/24)+datenum(tt,'yyyy-mm-dd');
%     disp('yyyy-mm-dd worked')
%     disp(datestr(time([1 end])))
    catch
    time=double(time1/24)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
%     disp('yyyy-mm-dd HH:MM:SS worked')
%     disp(datestr(time([1 end])))
    end
    
elseif tday  %units days
    
    try 
    time=double(time1)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
%     disp('yyyy-mm-dd HH:MM:SS    worked')
%     disp(datestr(time([1 end])))
    catch
    t1=strfind(tt,'T');
    t2=strfind(tt,'Z');
    tt(t1)=' ';
    tt(t2)=' ';
    time=double(time1)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
%     disp('yyyy-mm-dd HH:MM:SS    worked')
%     disp(datestr(time([1 end])))
    end
    
elseif tsec  %units seconds
    
    try
    time=double(time1/86400)+datenum(tt,'yyyy-mm-dd');
%     disp('yyyy-mm-dd worked')
%     disp(datestr(time([1 end])))
    catch
    time=double(time1/86400)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
%     disp('yyyy-mm-dd HH:MM:SS worked')
%     disp(datestr(time([1 end])))
    end
    
end
disp(datestr(time([1 end])))
% disp(' ... exiting timvec ...')
end