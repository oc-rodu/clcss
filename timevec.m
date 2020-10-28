function time=timevec(ncname,ind,numdays,stride)
% time=timevec(ncname)
% reads units from time vector in netcdf file
% named ncname and returns
% time=time+datenum(tt,'yyyy-mm-dd HH:MM:SS');
% in days
% where 'yyyy-mm-dd HH:MM:SS' comes from netcdf units
% is able to catch some exceptions
% will probably need further cases in future
% see also time_vec gimme_datevec
if nargin==1
    
    try
        time1=ncread(ncname,'time');
        tunit=ncreadatt(ncname,'time','units');
    catch %HyCOM GoM sometimes uses MT instead of time
        time1=ncread(ncname,'MT');
        tunit=ncreadatt(ncname,'MT','units');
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
    disp('yyyy-mm-dd worked')
    disp(datestr(time([1 end])))
    catch
    time=double(time1/24)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
    disp('yyyy-mm-dd HH:MM:SS worked')
    disp(datestr(time([1 end])))
    end
    
elseif tday  %units days
    
    try 
    time=double(time1)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
    disp('yyyy-mm-dd HH:MM:SS    worked')
    disp(datestr(time([1 end])))
    catch
    t1=strfind(tt,'T');
    t2=strfind(tt,'Z');
    tt(t1)=' ';
    tt(t2)=' ';
    time=double(time1)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
    disp('yyyy-mm-dd HH:MM:SS    worked')
    disp(datestr(time([1 end])))
    end
    
elseif tsec  %units seconds
    
    try
    time=double(time1/86400)+datenum(tt,'yyyy-mm-dd');
    disp('yyyy-mm-dd worked')
    disp(datestr(time([1 end])))
    catch
    time=double(time1/86400)+datenum(tt,'yyyy-mm-dd HH:MM:SS');
    disp('yyyy-mm-dd HH:MM:SS worked')
    disp(datestr(time([1 end])))
    end
    
end
disp(' ... exiting timvec ...')
end