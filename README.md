Use meanC to compute the monthly-averaged Cauchy-Green tensors as described in
https://arxiv.org/abs/1704.02389
See comments to adapt code to your velocity data; the CG tensor is computed in compute_C. 

compute_C uses a parfor loop, so start a parallel pool (help parpool) in matlab. If you don't have the parallel computing toolbox then change parfor --> for.

The code is optimized for speed regardless of the main integration loop being done with parfor or for. There are further instructions (in spanish) in the help for compute_C.

For reference:
With 4 processors running at about 3.1-3.3 GHz and 16 Gb of RAM, and within compute_C using interp3 (not ba_interp3) and N=1024, I can compute the monthly-mean CG tensors for all 12 months of the climatology in about 90 minutes. Note this is with matlab R2016b which had some speed improvements (like JIT compilation) relative to previous versions.

Once the monthly-mean CG tensors haven been computed, then plot c\rho with plot_annual_cRHO.

Next steps: compute cLCS.
