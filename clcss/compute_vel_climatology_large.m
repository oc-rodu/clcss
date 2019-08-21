% compute_vel_climatology_large.m

dirr=('/some/directory/climatology_files/');
files=dir('/some/directory/climatology_files/yearly_hycom_files*');

Au=0;
Av=0;
Nu=0;
Nv=0;

for aa=1:length(files)
    disp(aa)
    tic
load([dirr,files(aa).name])

if size(clim_u,3)>360 % we will be using first 360 days, might want to make sure this is ok
    clim_u=clim_u(:,:,1:360);
    clim_v=clim_v(:,:,1:360);
end
      indu=isnan(clim_u);
      indv=isnan(clim_v);
      
      clim_u(indu)=0; %do nothing (i.e. add zero) when and where there are NaNs
      clim_v(indv)=0;
      
Au=Au+clim_u;
Av=Av+clim_v;

Nu=Nu+~indu; % count the number of elements that are not NaN so I can divide 
% by number of non NaN elements when taking the average
Nv=Nv+~indv;
toc
 clear clim_u clim_v
end

clim_u=Au./Nu; % this is now the average, i.e. the climatology
clim_v=Av./Nv; % land regions will always have zero so by dividing here I am doing
% 0/0 which gives NaN, this means your climatology will have NaN values
% over land

save([dirr,'hycom_climatology'],'clim_u','clim_v')


% now visualize the climatology
 ii=8;
 for kk=1:365
     clf
     Av=clim_v;
     Au=clim_u;
    % pcolor(sqrt(xxv_clim_v(:,:,kk)'.^2+xxv_clim_u(:,:,kk)'.^2))
    % pcolor(xxv_clim_v(:,:,kk)')
    % pcolor(Av(:,:,kk)')
    pcolor(sqrt(Av(:,:,kk)'.^2+Au(:,:,kk)'.^2))
    shading flat
    colorbar 
    caxis([0 1.25])
    hold on
    quiver(1:ii:size(Av,1),1:ii:size(Av,2),...
        Au(1:ii:end,1:ii:end,kk)',Av(1:ii:end,1:ii:end,kk)','k')
    title(kk)
    pause(.15)
  
 end

