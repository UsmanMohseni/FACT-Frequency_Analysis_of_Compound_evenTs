function [MedianRP,LowerRP,UpperRP] = ...
    computeBayesianTrivariateRP_Updated( ...
    T, ...
    theta12Posterior, ...
    theta23Posterior, ...
    theta132Posterior, ...
    best_fit1,params1, ...
    best_fit2,params2, ...
    best_fit3,params3, ...
    X, ...
    CopulaType, ...
    Mode, ...
    A, ...
    family)

% =========================================================================
% BAYESIAN TRIVARIATE JOINT RETURN PERIOD
%
% C-VINE STRUCTURE
%
% Variable 1 = QR
% Variable 2 = PR
% Variable 3 = TWL
%
% theta12  = QR - PR
% theta23  = PR - TWL
% theta132 = QR - TWL | PR
%
% Handles:
%
%   Nonstationary:
%       posterior = nSamples x nYears
%
%   Stationary:
%       posterior = nSamples x 1
%       OR
%       posterior = nSamples x nYears
%
% Marginal Bayesian uncertainty is propagated through:
%
%   computeReturnLevel_Bayes
%   computeCDF_Bayes
%
% Output:
%
%   MedianRP = nYears x nT x nT x nT
%   LowerRP  = nYears x nT x nT x nT
%   UpperRP  = nYears x nT x nT x nT
%
% Dimension:
%
%   Year x PR x QR x TWL
%
% LowerRP = 5th percentile
% UpperRP = 95th percentile
%
% =========================================================================


%% ========================================================================
% INPUT CHECKS
% ========================================================================

if ~strcmpi(CopulaType,'Frank')
    error('This function currently supports only the Frank copula.');
end

Mode = upper(char(Mode));

if ~strcmp(Mode,'OR') && ~strcmp(Mode,'AND')
    error('Mode must be OR or AND.');
end


%% ========================================================================
% RETURN PERIODS
% ========================================================================

nT = length(T);

if any(T <= 1)
    error('All return periods must be greater than 1.');
end


%% ========================================================================
% NUMBER OF POSTERIOR SAMPLES
% ========================================================================

nSamples = size(theta12Posterior,1);

if size(theta23Posterior,1) ~= nSamples
    error('theta12Posterior and theta23Posterior must have the same number of samples.');
end

if size(theta132Posterior,1) ~= nSamples
    error('theta12Posterior and theta132Posterior must have the same number of samples.');
end


%% ========================================================================
% NUMBER OF YEARS
% ========================================================================

nYears = max([ ...
    size(theta12Posterior,2), ...
    size(theta23Posterior,2), ...
    size(theta132Posterior,2), ...
    1]);


%% ========================================================================
% OUTPUT ARRAYS
%
% Dimension:
%
% Year x PR x QR x TWL
%
% ========================================================================

MedianRP = NaN(nYears,nT,nT,nT);
LowerRP  = NaN(nYears,nT,nT,nT);
UpperRP  = NaN(nYears,nT,nT,nT);


%% ========================================================================
% DISPLAY INFORMATION
% ========================================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf(' Bayesian Trivariate C-Vine Joint Return Period\n');
fprintf('============================================================\n');
fprintf('Posterior samples : %d\n',nSamples);
fprintf('Years             : %d\n',nYears);
fprintf('Return periods    : %d\n',nT);
fprintf('Combinations/year : %d\n',nT^3);
fprintf('Mode              : %s\n',Mode);
fprintf('============================================================\n\n');


%% ========================================================================
% PARALLEL POOL
% ========================================================================

% pool = gcp('nocreate');
% 
% if isempty(pool)
% 
%     try
%         parpool;
%     catch
%         warning('Parallel pool could not be started. Running serially.');
%     end
% 
% end


%% ========================================================================
% YEAR LOOP
% ========================================================================

for y = 1:nYears


    %% ====================================================================
    % DETERMINE YEAR INDEX FOR MARGINAL PARAMETERS
    % =====================================================================

    if numel(X) == 1

        Xy = X;

    else

        if y > numel(X)
            error('X does not contain enough year indices.');
        end

        Xy = X(y);

    end


    %% ====================================================================
    % BAYESIAN RETURN LEVELS
    % =====================================================================

    RL_QR = computeReturnLevel_Bayes( ...
        T, ...
        best_fit1, ...
        params1, ...
        Xy);

    RL_PR = computeReturnLevel_Bayes( ...
        T, ...
        best_fit2, ...
        params2, ...
        Xy);

    RL_TWL = computeReturnLevel_Bayes( ...
        T, ...
        best_fit3, ...
        params3, ...
        Xy);


    %% ====================================================================
    % BAYESIAN MARGINAL CDFS
    % =====================================================================

    U = computeCDF_Bayes( ...
        RL_QR, ...
        best_fit1, ...
        params1, ...
        Xy);

    V = computeCDF_Bayes( ...
        RL_PR, ...
        best_fit2, ...
        params2, ...
        Xy);

    W = computeCDF_Bayes( ...
        RL_TWL, ...
        best_fit3, ...
        params3, ...
        Xy);


    %% ====================================================================
    % CHECK MARGINAL POSTERIOR DIMENSIONS
    % =====================================================================

    if size(U,1) ~= nSamples
        error('QR marginal posterior sample size does not match copula posterior.');
    end

    if size(V,1) ~= nSamples
        error('PR marginal posterior sample size does not match copula posterior.');
    end

    if size(W,1) ~= nSamples
        error('TWL marginal posterior sample size does not match copula posterior.');
    end


    %% ====================================================================
    % POSTERIOR JRP ARRAY FOR THIS YEAR
    %
    % Dimension:
    %
    % posterior x PR x QR x TWL
    %
    % =====================================================================

    RP_local = NaN(nSamples,nT,nT,nT);


    %% ====================================================================
    % RETURN PERIOD COMBINATIONS
    %
    % Create all 6 x 6 x 6 = 216 combinations once.
    % =====================================================================

    [I_PR,I_QR,I_TWL] = ndgrid( ...
        1:nT, ...
        1:nT, ...
        1:nT);

    I_PR  = I_PR(:);
    I_QR  = I_QR(:);
    I_TWL = I_TWL(:);


    %% ====================================================================
    % POSTERIOR LOOP
    % =====================================================================

    for j = 1:nSamples


        %% =================================================================
        % EXTRACT COPULA PARAMETERS
        % ==================================================================

        theta12 = getPosteriorTheta( ...
            theta12Posterior, ...
            j, ...
            y);

        theta23 = getPosteriorTheta( ...
            theta23Posterior, ...
            j, ...
            y);

        theta132 = getPosteriorTheta( ...
            theta132Posterior, ...
            j, ...
            y);


        %% =================================================================
        % CHECK COPULA PARAMETERS
        % ==================================================================

        if ~isfinite(theta12) || ...
           ~isfinite(theta23) || ...
           ~isfinite(theta132)

            continue;

        end


        %% =================================================================
        % MARGINAL CDF VALUES
        %
        % Variable mapping:
        %
        % U = QR
        % V = PR
        % W = TWL
        %
        % ==================================================================

%         F_QR  = U(j,I_QR);
%         F_PR  = V(j,I_PR);
%         F_TWL = W(j,I_TWL);

    F_QR  = U(j,I_QR).';
    F_PR  = V(j,I_PR).';
    F_TWL = W(j,I_TWL).';

        %% =================================================================
        % NUMERICAL PROTECTION FOR MARGINAL CDFS
        % ==================================================================

        validCDF = ...
            isfinite(F_QR) & ...
            isfinite(F_PR) & ...
            isfinite(F_TWL);

        if ~any(validCDF)
            continue;
        end

        F_QR  = min(max(F_QR,eps),1-eps);
        F_PR  = min(max(F_PR,eps),1-eps);
        F_TWL = min(max(F_TWL,eps),1-eps);


        %% =================================================================
        % C12
        %
        % QR - PR
        %
        % ==================================================================

        C12 = copulacdf( ...
            CopulaType, ...
            [F_QR F_PR], ...
            theta12);


        %% =================================================================
        % C23
        %
        % PR - TWL
        %
        % ==================================================================

        C23 = copulacdf( ...
            CopulaType, ...
            [F_PR F_TWL], ...
            theta23);


        %% =================================================================
        % C123
        %
        % FULL TRIVARIATE C-VINE CDF
        %
        % C123 =
        %
        % P(QR <= q, PR <= p, TWL <= w)
        %
        % ==================================================================

        C123 = vinecdf_fixed_Updated( ...
            [F_QR F_PR F_TWL], ...
            theta12, ...
            theta23, ...
            theta132);


        %% =================================================================
        % JOINT EXCEEDANCE PROBABILITY
        % ==================================================================

        switch Mode

            %% ==============================================================
            % OR
            %
            % QR > q OR PR > p OR TWL > w
            %
            % P(OR) = 1 - C123
            % ==============================================================

            case 'OR'

                P = 1 - C123;


            %% ==============================================================
            % AND
            %
            % QR > q AND PR > p AND TWL > w
            %
            % Inclusion-exclusion:
            %
            % P =
            %
            % 1 - F_QR - F_PR - F_TWL
            % + C12 + C13 + C23
            % - C123
            %
            % ==============================================================

            case 'AND'


                %% =========================================================
                % C13
                %
                % Unconditional QR - TWL marginal.
                %
                % IMPORTANT:
                %
                % C13 =
                %
                % C123(F_QR, 1, F_TWL)
                %
                % NOT:
                %
                % C123(F_QR,F_PR,F_TWL)
                %
                % =========================================================

                C13 = vinecdf_fixed_Updated( ...
                    [F_QR ones(size(F_PR)) F_TWL], ...
                    theta12, ...
                    theta23, ...
                    theta132);


                %% =========================================================
                % AND exceedance probability
                % =========================================================

                P = 1 ...
                    - F_QR ...
                    - F_PR ...
                    - F_TWL ...
                    + C12 ...
                    + C13 ...
                    + C23 ...
                    - C123;

        end


        %% =================================================================
        % NUMERICAL PROTECTION
        % =================================================================

        P = real(P);

        % Remove extremely small numerical negative values
        P(P < 0 & P > -1e-12) = 0;

        % Valid probabilities
        validP = ...
            isfinite(P) & ...
            P > 0 & ...
            P <= 1;


        %% =================================================================
        % JOINT RETURN PERIOD
        % ==================================================================

        RP_values = NaN(size(P));

        RP_values(validP) = 1 ./ P(validP);


        %% =================================================================
        % OPTIONAL EXTREME-VALUE PROTECTION
        % ==================================================================

        RP_values(RP_values > 1e12) = NaN;


        %% =================================================================
        % STORE POSTERIOR JRP
        % ==================================================================

%         RP_local(j, ...
%                  I_PR, ...
%                  I_QR, ...
%                  I_TWL) = RP_values;

RP_local(j,:,:,:) = reshape(RP_values,[nT nT nT]);

    end


    %% ====================================================================
    % BAYESIAN SUMMARY
    % =====================================================================


    % ---------------------------------------------------------------------
    % Median
    % ---------------------------------------------------------------------

    median_tmp = median(RP_local,1,'omitnan');

    MedianRP(y,:,:,:) = ...
        reshape( ...
        median_tmp, ...
        [1 nT nT nT]);


    % ---------------------------------------------------------------------
    % Lower 90% credible limit
    % ---------------------------------------------------------------------

    lower_tmp = prctile(RP_local,5,1);

    LowerRP(y,:,:,:) = ...
        reshape( ...
        lower_tmp, ...
        [1 nT nT nT]);


    % ---------------------------------------------------------------------
    % Upper 90% credible limit
    % ---------------------------------------------------------------------

    upper_tmp = prctile(RP_local,95,1);

    UpperRP(y,:,:,:) = ...
        reshape( ...
        upper_tmp, ...
        [1 nT nT nT]);


    %% ====================================================================
    % PROGRESS
    % =====================================================================

    fprintf( ...
        'Completed year %d of %d\n', ...
        y, ...
        nYears);

end


%% ========================================================================
% COMPLETION MESSAGE
% ========================================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf(' Trivariate Bayesian JRP calculation completed.\n');
fprintf('============================================================\n\n');


end


% =========================================================================
% LOCAL FUNCTION
% =========================================================================
% Extract posterior copula parameter for a particular year.
%
% If posterior is:
%
%   nSamples x 1
%
% it is treated as stationary.
%
% If posterior is:
%
%   nSamples x nYears
%
% the parameter corresponding to year y is used.
% =========================================================================

function theta = getPosteriorTheta( ...
    thetaPosterior, ...
    j, ...
    y)

nYearsPosterior = size(thetaPosterior,2);

if nYearsPosterior == 1

    theta = thetaPosterior(j,1);

else

    if y > nYearsPosterior
        theta = NaN;
    else
        theta = thetaPosterior(j,y);
    end

end

end