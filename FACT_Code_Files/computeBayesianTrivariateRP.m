function [MedianRP,LowerRP,UpperRP,RPposterior] = ...
computeBayesianTrivariateRP(...
        T,...
        theta12Posterior,...
        theta23Posterior,...
        theta132Posterior,...
        best_fit1,params1,...
        best_fit2,params2,...
        best_fit3,params3,...
        X,...
        CopulaType,...
        Mode,...
        A,...
        family)

%==================================================================
% Bayesian Trivariate Joint Return Period
%
% Variables:
%   1 = PR
%   2 = QR
%   3 = TWL
%
% C-vine structure:
%
%   PR - QR
%   QR - TWL
%   PR - TWL | QR
%
% Propagates:
%   1. Marginal parameter uncertainty
%   2. Copula parameter uncertainty
%
% Output:
%   MedianRP
%   LowerRP  = 5th percentile
%   UpperRP  = 95th percentile
%   RPposterior
%
% Dimensions:
%
%   RPposterior = nSamples x nT x nT x nT
%
%==================================================================


%% ================================================================
% Marginal return levels
%% ================================================================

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

RL3 = computeReturnLevel_Bayes(...
            T,...
            best_fit3,...
            params3,...
            X);


%% ================================================================
% Marginal CDFs
%% ================================================================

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

W = computeCDF_Bayes(...
            RL3,...
            best_fit3,...
            params3,...
            X);


%% ================================================================
% Dimensions
%% ================================================================

nSamples = size(theta12Posterior,1);

nT = length(T);


%% ================================================================
% Check dimensions
%% ================================================================

if size(theta23Posterior,1) ~= nSamples

    error('theta12Posterior and theta23Posterior have different numbers of samples.');

end

if size(theta132Posterior,1) ~= nSamples

    error('theta12Posterior and theta132Posterior have different numbers of samples.');

end


%% ================================================================
% Allocate posterior JRP
%
% Dimension:
%
%   sample × PR × QR × TWL
%% ================================================================

RPposterior = zeros(...
    nSamples,...
    nT,...
    nT,...
    nT);


%% ================================================================
% Bayesian loop
%% ================================================================

for j = 1:nSamples

    fprintf('Bayesian trivariate sample %d of %d\n',...
            j,nSamples);


    %% ============================================================
    % Copula parameters for posterior sample
    %% ============================================================

    theta12 = theta12Posterior(j,X);

    theta23 = theta23Posterior(j,X);

    theta132 = theta132Posterior(j,X);


    %% ============================================================
    % C-vine parameter matrix
    %
    % Tree 1:
    %   PR - QR       theta12
    %   QR - TWL      theta23
    %
    % Tree 2:
    %   PR - TWL | QR theta132
    %% ============================================================

    Theta = {theta12,theta23;
             theta132,[]};


    %% ============================================================
    % Return period combinations
    %% ============================================================

    for i = 1:nT
        % PR

        for k = 1:nT
            % QR

            for l = 1:nT
                % TWL


                %% =================================================
                % Marginal probabilities
                %% =================================================

                F1 = U(j,i);

                F2 = V(j,k);

                F3 = W(j,l);


                %% =================================================
                % Pairwise PR-QR
                %% =================================================

                C12 = copulacdf(...
                    CopulaType,...
                    [F1 F2],...
                    theta12);


                %% =================================================
                % Pairwise QR-TWL
                %% =================================================

                C23 = copulacdf(...
                    CopulaType,...
                    [F2 F3],...
                    theta23);


                %% =================================================
                % Pairwise PR-TWL
                %
                % The PR-TWL pair is obtained by marginalizing
                % over the conditioning variable QR.
                %
                % QR = 1
                %% =================================================

                C13 = vinecdf_fixed(...
                    [F1 1 F3],...
                    A,...
                    family,...
                    Theta);


                %% =================================================
                % Trivariate CDF
                %% =================================================

                C123 = vinecdf_fixed(...
                    [F1 F2 F3],...
                    A,...
                    family,...
                    Theta);


                %% =================================================
                % Joint Return Period
                %% =================================================

                switch upper(Mode)

                    %% =============================================
                    % OR condition
                    %
                    % P(X1>x1 OR X2>x2 OR X3>x3)
                    %
                    % = 1 - C123
                    %% =============================================

                    case 'OR'

                        P = 1-C123;


                    %% =============================================
                    % AND condition
                    %
                    % P(X1>x1 AND X2>x2 AND X3>x3)
                    %
                    % = 1-F1-F2-F3
                    %   +C12+C13+C23-C123
                    %% =============================================

                    case 'AND'

                        P = ...
                            1-F1-F2-F3...
                            +C12+C13+C23...
                            -C123;


                    otherwise

                        error('Mode must be OR or AND.')

                end


                %% =================================================
                % Numerical protection
                %% =================================================

                P = max(P,eps);

                P = min(P,1);


                %% =================================================
                % Joint return period
                %% =================================================

                RPposterior(j,i,k,l) = 1/P;


            end

        end

    end

end


%% ================================================================
% Bayesian summaries
%% ================================================================

MedianRP = squeeze(...
    median(RPposterior,1));


LowerRP = squeeze(...
    prctile(RPposterior,5,1));


UpperRP = squeeze(...
    prctile(RPposterior,95,1));


end