var x infl r u;
varexo e;
parameters sigma kappa bet rho lam;
sigma=1; kappa=0.1; bet=0.99; rho=0.5; lam=0.25;
model(linear); x = x(+1) - (1/sigma)*(r - infl(+1)); infl = bet*infl(+1)+kappa*x+u; u=rho*u(-1)+e; end;
shocks; var e; stderr 1; end;
planner_objective infl^2+lam*x^2;
ramsey_model(planner_discount=0.99); stoch_simul(order=1, irf=10, nograph); evaluate_planner_objective;
