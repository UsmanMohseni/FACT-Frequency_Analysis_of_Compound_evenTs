function [Xsim,Ysim] = simulateBayesianCopula( ...
    CopulaType,...
    thetaPosterior,...
    params1,...
    params2,...
    best_fit1,...
    best_fit2,...
    Year,...
    Nsim)

%% Randomly choose posterior theta values

Nsamples = size(thetaPosterior,1);

index = randi(Nsamples,Nsim,1);

theta = thetaPosterior(index,Year);

%% Simulate

U = zeros(Nsim,2);

for i = 1:Nsim

    U(i,:) = copularnd(CopulaType,theta(i),1);

end

%% Transform to physical space

Xsim = inverseCDF(U(:,1),best_fit1,params1,Year);

Ysim = inverseCDF(U(:,2),best_fit2,params2,Year);

end

