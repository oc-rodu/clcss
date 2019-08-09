 **Intro.**

This repository includes code to compute climatological Lagrangian Coherent Structures as described in https://www.nature.com/articles/s41598-018-23121-y   
(paper is open access).

If you intend to use this code, please email Rodrigo Duran  duranr.netl at gmail.com to notify. Use same email if you have questions or comments. 

For the most recent updates please check for commits at https://bitbucket.org/rodu/clcss/src/master/


**Downloading velocity data from HyCOM**    

The code in get_any_hycom_data.m will download data from HyCOM GoM or HyCOM Global.
Use get_hycom_global.m to see an example and to download 22 years of HyCOM Global reanalysis
Just choose your region by setting model_bbox=[minLon maxLon minLat maxLat];
Once you have the 22 years of data, you still need to create the climatology, might add that soon.    

Some users have reported problems using the Matlab code provided here to download HyCOM Global. It is possible that the problems are caused by a non-native NetCDF library within Matlab's path, try getting rid of that path. It is also possible that you are using a Matlab version that has a bug in its native NetCDF library; try updating Matlab. If you continue to have problems, consider downloading manually, there are instructions on how to do this in the document: 
"download_hycom_global_reanalysis_manually.docx" within this repository. 

** Creating the velocity climatology**     

The process is as follows:
1) Make sure you have one velocity field per day (could be more frequent but perhaps unnecessary), and at least 360 days in each year. You may need to interpolate in time if you have time gaps.
2) From the time series for each year, average all the first days to get the first day of the climatology, average all second days to get second day of climatology and so on. See compute_vel_climatology.m for an example that works with data from get_hycom_global.m 

The climatology should be 360 days long if you used one velocity per day and 360 days in the year.

Example, for data between 1993 and 2005, you average:

Jan 1, 1993

Jan 1, 1994

Jan 1, 1995

...

Jan 1, 2005

to get the first day of climatology. 
Then repeat averaging all the Jan 2, from 1993 to 2005, to get second day of climatology and so on.


**Computing monthly- and yearly-mean Cauchy-Green Tensors**

First step (once the velocity climatology has been obtained), is to use meanC to compute the monthly-averaged Cauchy-Green (CG) tensors, and a yearly-averaged CG tensor at the same time. 

See comments in meanC to adapt the code to read your velocity climatology. 

Note that by changing monthvec whitin meanC, you can compute averages over certain months only, rather than the full yearly average that is computed when monthvec=1:12; 

meanC calls compute_C to compute each CG tensor. If you run out of memory or would like to use the parallel computing toolbox use compute_C_par instead. You will need to modify line in meanC where compute_C is called, to call compute_C_par.  

compute_C_par uses a parfor loop to compute trajectories, so before running this code, start a parallel pool (help parpool) in matlab; note this requires the parallel computing toolbox. Note that for small domains (order 1e3x1e3 or smaller) compute_C might be faster, specially with recent version of Matlab that uses JIT compilation.       

The code in compute_C_par is optimized for speed when RAM memory is a problem, or when you want to use a parallel for loop (parfor). In the help for compute_C_par, there are further instructions (in spanish, translation to English pending) regarding this speedup, which may require some tweaking.
 
** Computing year-mean Cauchy-Green tensor **

If you only want the yearly-averaged CG tensor, and not the monthly-averaged CG tensors, then use meanC_year instead of meanC.

**Plotting the results—c\rho**

Once the monthly-averaged CG tensors have been computed, visualize the results by plotting c\rho (which is very similar to cFTLE) with plot_annual_cRHO.  You might want to use the m_map toolbox by Rich Pawlowicz for plotting, see comments in plot_annual_cRHO. A similar plotting routine will be needed to plot the yearly-averaged c\rho.

**Computing LCS from the time-averaged Cauchy-Green Tensors**

The code to compute squeezelines (tensorline11.F90) is currently in fortran, compile doing:

		gfortran -fdefault-real-8 -ffree-line-length-none tensorline11.F90 -o tensorline11
		
In windows, cygwin will work for compiling if you have gfortran, and you should get an executable called tensorline11.exe. When you compile you might get a warning, you can ignore it. Change the executable's permissions so it can be executed with: chmod 755

Next open Matlab from cygwin (just type matlab in your cygwin) or from linux and run compute_squeeze_lines(monthvec) where monthvec can be a number, say monthvec=5; if you want cLCS for May, or monthvec can be a vector, say monthvec=1:12; if you want cLCS for all months in your climatology. 
compute_squeeze_lines will call squeezelines_ics, which will create the initial conditions, parameters and vectors for the integration; tensorline11.incl, vx.txt, vy.txt, xy0traj.txt, xy0.txt. compute_squeeze_lines will then copy tensorline11 executable to the current directory and start integrating. Note you will need to change the directory in line 56 of compute_squeeze_lines to match the directory where your exectubale tensorline11.exe is. You will need to modify the following lines to match the directory for tensorline11, and whether you are using linux or windows:

	% modify directory to match where your executable is:
    !cp /cygdrive/c/Users/Rodrigo/OneDrive/transit/clcsgom/tensorline11.exe . 
    !tensorline11.exe
	% if using linux perhaps use:
	% ! /this/is/my/directory/tensorline11 .

Note you can open several instances of matlab and run several compute_squeeze_lines at the same time. For example, if I have 4 processors I open 4 matlab instances with cygwin and in each instance I run one of the following comands:
compute_squeeze_lines(1:3)
compute_squeeze_lines(4:6)
compute_squeeze_lines(7:9)
compute_squeeze_lines(10:12)

**Plotting the results—cLCS**
Once finished, you can plot the results with cLCScrho(monthvec). You will need to add the directory where all them month directories are in line 15. You will also have to set some values to match your domain in line 20 (uses m_map toolbox). Also, in add_colored_squeezelines.m you will need to pass lon0,lat0 which are some longitude and latitude in your domain. 


** Acknowledgments **
Regarding funding, please see acknowledgments in https://www.nature.com/articles/s41598-018-23121-y

This repository includes code by R. Duran, F.J. Beron-Vera and J.M. Olascoaga.
squeezeline.m was adapted by FJBV from code in https://github.com/LCSETH/Elliptic_LCS_2D
and added upon by RD.

Several programs by Jonathan Lilly are used for plotting, see http://www.jmlilly.net/jmlsoft.html  
 
interparc.m is by John D'Errico see interparc_license.txt and  https://www.mathworks.com/matlabcentral/fileexchange/34874-interparc 


Special thanks to Mainara Gouveia, National Institute for Space Research Brazil (INPE), for testing the code, and helping improve usability. 


** Regarding  computation times and resolution for LCS computation **

For reference:
With 4 processors running at about 3.1-3.3 GHz and 16 Gb of RAM, using interp3 (not ba_interp3) within compute_C,  and N=1024 within compute_C, I can compute the monthly-mean CG tensors for all 12 months of the climatology in about 90 minutes. Note this is with Matlab version R2016b or higher, which have speed improvements (like JIT compilation) relative to previous versions. 

N=1024 worked fine for the Gulf of Mexico which is roughly 1200x1600 km, there was no improvement when the resolution was doubled (see appendix of paper). So for a region of say, 4000x6000 km try N=3*N; or N=4*N; in compute_C. Consider also the ocean-velocity resolution. The GoM velocity was about 4km resolution.

With twice the resolution (N=2*N; in compute_C, i.e. using a grid of 2048x1596 in Gulf of Mexico) 
computing the 12 C-G tensors for one month took about 33 min. on four processors, so it would take about 
6 hours for all 12 months. So doubling the resolution quadrupled the computation time. 

Computing cLCSs for one month with compute_squeeze_lines (which prepares initial conditions, and then calls and runs the fortran code that computes cLCS ) took 90 min. This means it would take about 18 hours to compute cLCSs (from the already-computed monthly-averaged CG tensors) for 12 months, if using one processor. However, compute_squeeze_lines can be run on different matlab instances at same time to reduce computation time (as in parallel when more than one core is available).  


