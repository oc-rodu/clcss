function squeezelines_ics(C11,C22,C12,x0,y0)
% squeezelines_ics(C11,C22,C12,x0,y0)
% compute initial conditions for squeezelines integration
% chooses cRHO maxima for ICs.
% see also squeezelines_ics2 which uses a regular grid of ICs

% disp(datestr(now))
% tensorline integration parameters
Nsteps = 5000; % 2500 ok (typically) for long squeezelines 
vscale = .1; % like dt, typically ok, don't change

% domain
Nx0 = length(x0);
Ny0 = length(y0);


% C-G invariants
detC = C11.*C22 - C12.^2;
trC = C11 + C22;
lda1 = real(.5*trC - sqrt(.25*trC.^2 - detC));
lda2 = real(.5*trC + sqrt(.25*trC.^2 - detC));
xi2x = real(-C12./sqrt((C11 - lda2).^2 + C12.^2));
xi2y = real((C11 - lda2)./sqrt((C11 - lda2).^2 + C12.^2));
xi1x = - xi2y;
xi1y = + xi2x;

% get ICs - within Nxb x Nyb boxes
Nxb = 25; % boxes in x
Nyb = 25; % boxes in y
lda2tmp = lda2;
lda2(isnan(xi2x) | isnan(xi2y)) = NaN; % NaN's on land
[X0, Y0] = meshgrid(x0, y0);
X0 = X0(:);
Y0 = Y0(:);
xblim = linspace(min(x0), max(x0), Nxb+1); % box limits
yblim = linspace(min(y0), max(y0), Nyb+1); % box limits
xs0 = [];
ys0 = [];
for ixb = 1:Nxb
   for iyb = 1:Nyb
      lda2b = lda2;
      Ixb = x0 < xblim(ixb) | x0 > xblim(ixb+1);
      Iyb = y0 < yblim(iyb) | y0 > yblim(iyb+1);
      lda2b(Iyb,:) = NaN;
      lda2b(:,Ixb) = NaN;
      [lda2bIb, Ib] = max(lda2b(:));
      if ~isnan(lda2bIb)
         xs0 = [xs0; X0(Ib)];
         ys0 = [ys0; Y0(Ib)];
      end
   end
end
Ncurve = length(xs0); % refined # of curves - may differ from Nxb*Nyb

% % check what just happened
% pcolor(x0,y0,log(lda2)), caxis([0 5]), colormap shadden
% plot((xs0),(ys0),'k.','MarkerSize',12)


% save ICs for strainline integration
xs0 = interp1(x0(:), (1:Nx0)', xs0(:));% Vq = interp1(X,V,Xq) interpolates to find Vq, the values of the
%     underlying function V=F(X) at the query points Xq. 
%     So the index of x0 is a function of x0 here, and we query the index
%     of the subset xs0 (subset of x0).
ys0 = interp1(y0(:), (1:Ny0)', ys0(:));
xys0 = [xs0(:) ys0(:)];
save -ascii xy0.txt xys0

% check what just happened
% plot(x0(xs0),y0(ys0),'bx')



%save ICs for trajectories
xy0=[xs0 ys0];
save -ascii xy0traj.txt  xy0

% save strain eigenvector field
lda2 = lda2tmp;
v = (lda1 - lda2).^2./(lda1 + lda2).^2;
vx = xi1x.*v;
vy = xi1y.*v;
vx(isnan(vx) | isnan(vy)) = 0; % 0's on land
vy(isnan(vx) | isnan(vy)) = 0; % 0's on land
save -ascii vx.txt vx
save -ascii vy.txt vy

% save parameters for tensorline integration
fid = fopen('tensorline11.incl','w');
fprintf(fid, '%i \n', Nx0);
fprintf(fid, '%i \n', Ny0);
fprintf(fid, '%i \n', Ncurve);
fprintf(fid, '%i \n', Nsteps);
fprintf(fid, '%i \n', 5);
fprintf(fid, '%16.8e \n', 1);
fprintf(fid, '%16.8e \n', vscale);
fclose(fid);

% plot to see if all is okay
figure, colormap([flipud(jet); 1 1 1; jet])
imagesc(1:Nx0, 1:Ny0, log(lda2)), axis xy, hold on, caxis([-15 15])
quiver(...
   1:50:Nx0, ...
   1:50:Ny0, ...
   -vx(1:50:Ny0,1:50:Nx0), ...
   -vy(1:50:Ny0,1:50:Nx0), .25, 'Color', [.7 .7 .7])
quiver(...
   1:50:Nx0, ...
   1:50:Ny0, ...
   +vx(1:50:Ny0,1:50:Nx0), ...
   +vy(1:50:Ny0,1:50:Nx0), .25, 'Color', [.7 .7 .7])
plot(xs0, ys0, '.k', 'MarkerS', 10), %hold off
axis image
title('Initial conditions for squeezeline integration')
drawnow
disp('ICs are ready !!!')
disp(mfilename('fullpath'))
end