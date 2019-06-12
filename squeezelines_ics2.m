function squeezelines_ics2(C11,C22,C12,x0,y0)
% squeezelines_ics2(C11,C22,C12,x0,y0)
% compute the ICs for squeezelines integration
% ICs are a regular (meshgrid) grid.
% see also squeezelines_ics for ICs chosen from cRHO maxima. 
% lines 33 and 35 might need adjusting for a desired resolution.

% tensorline integration parameters
Nsteps = 5000; % 2500 ok (typically) for long squeezelines 
vscale = .1; % like dt, typically ok, don't change

% domain
% load HyCOM_060710-290610-xy0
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

% % get ICs - within Nxb x Nyb boxes
% Nxb = 25; % boxes in x
% Nyb = 25; % boxes in y
 lda2tmp = lda2;

% save ICs for strainline integration
xx=x0(18:10:1016); % these indices where obtained from visual inspection of 
% pcolor(x0,y0,log(lda2)), caxis([0 5]), colormap shadden, plot(xx,yy,'k.')
yy=y0(9:9:787); % xx=x0(13:10:1016); gives a dx of 17.5 km and  yy=y0(9:9:787); gives a dy of 15.82 adjust to your needs
[xx,yy]=meshgrid(xx,yy);


[xs0,min_diffx]=closest1(x0,xx(:));
[ys0,min_diffy]=closest1(y0,yy(:));
assert(any(min_diffx==0),'values in xx should match values in x0 exacttly') 
assert(any(min_diffy==0),'values in yy should match values in y0 exacttly')


Ncurve = length(xs0); % refined # of curves 

% xs0 = interp1(x0(:), (1:Nx0)', xs0(:));
% ys0 = interp1(y0(:), (1:Ny0)', ys0(:));
xys0 = [xs0(:) ys0(:)];
save -ascii xy0.txt xys0

%save ICs for trajectories
xy0=[xs0(:) ys0(:)];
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

% % plot to see if all is okay
% figure, colormap([flipud(jet); 1 1 1; jet])
% imagesc(1:Nx0, 1:Ny0, log(lda2)), axis xy, hold on, caxis([-15 15])
% quiver(...
%    1:50:Nx0, ...
%    1:50:Ny0, ...
%    -vx(1:50:Ny0,1:50:Nx0), ...
%    -vy(1:50:Ny0,1:50:Nx0), .25, 'Color', [.7 .7 .7])
% quiver(...
%    1:50:Nx0, ...
%    1:50:Ny0, ...
%    +vx(1:50:Ny0,1:50:Nx0), ...
%    +vy(1:50:Ny0,1:50:Nx0), .25, 'Color', [.7 .7 .7])
% plot(xs0, ys0, '.k', 'MarkerS', 10), hold off
% axis image
% drawnow
disp('ICs are ready !!!')
disp(mfilename('fullpath'))
end

function [ind,min_diff]=closest1(array,val)
% [ind,min_diff]=closest1(array,val)
% array is the array within which we need to find the value val.
% val (can be a scalar or a vector) is the value we would like to find exactly  
% matching an element of array, or at least wil find the value in array that is closest to val
% ind is the indice in the array for the element closest to val
% while min_diff = abs(array(ind)-val));% is the distance between
% the value val and the value of the array closest to val.
if ~ismatrix(val)
    error('Vectors or scalars only please (for val)')
end
array=array(:);
m=numel(val); % m=len(k); in python
min_diff=nan(1,m); %not needed in python this is just pre-allocating arrays
ind=min_diff; 
 if m>1
        for ix=1:m
        [min_diff(ix), ind(ix)]=min(abs(array - val(ix)));
        end
 else
     [min_diff,ind] = min(abs(array - val));
 end
end