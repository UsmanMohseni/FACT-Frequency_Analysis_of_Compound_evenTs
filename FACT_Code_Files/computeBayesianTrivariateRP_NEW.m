function [MedianRP,LowerRP,UpperRP,RPposterior] = ...
computeBayesianTrivariateRP_NEW(...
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
% COMPUTE BAYESIAN TRIVARIATE JOINT RETURN PERIOD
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
% Tree 1:
%   C12 = PR-QR
%   C23 = QR-TWL
%
% Tree 2:
%   C13|2 = PR-TWL | QR
%
%
% OR:
%   T_OR =
%       1 / (1 - C123)
%
%
% AND:
%   T_AND =
%       1 /
%       (1-F1-F2-F3+C12+C13+C23-C123)
%
%
% Bayesian uncertainty:
%
%   - Marginal parameter uncertainty
%   - Copula parameter uncertainty
%
%
% Outputs:
%
%   MedianRP
%       Posterior median
%
%   LowerRP
%       5th percentile
%
%   UpperRP
%       95th percentile
%
%   RPposterior
%       Complete posterior JRP matrix
%
%
% RPposterior dimensions:
%
%   nSamples × nT × nT × nT
%
%   Dimension 1 = posterior sample
%   Dimension 2 = PR return period
%   Dimension 3 = QR return period
%   Dimension 4 = TWL return period
%
%
% IMPORTANT:
%
% The function automatically handles:
%
%   Case 1:
%       thetaPosterior = nSamples × 1
%
%   Case 2:
%       thetaPosterior = nSamples × nYears
%
% In Case 1:
%       theta(j)
%
% In Case 2:
%       theta(j,X)
%
%==================================================================


%% ================================================================
% INPUT CHECKS
%% ================================================================

if nargin < 15

    error(['Insufficient input arguments. ',...
           'Check the function call.']);

end


%% ================================================================
% Return-period dimensions
%% ================================================================

nT = length(T);


%% ================================================================
% Number of posterior samples
%% ================================================================

nSamples = size(theta12Posterior,1);


%% ================================================================
% Check posterior dimensions
%% ================================================================

if size(theta23Posterior,1) ~= nSamples

    error(['theta12Posterior and theta23Posterior ',...
           'have different numbers of posterior samples.']);

end


if size(theta132Posterior,1) ~= nSamples

    error(['theta12Posterior and theta132Posterior ',...
           'have different numbers of posterior samples.']);

end


%% ================================================================
% Check whether X is valid for year-dependent parameters
%% ================================================================

nCol12  = size(theta12Posterior,2);
nCol23  = size(theta23Posterior,2);
nCol132 = size(theta132Posterior,2);


if nCol12 > 1 && X > nCol12

    error('X exceeds the number of columns in theta12Posterior.');

end


if nCol23 > 1 && X > nCol23

    error('X exceeds the number of columns in theta23Posterior.');

end


if nCol132 > 1 && X > nCol132

    error('X exceeds the number of columns in theta132Posterior.');

end


%% ================================================================
% Marginal return levels
%
% These functions already propagate marginal parameter
% uncertainty.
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
%
% Dimensions expected:
%
%   U = nSamples × nT
%   V = nSamples × nT
%   W = nSamples × nT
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
% Check marginal dimensions
%% ================================================================

if size(U,1) ~= nSamples

    error(['Number of marginal posterior samples in U ',...
           'does not match copula posterior samples.']);

end


if size(V,1) ~= nSamples

    error(['Number of marginal posterior samples in V ',...
           'does not match copula posterior samples.']);

end


if size(W,1) ~= nSamples

    error(['Number of marginal posterior samples in W ',...
           'does not match copula posterior samples.']);

end


if size(U,2) ~= nT

    error('U does not have the expected number of return periods.');

end


if size(V,2) ~= nT

    error('V does not have the expected number of return periods.');

end


if size(W,2) ~= nT

    error('W does not have the expected number of return periods.');

end


%% ================================================================
% Allocate posterior JRP
%
% nSamples × nT × nT × nT
%% ================================================================

RPposterior = zeros(...
    nSamples,...
    nT,...
    nT,...
    nT);


%% ================================================================
% Parallel Bayesian loop
%% ================================================================

parfor j = 1:nSamples


    %% ============================================================
    % Extract copula parameters
    %
    % Automatically supports:
    %
    %   nSamples × 1
    %
    % and
    %
    %   nSamples × nYears
    %% ============================================================

    if nCol12 == 1

        theta12 = theta12Posterior(j);

    else

        theta12 = theta12Posterior(j,X);

    end


    if nCol23 == 1

        theta23 = theta23Posterior(j);

    else

        theta23 = theta23Posterior(j,X);

    end


    if nCol132 == 1

        theta132 = theta132Posterior(j);

    else

        theta132 = theta132Posterior(j,X);

    end


    %% ============================================================
    % C-vine parameter matrix
    %% ============================================================

    Theta = {theta12,theta23;
             theta132,[]};


    %% ============================================================
    % Local result for this posterior sample
    %
    % This is important for PARFOR.
    %% ============================================================

    RP_local = zeros(nT,nT,nT);


    %% ============================================================
    % PR return period
    %% ============================================================

    for i = 1:nT


        %% ========================================================
        % QR return period
        %% ========================================================

        for k = 1:nT


            %% ====================================================
            % TWL return period
            %% ====================================================

            for l = 1:nT


                %% =================================================
                % Marginal probabilities
                %% =================================================

                F1 = U(j,i);

                F2 = V(j,k);

                F3 = W(j,l);


                %% =================================================
                % Numerical protection for CDFs
                %% =================================================

                F1 = min(max(F1,eps),1-eps);

                F2 = min(max(F2,eps),1-eps);

                F3 = min(max(F3,eps),1-eps);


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
                % Obtained by marginalizing the conditioning
                % variable QR.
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
                % Calculate probability according to condition
                %% =================================================

                switch upper(Mode)


                    %% =================================================
                    % OR
                    %
                    % P(X1 > x1 OR X2 > x2 OR X3 > x3)
                    %
                    % = 1 - C123
                    %% =================================================

                    case 'OR'

                        P = 1-C123;


                    %% =================================================
                    % AND
                    %
                    % P(X1 > x1 AND X2 > x2 AND X3 > x3)
                    %
                    % Inclusion-exclusion:
                    %
                    % 1-F1-F2-F3
                    % +C12+C13+C23
                    % -C123
                    %% =================================================

                    case 'AND'

                        P = ...
                            1-F1-F2-F3...
                            +C12+C13+C23...
                            -C123;


                    otherwise

                        error('Mode must be OR or AND.');

                end


                %% =================================================
                % Numerical protection
                %% =================================================

                P = real(P);

                P = max(P,eps);

                P = min(P,1);


                %% =================================================
                % Joint return period
                %% =================================================

                RP_local(i,k,l) = 1/P;


            end

        end

    end


    %% ============================================================
    % Store this posterior sample
    %% ============================================================

    RPposterior(j,:,:,:) = RP_local;

end


%% ================================================================
% Bayesian posterior summaries
%% ================================================================

MedianRP = squeeze(...
    median(RPposterior,1,'omitnan'));


LowerRP = squeeze(...
    prctile(RPposterior,5,1));


UpperRP = squeeze(...
    prctile(RPposterior,95,1));


%% ================================================================
% Display dimensions
%% ================================================================

fprintf('\nBayesian trivariate JRP calculation completed.\n');

fprintf('Number of posterior samples: %d\n',nSamples);

fprintf('Number of return periods: %d\n',nT);

fprintf('Posterior JRP dimensions: %d × %d × %d × %d\n',...
    size(RPposterior,1),...
    size(RPposterior,2),...
    size(RPposterior,3),...
    size(RPposterior,4));

fprintf('Median JRP dimensions: %d × %d × %d\n',...
    size(MedianRP,1),...
    size(MedianRP,2),...
    size(MedianRP,3));


end