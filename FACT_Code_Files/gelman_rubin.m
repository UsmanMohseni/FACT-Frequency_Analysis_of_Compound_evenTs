function Rhat = gelman_rubin(chain)

% chain: [iterations × parameters × chains]

[n, p, m] = size(chain);

Rhat = zeros(1,p);

for j = 1:p
    
    % extract parameter j across chains
    x = squeeze(chain(:,j,:));   % [n × m]
    
    % mean per chain
    mean_chain = mean(x);
    
    % overall mean
    mean_total = mean(mean_chain);
    
    % between-chain variance
    B = n * var(mean_chain,1);
    
    % within-chain variance
    W = mean(var(x,0,1));
    
    % variance estimate
    Var_hat = ((n-1)/n)*W + (1/n)*B;
    
    % Rhat
    Rhat(j) = sqrt(Var_hat / W);
end