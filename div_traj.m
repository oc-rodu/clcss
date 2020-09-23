function [x,y,t]=div_traj(u,v,xspan,yspan,tspan,X0,Y0,t)
% [x,y,t]=div_traj(u,v,xspan,yspan,tspan,X0,Y0,t)
% (u,v) is the velocity as a function of (xspan,yspan,tspan); 
% (X0,Y0) is a meshgrid of initial conditions
% and t is the time at which the solution is
% outputted for example when using ode45 the 
% solution is evaluated at t: deval(sol2,t)
% returns trajectories (x(t),y(t),t) by integrating 
% (u(xspan,yspan,tspan),v(xspan,yspan,tspan))
% with initial conditions (X0,Y0). 
% 
% lon = 1xNx    lat= 1xNy     u v in km/day  everything double
% example below for how to compute (xpsan,yspan) from (lon,lat):
% [xspan, yspan] = sph2xy(lon, lon(1), lat, lat(1));
% xspan=xspan*1e-3; %[km]
% yspan=yspan*1e-3; %[km]

X0 = X0(:);
Y0 = Y0(:);
xNSWE0 = X0; 
yNSWE0 = Y0; 

% may help speeding up computation - if N = 2^n, n >= 11
% Nseg = ceil((N/(2*256))^2);
% Nseg = ceil((N/(256))^2);

% Nseg=12;
% Nxy0=numel(X0);
nt=length(t);
% xNSWE0 = reshape(xNSWE0, [Nxy0/Nseg Nseg]);
% yNSWE0 = reshape(yNSWE0, [Nxy0/Nseg Nseg]);

% Cauchy-Green tensor
% t0 = datenum(yearnum,monthnum,iniday); %30th of each month in year=yearnum% [d]
% t0=tspan(end);
% T =-27;  % [d]
% t = t0:sign(T)*.1:t0+T; %[t0+T t0]; length(t0+T:t0)
% t = t0:sign(T)*.1:tspan(1); %[t0+T t0]; length(t0+T:t0)
% t=fliplr(tspan); % one daily back in time

disp(['Integration time limits are: ',num2str([t(1) t(end)]),...
    ' total ',num2str(sign(t(2)-t(1))*nt),' days']) 

% tspan =datenum(yearnum,monthnum,1):datenum(yearnum,monthnum,numdays); % 
disp(['Tspan (data) limits are: ',num2str([tspan(1) tspan(end)]),' total ',...
    num2str((sign(tspan(2)-tspan(1)))*length(tspan)),' days'])
% tspan =datenum(yearnum,monthnum,30):sign(T):datenum(yearnum,monthnum,0);

% xNSWE = zeros(Nxy0/Nseg, Nseg,length(t));
% yNSWE = xNSWE;

%Following line are for ode45 or ode23 etc
% options=odeset('RelTol',1e-6,'AbsTol',1e-6);

% for iseg = 1:Nseg
%    xyNSWE0 = [xNSWE0(:,iseg); yNSWE0(:,iseg)];
   xyNSWE0 = [xNSWE0(:); yNSWE0(:)];

%    tic
%          [~, xyNSWE] = ode23(@uv, ...
%             [tini tend], xyNSWE0, ...
%                 options, ...
%            u, v, xspan, yspan, tspan);
       
% %  tic
%    sol2 = ode45(@uv, ...
%             t, xyNSWE0, ...
%                 options, ...
%            u, v, xspan, yspan, tspan);
%        xyNSWE=deval(sol2,t).';
%       %  toc
%        disp(sol.stats)

% % tic
    xyNSWE = ode4(@uv, ...
       t, xyNSWE0, ...
       u, v, xspan, yspan, tspan);
% % toc

% tic
%     xyNSWE = ode5(@uv, ...
%        t, xyNSWE0, ...
%        u, v, xspan, yspan, tspan);
% toc

% disp([num2str(toc/60),' min'])

x = xyNSWE(:,1:end/2).';
y = xyNSWE(:,end/2+1:end).';

%    xNSWE(:,iseg,:) = xyNSWE(:,1:end/2).';
%    yNSWE(:,iseg,:) = xyNSWE(:,end/2+1:end).';
% end

% x = reshape(xNSWE, [Nxy0 nt]);
% y = reshape(yNSWE, [Nxy0 nt]);


%--------------------------------------------------------------------------
function out = uv(t, xyDxy, u, v, xspan, yspan, tspan)

n = length(xyDxy)/2;
out = zeros(2*n,1);

x = xyDxy(1:n);
y = xyDxy(n+1:2*n);

x = interp1(xspan, 1:length(xspan), x); %this is original 
y = interp1(yspan, 1:length(yspan), y); 
t = interp1(tspan, 1:length(tspan), t);


t = repmat(t, [n 1]);

% u = ba_interp3(u, x, y, t, 'cubic');
% v = ba_interp3(v, x, y, t, 'cubic');

u = interp3(u, x, y, t, 'cubic');
v = interp3(v, x, y, t, 'cubic');

out(1:n) = u;
out(n+1:2*n) = v;



