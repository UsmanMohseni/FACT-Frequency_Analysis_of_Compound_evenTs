function [MedianRP,LowerRP,UpperRP] = ...
    computeBayesianTrivariateRP_NEW_2( ...
    T, ...
    theta12Posterior, ...
    theta23Posterior, ...
    theta132Posterior, ...
    best_fit1, params1, ...
    best_fit2, params2, ...
    best_fit3, params3, ...
    X, ...
    CopulaType, ...
    Mode, ...
    A, ...
    family)

%==================================================================
% BAYESIAN TRIVARIATE C-VINE JOINT RETURN PERIOD
%
% Variables:
%
%   1 = QR
%   2 = PR
%   3 = TWL
%
% C-vine:
%
%   theta12  = QR - PR
%   theta23  = PR - TWL
%   theta132 = QR - TWL | PR
%
% Inputs:
%
%   theta12Posterior  : nSamples x nYears OR nSamples x 1
%   theta23Posterior  : nSamples x nYears OR nSamples x 1
%   theta132Posterior : nSamples x nYears OR nSamples x 1
%
% nSamples = Bayesian posterior samples
%
% nYears = number of years
%
% For stationary posterior:
%
%   theta12Posterior  = 25005 x 1
%   theta23Posterior  = 25005 x 1
%   theta132Posterior = 25005 x 1
%
% The same posterior sample is used for every year.
%
% For nonstationary posterior:
%
%   theta12Posterior  = 25005 x 45
%   theta23Posterior  = 25005 x 45
%   theta132Posterior = 25005 x 45
%
% Each year uses its corresponding posterior column.
%
% Outputs:
%
%   MedianRP
%   LowerRP = 5th percentile
%   UpperRP = 95th percentile
%
% Dimensions:
%
%   nYears x nT x nT x nT
%
%==================================================================


%% ================================================================
% BASIC INFORMATION
%% ================================================================

nSamples = size(theta12Posterior,1);

nYears = max([ ...
    size(theta12Posterior,2), ...
    size(theta23Posterior,2), ...
    size(theta132Posterior,2)]);

nT = length(T);


fprintf('\n');
fprintf('============================================================\n');
fprintf(' BAYESIAN TRIVARIATE C-VINE JOINT RETURN PERIOD\n');
fprintf('============================================================\n');

fprintf('Mode                 : %s\n',upper(Mode));
fprintf('Copula               : %s\n',CopulaType);
fprintf('Posterior samples    : %d\n',nSamples);
fprintf('Number of years      : %d\n',nYears);
fprintf('Return periods       : ');

fprintf('%g ',T);

fprintf('\n');
fprintf('============================================================\n');


%% ================================================================
% CHECK COPULA POSTERIOR DIMENSIONS
%% ================================================================

if size(theta23Posterior,1) ~= nSamples

    error(['theta12Posterior and theta23Posterior have ', ...
           'different numbers of posterior samples.']);

end


if size(theta132Posterior,1) ~= nSamples

    error(['theta12Posterior and theta132Posterior have ', ...
           'different numbers of posterior samples.']);

end


%% ================================================================
% NUMBER OF YEARS FOR EACH COPULA POSTERIOR
%% ================================================================

nCol12  = size(theta12Posterior,2);
nCol23  = size(theta23Posterior,2);
nCol132 = size(theta132Posterior,2);


fprintf('\n');
fprintf('Copula posterior dimensions:\n');

fprintf('theta12  : %d x %d\n', ...
    nSamples,nCol12);

fprintf('theta23  : %d x %d\n', ...
    nSamples,nCol23);

fprintf('theta132 : %d x %d\n', ...
    nSamples,nCol132);


%% ================================================================
% CHECK CONSISTENCY
%% ================================================================

if ~(nCol12 == 1 || nCol12 == nYears)

    error(['theta12Posterior must have either 1 column ', ...
           'or %d columns.'],nYears);

end


if ~(nCol23 == 1 || nCol23 == nYears)

    error(['theta23Posterior must have either 1 column ', ...
           'or %d columns.'],nYears);

end


if ~(nCol132 == 1 || nCol132 == nYears)

    error(['theta132Posterior must have either 1 column ', ...
           'or %d columns.'],nYears);

end


%% ================================================================
% MARGINAL RETURN LEVELS
%% ================================================================

fprintf('\n');
fprintf('Calculating Bayesian marginal return levels...\n');


RL1 = computeReturnLevel_Bayes( ...
    T, ...
    best_fit1, ...
    params1, ...
    X);


RL2 = computeReturnLevel_Bayes( ...
    T, ...
    best_fit2, ...
    params2, ...
    X);


RL3 = computeReturnLevel_Bayes( ...
    T, ...
    best_fit3, ...
    params3, ...
    X);


%% ================================================================
% MARGINAL CDFS
%% ================================================================

fprintf('Calculating Bayesian marginal CDFs...\n');


U = computeCDF_Bayes( ...
    RL1, ...
    best_fit1, ...
    params1, ...
    X);


V = computeCDF_Bayes( ...
    RL2, ...
    best_fit2, ...
    params2, ...
    X);


W = computeCDF_Bayes( ...
    RL3, ...
    best_fit3, ...
    params3, ...
    X);


%% ================================================================
% CHECK MARGINAL DIMENSIONS
%% ================================================================

fprintf('\n');
fprintf('Marginal posterior dimensions:\n');

fprintf('U : %d x %d\n',size(U,1),size(U,2));
fprintf('V : %d x %d\n',size(V,1),size(V,2));
fprintf('W : %d x %d\n',size(W,1),size(W,2));


if size(U,1) ~= nSamples

    error(['Number of marginal posterior samples in U ', ...
           'does not match copula posterior samples.']);

end


if size(V,1) ~= nSamples

    error(['Number of marginal posterior samples in V ', ...
           'does not match copula posterior samples.']);

end


if size(W,1) ~= nSamples

    error(['Number of marginal posterior samples in W ', ...
           'does not match copula posterior samples.']);

end


%% ================================================================
% CHECK NUMBER OF YEARS IN MARGINALS
%% ================================================================

if size(U,2) ~= nYears

    error('U does not contain the required number of years.');

end


if size(V,2) ~= nYears

    error('V does not contain the required number of years.');

end


if size(W,2) ~= nYears

    error('W does not contain the required number of years.');

end


%% ================================================================
% LIMIT CDF VALUES
%% ================================================================

U = max(min(U,1-eps),eps);

V = max(min(V,1-eps),eps);

W = max(min(W,1-eps),eps);


%% ================================================================
% OUTPUT ARRAYS
%
% Dimensions:
%
%   year x T_PR x T_QR x T_TWL
%
%% ================================================================

MedianRP = NaN(nYears,nT,nT,nT);

LowerRP  = NaN(nYears,nT,nT,nT);

UpperRP  = NaN(nYears,nT,nT,nT);


%% ================================================================
% PARFOR PROGRESS MONITOR
%% ================================================================

D = parallel.pool.DataQueue;

afterEach(D,@(msg) fprintf('%s\n',msg));


fprintf('\n');
fprintf('============================================================\n');
fprintf(' STARTING PARALLEL BAYESIAN CALCULATION\n');
fprintf('============================================================\n');

fprintf('Workers will process years in parallel.\n');

fprintf('Progress is reported every 1000 posterior samples.\n');

fprintf('============================================================\n');


%% ================================================================
% PARALLEL LOOP OVER YEARS
%
% This is the correct place for PARFOR.
%
% Each year is independent.
%
%% ================================================================

parfor yearIndex = 1:nYears


    %% ============================================================
    % START YEAR MESSAGE
    %% ============================================================

    send(D,sprintf( ...
        '>>> STARTING YEAR %d / %d (%.1f%%)', ...
        yearIndex, ...
        nYears, ...
        100*yearIndex/nYears));


    %% ============================================================
    % SELECT COPULA POSTERIOR FOR CURRENT YEAR
    %
    % NONSTATIONARY:
    %
    %   25005 x 45
    %
    % use column yearIndex
    %
    % STATIONARY:
    %
    %   25005 x 1
    %
    % use column 1 for every year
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
    % LOCAL POSTERIOR RESULT
    %
    % posterior x T x T x T
    %% ============================================================

    RP_local = NaN( ...
        nSamples, ...
        nT, ...
        nT, ...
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
        % CHECK PARAMETERS
        %% ========================================================

        if ~isfinite(theta12) || ...
           ~isfinite(theta23) || ...
           ~isfinite(theta132)

            continue;

        end


        %% ========================================================
        % C-VINE PARAMETER MATRIX
        %
        % theta12  = QR - PR
        % theta23  = PR - TWL
        % theta132 = QR - TWL | PR
        %% ========================================================

        Theta = { ...
            theta12, theta23; ...
            theta132, []};


        %% ========================================================
        % RETURN PERIOD COMBINATIONS
        %% ========================================================

        for i = 1:nT

            %% PR return-period level

            F_PR = V(j,yearIndex);


            for k = 1:nT

                %% QR return-period level

                F_QR = U(j,yearIndex);


                for l = 1:nT

                    %% TWL return-period level

                    F_TWL = W(j,yearIndex);


                    %% =================================================
                    % Numerical limits
                    %% =================================================

                    F_QR  = max(min(F_QR,1-eps),eps);

                    F_PR  = max(min(F_PR,1-eps),eps);

                    F_TWL = max(min(F_TWL,1-eps),eps);


                    %% =================================================
                    % C12
                    %
                    % QR - PR
                    %% =================================================

                    C12 = copulacdf( ...
                        CopulaType, ...
                        [F_QR F_PR], ...
                        theta12);


                    %% =================================================
                    % C23
                    %
                    % PR - TWL
                    %% =================================================

                    C23 = copulacdf( ...
                        CopulaType, ...
                        [F_PR F_TWL], ...
                        theta23);


                    %% =================================================
                    % C13
                    %
                    % QR - TWL
                    %
                    % obtained by marginalizing PR
                    %% =================================================

                    C13 = vinecdf_fixed( ...
                        [F_QR 1 F_TWL], ...
                        A, ...
                        family, ...
                        Theta);


                    %% =================================================
                    % C123
                    %
                    % Full trivariate CDF
                    %% =================================================

                    C123 = vinecdf_fixed( ...
                        [F_QR F_PR F_TWL], ...
                        A, ...
                        family, ...
                        Theta);


                    %% =================================================
                    % JOINT EXCEEDANCE PROBABILITY
                    %% =================================================

                    switch upper(Mode)


                        %% ==============================================
                        % OR
                        %
                        % P(QR > q OR PR > p OR TWL > t)
                        %
                        % = 1 - C123
                        %% ==============================================

                        case 'OR'

                            P = 1 - C123;


                        %% ==============================================
                        % AND
                        %
                        % P(QR > q AND PR > p AND TWL > t)
                        %
                        % = 1-F_QR-F_PR-F_TWL
                        %   +C12+C13+C23-C123
                        %% ==============================================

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


                    %% =================================================
                    % Numerical protection
                    %% =================================================

                    P = max(P,eps);

                    P = min(P,1);


                    %% =================================================
                    % JOINT RETURN PERIOD
                    %% =================================================

                    RP_local(j,i,k,l) = 1/P;


                end

            end

        end


        %% ========================================================
        % POSTERIOR PROGRESS
        %
        % Print every 1000 posterior samples.
        %% ========================================================

        if mod(j,1000) == 0 || j == nSamples

            send(D,sprintf( ...
                '    Year %d/%d : posterior %d/%d (%.1f%%)', ...
                yearIndex, ...
                nYears, ...
                j, ...
                nSamples, ...
                100*j/nSamples));

        end


    end


    %% ============================================================
    % BAYESIAN UNCERTAINTY
    %
    % 50th percentile = Median
    % 5th percentile  = Lower
    % 95th percentile = Upper
    %% ============================================================

    MedianYear = squeeze( ...
        median(RP_local,1,'omitnan'));


    LowerYear = squeeze( ...
        prctile(RP_local,5,1));


    UpperYear = squeeze( ...
        prctile(RP_local,95,1));


    %% ============================================================
    % STORE YEAR RESULT
    %% ============================================================

    MedianRP(yearIndex,:,:,:) = MedianYear;

    LowerRP(yearIndex,:,:,:) = LowerYear;

    UpperRP(yearIndex,:,:,:) = UpperYear;


    %% ============================================================
    % YEAR COMPLETE
    %% ============================================================

    send(D,sprintf( ...
        '<<< COMPLETED YEAR %d / %d', ...
        yearIndex, ...
        nYears));


end


%% ================================================================
% FINAL MESSAGE
%% ================================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf(' BAYESIAN TRIVARIATE CALCULATION COMPLETED\n');
fprintf('============================================================\n');

fprintf('Years completed      : %d\n',nYears);

fprintf('Posterior samples    : %d\n',nSamples);

fprintf('Return-period levels : %d\n',nT);

fprintf('Output dimensions    : %d x %d x %d x %d\n', ...
    size(MedianRP,1), ...
    size(MedianRP,2), ...
    size(MedianRP,3), ...
    size(MedianRP,4));

fprintf('============================================================\n');


end