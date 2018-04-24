Use meanC to compute the monthly-averaged Cauchy-Green (CG) tensors as described in
https://www.nature.com/articles/s41598-018-23121-y

(Future releases will allow for averaging the CG tensors over an arbitrary period of time)

See comments in meanC to adapt code to your velocity data; the CG tensor is computed in compute_C. 

compute_C uses a parfor loop, so start a parallel pool (help parpool) in matlab. If you don't have the parallel computing toolbox then change parfor --> for; see comments in compute_C.

The code is optimized for speed regardless of the main integration loop being done with parfor or for. There are further instructions (in spanish, translation to English pending) in the help for compute_C.

For reference:
With 4 processors running at about 3.1-3.3 GHz and 16 Gb of RAM, and within compute_C using interp3 (not ba_interp3) and N=1024, I can compute the monthly-mean CG tensors for all 12 months of the climatology in about 90 minutes. Note this is with matlab R2016b which had some speed improvements (like JIT compilation) relative to previous versions. With twice the resolution (N=2*N; in compute_C, i.e. using a grid of 2048x1596) computing the 12 C tensors for one month took about 33 min. on four processors. Next computing cLCSs for one month with compute_squeeze_lines (which prepares initial conditions, calls the fortran code that computes cLCS ) took 90 min.  

Once the monthly-mean CG tensors haven been computed, then plot c\rho with plot_annual_cRHO.

Next steps: compute cLCS, with compute_squeeze_lines
