@#include "nk.inc"
varobs x infl r;
estimated_params; sigma, gamma_pdf, 1.5, 0.3; kappa, beta_pdf, 0.15, 0.05; phipi, normal_pdf, 1.5, 0.2; rhog, beta_pdf, 0.7, 0.1; rhoz, beta_pdf, 0.5, 0.1; rhor, beta_pdf, 0.6, 0.1; stderr eg, inv_gamma_pdf, 0.3, 2; stderr ez, inv_gamma_pdf, 0.2, 2; stderr er, inv_gamma_pdf, 0.2, 2; end;
identification(ar=5, no_identification_strength, nograph);
