var c k a; varexo e; parameters bet alp del rho;
bet=0.98; alp=0.33; del=0.05; rho=0.8;
model;
1/c = bet/c(+1)*(alp*exp(a(+1))*k^(alp-1)+1-del);
c + k = exp(a)*k(-1)^alp + (1-del)*k(-1);
a = rho*a(-1) + e;
end;
initval; k=8; c=1.4; a=0; end; steady; check;
shocks; var e; periods 1:3 5; values 0.05 0.02; end;
perfect_foresight_setup(periods=60); perfect_foresight_solver;

perfect_foresight_solver(stack_solve_algo=7); perfect_foresight_solver(stack_solve_algo=1); perfect_foresight_solver(stack_solve_algo=6);
