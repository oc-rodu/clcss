 **Intro.**

This repository includes code to compute climatological Lagrangian Coherent Structures as described in https://www.nature.com/articles/s41598-018-23121-y   
(paper is open access).

If you intend to use this code, please email Rodrigo Duran  duranr.netl at gmail.com to notify. Use same email if you have questions or comments. 

If you use this code for you work, please cite:
Duran, R., F. J. Beron-Vera and M. J. Olascoaga (2019). Climatologial Lagrangian Coherent Structures code. https://bitbucket.org/rodu/clcss/src/master/ DOI: 10.18141/1558781

Please also cite the paper where the method is developed:
Duran, R., F. J. Beron-Vera, M. J. Olascoaga (2018). Extracting quasi-steady Lagrangian transport patterns from the ocean circulation: An application to the Gulf of
Mexico. Scientific Reports, 8(1), 5218. https://www.nature.com/articles/s41598-018-23121-y

For the most recent updates please check for commits at https://bitbucket.org/rodu/clcss/src/master/

** Summary and introductory remarks**
There are three main steps to the process once you have a velocity climatology:
1) Load velocity climatology and compute time-mean Cauchy-Green tensors (meanC.m)
2) Compute cLCS from time-averaged CG tensor (compute_squeeze_lines.m)
3) Plot results (cLCScrho.m and crho.m)

Each step is described below.

Overall, obtaining cLCS should be relatively straightforward. Generating your velocity climatology may be the more cubmersome part of the process, some tips are given in the next section. The velocity climatology used for the paper "Extracting quasi-steady Lagrangian transport patterns: An application to the Gulf of Mexico" can be downloaded, you may want to run a test of the code by replicating results of that paper. See next section.

**Downloading velocity data from HyCOM**    

First some cautions:

— Save all fields for a year in the same file, just reading thousands of files can take hours. It is best to save one full year of data in one file. 

— Use 1 velocity field per day, whether instantaneous or day averaged. Otherwise having too many fields per day, over several years, can complicate the process of creating a climatology.

— Chances are, your velocity climatology does not vary much over monthly time scales. This means it should be ok if you interpolate a bit if it so happens that you have missing days in your climatology.

My prefered method is using ncks from the nco operators (http://nco.sourceforge.net/) .

Here is an example I used recently to download data for sea surface velocity for 1994. I download one velocity every eight time records, since the data is 3-hourly it is one data per 24 hours (3*8=24). Just change your lon lat ranges to match your domain and do:

ncks -d time,"1994-01-01 00:00:00","1994-12-31 23:00:00",8  -d depth,0.0 -d lon,-98.0,-80.0 -d lat,24.0,30.8  -v water_v,water_u  http://tds.hycom.org/thredds/dodsC/GLBv0.08/expt_53.X/data/1994 SSV_1994.nc

For 1995 you would do

ncks -d time,"1995-01-01 00:00:00","1995-12-31 23:00:00",8  -d depth,0.0 -d lon,-98.0,-80.0 -d lat,24.0,30.8  -v water_v,water_u  http://tds.hycom.org/thredds/dodsC/GLBv0.08/expt_53.X/data/1995 SSV_1995.nc

… and so on. A similar command can be used for HyCOM GoM.


Alternatively, the code in get_any_hycom_data.m will download data from HyCOM GoM or HyCOM Global. Use get_hycom_global.m to see an example and to download 22 years of HyCOM Global reanalysis. Just choose your region by setting model_bbox=[minLon maxLon minLat maxLat];

Some users have reported problems using the Matlab code provided here to download HyCOM Global. It is possible that the problems are caused by a non-native NetCDF library within Matlab's path; try getting rid of that path. It is also possible that you are using a Matlab version that has a bug in its native NetCDF library; try updating Matlab. get_any_hycom_data.m worked fine for several users, but if you continue to have problems, consider downloading manually, there are instructions on how to do this in the document: "download_hycom_global_reanalysis_manually.docx", within this repository. 

** Creating the velocity climatology **     
Once you have several years of data, you will need to create the velocity climatology. Two examples are provided, but if you prefer to compute it with your own code, the process is described below. 

The code in compute_vel_climatology.m is an example that works with the data downloaded with get_hycom_global.m. However, if your arrays are too large, or if you are using many years, the strategy used in compute_vel_climatology.m may run out of memory, in that case see compute_vel_climatology_large.m for an example of an alternative strategy that is also reasonably fast and works with large data sets. 


The process to compute the climatology is as follows:
1) Make sure you have one velocity field per day, and at least 360 days in each year. You may need to interpolate in time if you have time gaps in some years.

2) From the time series for each year, average all the first days to get the first day of the climatology, average all second days to get second day of climatology and so on. The climatology should be 360 days long if you used one velocity per day and 360 days in the year.

For example, if your data spans years 1993 to 2005, average:

Jan 1, 1993

Jan 1, 1994

Jan 1, 1995

...

Jan 1, 2005

to get the first day of climatology. Then repeat averaging all the Jan 2, from 1993 to 2005, to get second day of climatology, and so on.

The velocity climatology used for https://www.nature.com/articles/s41598-018-23121-y can be downloaded (~500 Mb) from https://drive.google.com/open?id=0BzzNV80QAsokekNnNzBLbVM3WGs you might want to use this climatology to test your work by replicating results from that paper. The figures you produce may have minor differences with the ones published, for example, due to parameters like LCS length and initial conditions. There should, however, be a strong obvious resemblance between the transport patterns you get and those published.


**Computing monthly- and yearly-mean Cauchy-Green Tensors**

First step (once the velocity climatology has been obtained), is to use meanC to compute the monthly-averaged Cauchy-Green (CG) tensors, and a yearly-averaged CG tensor at the same time. meanC is a function that takes monthvec as an argument. monthvec can be a number for one month (any number between 1 and 12) or a vector of months, for example monthvec=1:12; or monthvec=5:8;

Note that when monthvec is a vector, meanC(monthvec), will compute monthly averages for each month in monthvec, and  at the same time, the CG tensor averaged over the full period (several months) given by monthvec. All monthly averages and the full yearly average is computed when monthvec=1:12. When monthvec is one month, the "yearly-average" will be the same as the monthly average; you can just discard the data saved for the "yearly average". Computing the yearly average while computing monthly means does not add much computation time. If you only want the yearly-averaged CG tensor, and not the monthly-averaged CG tensors, then use meanC_year instead of meanC.  meanC_year is not a function, as the argument is fixed to monthvec=1:12.

See comments in meanC or meanC_year to adapt the code to read your velocity climatology. 

meanC calls compute_C to compute each CG tensor. If you run out of memory due to a large array, or would like to use the parallel computing toolbox, use compute_C_par instead. You will need to modify the line in meanC where compute_C is called, to call compute_C_par instead.  

Within compute_C or compute_C_par, you should check for the computational grid resolution. Default is N=1024, but you might want to increase the resolution. About 2 or more computational grid points per velocity grid point should work fine. If your velocity has about 348x421 points (Ny by Nx) then N=1024 within compute_C/compute_C_par, will result in a computational grid of 798x1024. In this case the larger dimension (421 points) is the zonal dimension, and as long as 2*421<1024, then N=1024 should be fine according to our sensitivity tests. However, if you are using N=1024, you might want to test that your results do not change with N=2048. 

compute_C_par uses a parfor loop to compute trajectories, so before running this code, start a parallel pool (help parpool, or help matlabpool in older versions) in matlab; note this requires the parallel computing toolbox. Note that for small domains (order 1e3x1e3 or smaller) compute_C might be faster.      

The code in compute_C_par is optimized for speed when RAM memory is a problem, or when you want to use a parallel for loop (parfor). In the help for compute_C_par, there are further instructions regarding this speedup, which may require some tweaking. In particular you will need to find which value for Nseg is best. If memory continues to be a problem, increase Nseg. Increasing Nseg may increase the computation time, you will need to do a bit of testing to find an optimal value. The code will output computation times that will help you decide. 


**Plotting the results—c\rho**

Once the monthly-averaged CG tensors have been computed, visualize the results by plotting c\rho (which is very similar to cFTLE) with plot_annual_cRHO which plots cRHO for all 12 months. You can also plot crho for individual months using crho(monthnum), use crho(1:12) to plot crho for all 12 months, each month in an individual figure.

I recommend using m_map toolbox by Rich Pawlowicz for plotting, see comments in plot_annual_cRHO. 

Use crho_yearly to plot the yearly-averaged c\rho.

**Computing cLCS**
Once you have monthly-averaged CG tensors, run compute_squeeze_lines(monthvec) where monthvec can be a number, say monthvec=5 if you want cLCS for May, or monthvec can be a vector, say monthvec=1:12 if you want cLCS for all months in your climatology. 
compute_squeeze_lines will call the code to compute squeezelines which is squeezeline.m. The last argument in squeezeline.m (default ArcLength = [0 1000]) determines the length of your squeezeline. The arclength will be in the same units as x0 and y0, so currently that is in km. Keep the first value in ArcLength equal to zero so the initial condition strategy that uses \lambda_2 maxima works well. There are two options for the tensorline initial conditions, select one within squeezeline (lines 43-47).

Use compute_squeeze_lines_yearly.m for the yearly-averaged CG tensor.

**Plotting the results—cLCS**

Once finished, you can plot cLCS for each month with cLCScrho(monthvec). If not in cLCSs directory, you will need to add the correct directory for where your CG tensors are found in line 19, or so. I recommend adding your directory for cLCSs so you can plot from whichver directory you are in (otherwise you depend on pwd).  

plot_annual_cLCScRHO.m replicates figure 2 (all months) of the paper freely available at https://www.nature.com/articles/s41598-018-23121-y but using your data. I recommend adding your directory for cLCSs so you can plot from any directory.

If you have cLCS from different directories, you may want to adapt the code to accept the directory for the cLCS as an argument, or a case for the code to switch internally to the correct directory.

You can also add squeezelines to any plot you create by using add_colored_squeezelines.m and add_squeezelines.m. The former plots squeezelines with color that indicates the value of c\rho, the latter plots black squeezelines. See the code in cLCScrho.m for an example of how to use add_colored_squeezelines. Note that both add_colored_squeezelines.m and add_squeezelines.m assume you are using the m_map toolbox. 

If you are not using m_map to plot, and would like to plot in lon lat directly, use add_squeezelines_lonlat.m and add_colored_squeezelines_lonlat.m

If you have a large domain or many squeezelines, the routines that interpolate (i.e. when using colored squeezeline) can be a bit slow, shouldn't be too bad. Didn't spend much time thinking how to speed this up, but if you have suggestions please email duranr.net at gmail.com

** Acknowledgments **
Work by R. Duran was in support of the U.S. Department of Energy, National Energy Technology Laboratory’s ongoing Offshore Research program under RES contracts DE-FE0004000 and DE-FE1022409 

The work of F.J. Beron-Vera and M.J. Olascoaga was supported by the Gulf of Mexico Research Initiative as part of the Consortium for Advanced Research on Transport of Hydrocarbon in the Environment (CARTHE) and SENER–CONACyT grant 201441 as part of the Consorcio de Investigación del Golfo de México (CIGoM).

See also acknowledgments in https://www.nature.com/articles/s41598-018-23121-y and https://journals.ametsoc.org/doi/abs/10.1175/JPO-D-17-0207.1

This repository includes code by RD, FJBV and JMO. squeezeline.m was adapted by FJBV from code in https://github.com/LCSETH/Elliptic_LCS_2D and added upon by RD.
Please see their license at https://github.com/LCSETH/Elliptic_LCS_2D/blob/master/license.txt


Several programs by Jonathan Lilly (jLab) are used for plotting, see http://www.jmlilly.net/jmlsoft.html  

For those using m_map, please visit https://www.eoas.ubc.ca/~rich/map.html
 
Special thanks to Mainara Gouveia, National Institute for Space Research Brazil (INPE), and Ana Ramirez-Manguilar, Universidad Nacional Autonoma de Mexico (UNAM), for testing the code, and helping improve usability. 

** Copyright and Disclaimer **
Copyright (c) 2019 Rodrigo Duran, Francisco Javier Beron-Vera and Josefina Olascoaga, 
except copyright held by others, as noted in Acknowledgments.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
POSSIBILITY OF SUCH DAMAGE.

Please also see disclaimer in: https://www.nature.com/articles/s41598-018-23121-y

** Regarding computation times and resolution for LCS computation **

For reference:
With 4 processors running at about 3.1-3.3 GHz and 16 Gb of RAM, using interp3 (not ba_interp3) within compute_C_par,  and N=1024 (which results in a computational grid of 798x1024) within compute_C_par, I can compute the monthly-mean CG tensors for all 12 months of the GoM climatology in about 90 minutes. With twice the resolution (N=2*N; in compute_C_par, i.e. using a grid of 2048x1596 in Gulf of Mexico) computing the 12 C-G tensors for one month took about 33 min. on four processors, so it would take about 6 hours for all 12 months. So doubling the resolution quadrupled the computation time. 

With a different processor, same RAM, again using interp3 and N=1024 one month using compute_C takes about 10 min. and using compute_C_par with 4 processors and Nseg=4 one month takes about 7 minutes, not a huge speed up. Still for large domains compute_C_par may be necessary.

N=1024 worked fine for the Gulf of Mexico which is roughly 1200x1600 km and a model resolution of 4km, there was no improvement when the resolution was doubled (see appendix of paper). For guidelines on how to choose a resolution see section ''Computing monthly- and yearly-mean Cauchy-Green Tensors'' in this ReadMe.

For a region of 4000x6000 km  and an ocean-model resolution of 9km, N=2*N; in compute_C worked fine. The velocity was 954x526 points (longitude x latitude) and N=2*N resulted in a computational grid of 2048x1136, using 12 processors and Nseg=32 within compute_c_par and Matlab 2013a, each CG tensor took about 3 minutes, a full month (12 CG tensors) took 36 minutes. The same computation on Matlab 2018a took about the same time so it does not seem that JIT compilation (introduced in 2015b) makes a big difference, at least not over a single month (subsequent months may be faster as the code is reused).

Computing cLCSs from one time-averaged CG tensor with compute_squeeze_lines is usually fast (less than a minute).Several tests suggest it may take up to about 20 minutes when your domain is large, and you request many squeezelines and long squeezelines. 

So overall a modern laptop can compute a twelve-month climatology for a region the size of the Gulf of Mexico in less than two hours.
