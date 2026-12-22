function logL = trivariate_loglik(theta, U1, U2, U3, X, model_type)

n = length(U1);
logL = 0;

for i = 1:n
    
    u1 = U1(i); u2 = U2(i); u3 = U3(i);
    
    % --- parameter extraction ---
    if strcmp(model_type,'Stationary')
        t12 = theta(1);
        t23 = theta(2);
        t132 = theta(3);
    else
        % linear covariate model
        t12  = theta(1) + theta(2)*X(i);
        t23  = theta(3) + theta(4)*X(i);
        t132 = theta(5) + theta(6)*X(i);
    end
    
    % --- pair copulas ---
    c12 = copulapdf('Frank',[u1 u2],t12);
    c23 = copulapdf('Frank',[u2 u3],t23);
    
    % --- h-functions ---
    h1 = hfunc(u1,u2,'Frank',t12);
    h3 = hfunc(u3,u2,'Frank',t23);
    
    % --- conditional copula ---
    c132 = copulapdf('Frank',[h1 h3],t132);
    
    % --- log likelihood ---
    logL = logL + log(c12 + eps) + log(c23 + eps) + log(c132 + eps);
end