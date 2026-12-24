@#include "nk.inc"
optim_weights; infl 1; x 0.5; r 0.1; end; osr_params phipi phix; osr(order=1, opt_algo=4, nograph, irf=0) x infl r;
