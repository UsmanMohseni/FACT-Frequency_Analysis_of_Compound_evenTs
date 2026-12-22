function [chain, Rhat, accrate] = copula_demc_trivariate(...
    model_type, init_theta, U1, U2, U3, X, cha, evl, bur)

npar = length(init_theta);

chain = zeros(evl, npar, cha);
logpost = zeros(evl, cha);

% --- initialize chains ---
for c = 1:cha
    chain(1,:,c) = init_theta + 0.1*randn(1,npar);
    logpost(1,c) = trivariate_loglik(chain(1,:,c),U1,U2,U3,X,model_type);
end

gamma = 2.38 / sqrt(2*npar);

accept = zeros(cha,1);

% --- DEMC loop ---
for t = 2:evl
    
    for c = 1:cha
        
        % pick two other chains
        idx = randperm(cha,2);
        a = idx(1); b = idx(2);
        
        proposal = squeeze(chain(t-1,:,c)) + ...
                   gamma*(chain(t-1,:,a) - chain(t-1,:,b)) + ...
                   0.001*randn(1,npar);
        
        logp_new = trivariate_loglik(proposal,U1,U2,U3,X,model_type);
        logp_old = logpost(t-1,c);
        
        alpha = min(1, exp(logp_new - logp_old));
        
        if rand < alpha
            chain(t,:,c) = proposal;
            logpost(t,c) = logp_new;
            accept(c) = accept(c) + 1;
        else
            chain(t,:,c) = chain(t-1,:,c);
            logpost(t,c) = logp_old;
        end
    end
end

accrate = accept / evl;

% --- Rhat ---
Rhat = gelman_rubin(chain(bur:end,:,:));

