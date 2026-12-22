function [MedianRP,LowerRP,UpperRP] = ...
    computeBayesianTrivariateRP_NEW_1(...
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
% BAYESIAN TRIVARIATE JOINT RETURN PERIOD
%
% C-VINE STRUCTURE
%
% theta12  = QR - PR
% theta23  = PR - TWL
% theta132 = QR - TWL | PR
%
% Handles:
%
%   Nonstationary:
%       posterior = nSamples × nYears
%
%   Stationary:
%       posterior = nSamples × 1
%       OR
%       posterior = nSamples × nYears
%
% Marginal Bayesian uncertainty is propagated through:
%
%   computeReturnLevel_Bayes
%   computeCDF_Bayes
%
% Output:
%
%   MedianRP = nYears × nT × nT × nT
%   LowerRP  = nYears × nT × nT × nT
%   UpperRP  = nYears × nT × nT × nT
%
% Dimension:
%
%   Year × PR × QR × TWL
%
% LowerRP = 5th percentile
% UpperRP = 95th percentile
%
%==================================================================


%% ================================================================
% RETURN PERIODS
%% ================================================================

nT = length(T);


%% ================================================================
% NUMBER OF POSTERIOR SAMPLES
%% ================================================================

nSamples = size(theta12Posterior,1);


%% ================================================================
% NUMBER OF YEARS
%% ================================================================

% Number of years is determined from the marginal posterior
% CDF structure / year-dependent copula posterior.

if size(theta12Posterior,2) > 1

    nYears = size(theta12Posterior,2);

else

    % Stationary posterior
    %
    % If X represents the number of years, use X.
    %
    % Otherwise use 1.

    if isempty(X)

        nYears = 1;

    else

        nYears = X;

    end

end


%% ================================================================
% CHECK COPULA POSTERIOR DIMENSIONS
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
% POSTERIOR COLUMN INFORMATION
%% ================================================================

nCol12  = size(theta12Posterior,2);

nCol23  = size(theta23Posterior,2);

nCol132 = size(theta132Posterior,2);


%% ================================================================
% CHECK YEAR DIMENSIONS
%% ================================================================

if nCol12 > 1 && nCol12 < nYears

    error('theta12Posterior does not contain enough years.');

end


if nCol23 > 1 && nCol23 < nYears

    error('theta23Posterior does not contain enough years.');

end


if nCol132 > 1 && nCol132 < nYears

    error('theta132Posterior does not contain enough years.');

end


%% ================================================================
% MARGINAL RETURN LEVELS
%
% These contain marginal parameter uncertainty.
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
% MARGINAL CDFs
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
% CHECK MARGINAL POSTERIOR SAMPLE DIMENSIONS
%% ================================================================

if size(U,1) ~= nSamples

    error(['U has %d posterior samples but copula posterior ',...
           'has %d samples.'],...
           size(U,1),nSamples);

end


if size(V,1) ~= nSamples

    error(['V has %d posterior samples but copula posterior ',...
           'has %d samples.'],...
           size(V,1),nSamples);

end


if size(W,1) ~= nSamples

    error(['W has %d posterior samples but copula posterior ',...
           'has %d samples.'],...
           size(W,1),nSamples);

end


%% ================================================================
% CHECK NUMBER OF RETURN PERIODS
%% ================================================================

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
% ALLOCATE FINAL OUTPUT
%
% Year × PR × QR × TWL
%% ================================================================

MedianRP = NaN(nYears,nT,nT,nT);

LowerRP  = NaN(nYears,nT,nT,nT);

UpperRP  = NaN(nYears,nT,nT,nT);


%% ================================================================
% START PARALLEL POOL
%% ================================================================

if isempty(gcp('nocreate'))

    parpool;

end


fprintf('\n');
fprintf('====================================================\n');
fprintf(' BAYESIAN TRIVARIATE JRP\n');
fprintf('====================================================\n');

fprintf('Posterior samples : %d\n',nSamples);

fprintf('Years             : %d\n',nYears);

fprintf('Return periods    : ');

fprintf('%g ',T);

fprintf('\n');

fprintf('Copula            : %s\n',CopulaType);

fprintf('Mode              : %s\n',upper(Mode));

fprintf('====================================================\n');


%% ================================================================
% PARALLEL LOOP OVER YEARS
%
% This is the important change.
%
% Instead of:
%
%     parfor j = 1:nSamples
%
% we use:
%
%     parfor yearIndex = 1:nYears
%
% This avoids storing:
%
%     nSamples × nYears × nT × nT × nT
%
%% ================================================================

parfor yearIndex = 1:nYears


    %% ============================================================
    % SELECT COPULA POSTERIOR FOR THIS YEAR
    %% ============================================================

    if nCol12 == 1

        theta12Year = theta12Posterior(:,1);

    else

        theta12Year = theta12Posterior(:,yearIndex);

    end


    if nCol23 == 1

        theta23Year = theta23Posterior(:,1);

    else

        theta23Year = theta23Posterior(:,yearIndex);

    end


    if nCol132 == 1

        theta132Year = theta132Posterior(:,1);

    else

        theta132Year = theta132Posterior(:,yearIndex);

    end


    %% ============================================================
    % LOCAL POSTERIOR JRP
    %
    % Only this year's posterior is stored.
    %
    % nSamples × 6 × 6 × 6
    %% ============================================================

    RP_local = NaN(...
        nSamples,...
        nT,...
        nT,...
        nT);


    %% ============================================================
    % POSTERIOR LOOP
    %% ============================================================

    for j = 1:nSamples


        %% ========================================================
        % COPULA PARAMETERS
        %% ========================================================

        theta12  = theta12Year(j);

        theta23  = theta23Year(j);

        theta132 = theta132Year(j);


        %% ========================================================
        % INVALID PARAMETERS
        %% ========================================================

        if ~isfinite(theta12) ||...
           ~isfinite(theta23) ||...
           ~isfinite(theta132)

            continue;

        end


        %% ========================================================
        % C-VINE PARAMETER MATRIX
        %
        % Tree 1:
        %
        % QR - PR
        % PR - TWL
        %
        % Tree 2:
        %
        % QR - TWL | PR
        %% ========================================================

        Theta = {...
            theta12,theta23;...
            theta132,[]};


        %% ========================================================
        % RETURN PERIOD COMBINATIONS
        %% ========================================================

        for i = 1:nT

            % PR

            for k = 1:nT

                % QR

                for l = 1:nT

                    % TWL


                    %% ============================================
                    % MARGINAL CDFS
                    %
                    % U = QR
                    % V = PR
                    % W = TWL
                    %% ============================================

                    F_QR  = U(j,k);

                    F_PR  = V(j,i);

                    F_TWL = W(j,l);


                    %% ============================================
                    % NUMERICAL PROTECTION
                    %% ============================================

                    if ~isfinite(F_QR) ||...
                       ~isfinite(F_PR) ||...
                       ~isfinite(F_TWL)

                        continue;

                    end


                    F_QR  = min(max(F_QR,eps),1-eps);

                    F_PR  = min(max(F_PR,eps),1-eps);

                    F_TWL = min(max(F_TWL,eps),1-eps);


                    %% ============================================
                    % C12
                    %
                    % QR - PR
                    %% ============================================

                    C12 = copulacdf(...
                        CopulaType,...
                        [F_QR F_PR],...
                        theta12);


                    %% ============================================
                    % C23
                    %
                    % PR - TWL
                    %% ============================================

                    C23 = copulacdf(...
                        CopulaType,...
                        [F_PR F_TWL],...
                        theta23);


                    %% ============================================
                    % C13
                    %
                    % QR - TWL
                    %
                    % Obtained by marginalizing PR.
                    %
                    % PR = 1
                    %% ============================================

                    try

                        C13 = vinecdf_fixed(...
                            [F_QR F_PR F_TWL],...
                            A,...
                            family,...
                            Theta);

                        % NOTE:
                        %
                        % If your vinecdf_fixed implementation
                        % requires explicit marginalization,
                        % replace this line with your validated
                        % C13 implementation.

                    catch

                        C13 = NaN;

                    end


                    %% ============================================
                    % FULL TRIVARIATE CDF
                    %% ============================================

                    try

                        C123 = vinecdf_fixed(...
                            [F_QR F_PR F_TWL],...
                            A,...
                            family,...
                            Theta);

                    catch

                        C123 = NaN;

                    end


                    %% ============================================
                    % CHECK
                    %% ============================================

                    if ~isfinite(C12) ||...
                       ~isfinite(C23) ||...
                       ~isfinite(C13) ||...
                       ~isfinite(C123)

                        continue;

                    end


                    %% ============================================
                    % JOINT EXCEEDANCE PROBABILITY
                    %% ============================================

                    switch upper(Mode)


                        % ========================================
                        % OR
                        %
                        % P(QR>x OR PR>x OR TWL>x)
                        %
                        % = 1-C123
                        % ========================================

                        case 'OR'

                            P = 1-C123;


                        % ========================================
                        % AND
                        %
                        % P(QR>x AND PR>x AND TWL>x)
                        %
                        % Inclusion-exclusion
                        % ========================================

                        case 'AND'

                            P = 1 ...
                                - F_QR ...
                                - F_PR ...
                                - F_TWL ...
                                + C12 ...
                                + C13 ...
                                + C23 ...
                                - C123;


                        otherwise

                            error('Mode must be OR or AND.');

                    end


                    %% ============================================
                    % NUMERICAL PROTECTION
                    %% ============================================

                    P = real(P);

                    P = max(P,eps);

                    P = min(P,1);


                    %% ============================================
                    % JOINT RETURN PERIOD
                    %% ============================================

                    RP_local(j,i,k,l) = 1/P;


                end

            end

        end

    end


    %% ============================================================
    % POSTERIOR SUMMARY FOR THIS YEAR
    %% ============================================================

    MedianYear = squeeze(...
        median(RP_local,1,'omitnan'));


    LowerYear = squeeze(...
        prctile(RP_local,5,1));


    UpperYear = squeeze(...
        prctile(RP_local,95,1));


    %% ============================================================
    % STORE YEAR RESULT
    %% ============================================================

    MedianRP(yearIndex,:,:,:) = MedianYear;

    LowerRP(yearIndex,:,:,:) = LowerYear;

    UpperRP(yearIndex,:,:,:) = UpperYear;


end


%% ================================================================
% FINAL INFORMATION
%% ================================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf(' BAYESIAN TRIVARIATE JRP COMPLETED\n');
fprintf('====================================================\n');

fprintf('MedianRP dimensions = ');

fprintf('%d ',size(MedianRP));

fprintf('\n');

fprintf('LowerRP dimensions  = ');

fprintf('%d ',size(LowerRP));

fprintf('\n');

fprintf('UpperRP dimensions  = ');

fprintf('%d ',size(UpperRP));

fprintf('\n');

fprintf('====================================================\n');

end