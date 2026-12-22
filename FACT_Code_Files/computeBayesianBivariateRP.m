function [MedianRP,LowerRP,UpperRP,RPposterior] = ...
computeBayesianBivariateRP(...
        T,...
        thetaPosterior,...
        best_fit1,params1,...
        best_fit2,params2,...
        X,...
        CopulaType,...
        Mode)

%==================================================================
% Bayesian Bivariate Joint Return Period Matrix
% Propagates BOTH marginal and copula uncertainty
%==================================================================

%% Marginal return levels

RL1 = computeReturnLevel_Bayes(...
            T,...
            best_fit1,...
            params1,...
            X);

RL2 = computeReturnLevel_Bayes(...
            T,...
            best_fit2,...
            params2,...
            X);

%% Marginal CDFs

U = computeCDF_Bayes(...
            RL1,...
            best_fit1,...
            params1,...
            X);

V = computeCDF_Bayes(...
            RL2,...
            best_fit2,...
            params2,...
            X);

%% Dimensions

nSamples = size(thetaPosterior,1);

nT = length(T);

RPposterior = zeros(nSamples,nT,nT);

%% Bayesian Loop

for j = 1:nSamples

    theta = thetaPosterior(j,X);

    for i = 1:nT

        for k = 1:nT

            C = copulacdf(...
                    CopulaType,...
                    [U(j,i) V(j,k)],...
                    theta);

            switch upper(Mode)

                case 'OR'

                    RPposterior(j,i,k) = ...
                        1/(1-C);

                case 'AND'

                    RPposterior(j,i,k) = ...
                        1/(1-U(j,i)-V(j,k)+C);

                otherwise

                    error('Mode must be OR or AND.')

            end

        end

    end

end

%% Bayesian summaries

MedianRP = squeeze(median(RPposterior,1));

LowerRP = squeeze(prctile(RPposterior,5,1));

UpperRP = squeeze(prctile(RPposterior,95,1));

end