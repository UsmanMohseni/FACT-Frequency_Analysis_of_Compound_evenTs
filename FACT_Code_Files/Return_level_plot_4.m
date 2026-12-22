function [RL, RL1, RL2, RL3, RL4, RL5] = Return_level_plot_4(params, AMS, YEAR_Range, best_fit, Label, no, no1, no2, no3, no4)
%========================================================================== 
% Return_level_plot_3
% Plots 6 return periods (2, 5, 10, 25, 50, 100 years) in non-stationary mode
% with solid AMS data line color-coded by tile index (first 2, next 2, last 2).
% ...
%==========================================================================

RP_COLORS = [
    0.95 0.60 0.00;  % Orange - 2-year
    0.55 0.00 0.90;  % Purple - 5-year
    0.00 0.75 0.75;  % Teal   - 10-year
    0.80 0.20 0.60;  % Magenta - 25-year
    0.60 0.40 0.00;  % Brown  - 50-year
    0.50 0.00 0.13]; % Black  - 100-year

Return_Period = [2; 5; 10; 25; 50; 100];
X_fit = YEAR_Range;
RL_all = cell(1, length(Return_Period));

% ---- AMS Data Line Color by Tile ----
if ismember(no1, [1, 2])
    dataColor = [0.3, 0.6, 0.1];    % Green (tiles 1–2)
elseif ismember(no1, [3, 4])
    dataColor = [0.2, 0.5, 0.9];    % Blue (tiles 3–4)
elseif ismember(no1, [5, 6])
    dataColor = [0.9, 0.3, 0.3];    % Red (tiles 5–6)
else
    disp(['⚠️ Warning: Unexpected no1 value = ', num2str(no1)]);
    dataColor = [0.2, 0.5, 0.9];
end

% ---- Figure setup ----
set(gcf, 'Color', 'white');
set(gca, 'Color', 'white');
nexttile
hold on

% We'll collect plot handles for legend
p = gobjects(6,1);
ciPatchHandles = gobjects(6,1);

% ---- Distribution Handling & CI plotting ----
switch lower(best_fit)
    case 'gev'
        shape = params{1}; scale_t = params{2}; mu_t = params{3};
        % If parameters are time-varying vectors, use them directly. If they are
        % samples (MCMC) then current code used mean; keep that behavior but
        % allow vector output if input is vector.
        % Compute central estimate
        X1 = mean(shape,1);   % if shape is samples x time -> mean over samples -> vector
        X2 = mean(scale_t,1);
        X3 = mean(mu_t,1);
        % 5th and 95th percentiles (over samples) -> might be scalars or vectors
        X1_95 = prctile(shape,95,1); X1_05 = prctile(shape,5,1);
        X2_95 = prctile(scale_t,95,1); X2_05 = prctile(scale_t,5,1);
        X3_95 = prctile(mu_t,95,1); X3_05 = prctile(mu_t,5,1);

        for i = 1:length(Return_Period)
            rp = Return_Period(i);
            % RL central estimate: works if X1/X2/X3 are scalar or vector
            RLtemp = gevinv(1 - 1/rp, X1, exp(X2), X3);
            RL_all{i} = RLtemp;

            % Compute CI bounds if requested
            if no == 1
                CI_low  = gevinv(1 - 1/rp, X1_05, exp(X2_05), X3_05);
                CI_high = gevinv(1 - 1/rp, X1_95, exp(X2_95), X3_95);
                % Make sure CI_low/high are vectors of same length as X_fit
                if isscalar(CI_low)
                    CI_low = CI_low * ones(size(X_fit));
                    CI_high = CI_high * ones(size(X_fit));
                end
                % Create patch between CI_low and CI_high
                x_patch = [X_fit(:) ; flipud(X_fit(:))];
                y_patch = [CI_low(:) ; flipud(CI_high(:))];
                ciPatchHandles(i) = fill(x_patch, y_patch, RP_COLORS(i,:), ...
                    'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility','off');
            end

            p(i) = plot(X_fit, RLtemp, '-.', 'Color', RP_COLORS(i,:), 'LineWidth', 1.4);
        end

    case 'gp'
        shape = params{1}; scale_t = params{2};
        X1 = mean(shape,1); X2 = mean(scale_t,1);
        X1_95 = prctile(shape,95,1); X1_05 = prctile(shape,5,1);
        X2_95 = prctile(scale_t,95,1); X2_05 = prctile(scale_t,5,1);

        for i = 1:length(Return_Period)
            rp = Return_Period(i);
            RLtemp = gpinv(1 - 1/rp, X1, exp(X2));
            RL_all{i} = RLtemp;

            if no == 1
                CI_low  = gpinv(1 - 1/rp, X1_05, exp(X2_05));
                CI_high = gpinv(1 - 1/rp, X1_95, exp(X2_95));
                if isscalar(CI_low)
                    CI_low = CI_low * ones(size(X_fit));
                    CI_high = CI_high * ones(size(X_fit));
                end
                x_patch = [X_fit(:) ; flipud(X_fit(:))];
                y_patch = [CI_low(:) ; flipud(CI_high(:))];
                ciPatchHandles(i) = fill(x_patch, y_patch, RP_COLORS(i,:), ...
                    'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility','off');
            end

            p(i) = plot(X_fit, RLtemp, '-.', 'Color', RP_COLORS(i,:), 'LineWidth', 1.4);
        end

    case 'gamma'
        shape = params{1}; scale_t = params{2};
        X1 = mean(shape,1); X2 = mean(scale_t,1);
        X1_95 = prctile(shape,95,1); X1_05 = prctile(shape,5,1);
        X2_95 = prctile(scale_t,95,1); X2_05 = prctile(scale_t,5,1);

        for i = 1:length(Return_Period)
            rp = Return_Period(i);
            RLtemp = gaminv(1 - 1/rp, exp(X1), exp(X2));
            RL_all{i} = RLtemp;

            if no == 1
                CI_low  = gaminv(1 - 1/rp, exp(X1_05), exp(X2_05));
                CI_high = gaminv(1 - 1/rp, exp(X1_95), exp(X2_95));
                if isscalar(CI_low)
                    CI_low = CI_low * ones(size(X_fit));
                    CI_high = CI_high * ones(size(X_fit));
                end
                x_patch = [X_fit(:) ; flipud(X_fit(:))];
                y_patch = [CI_low(:) ; flipud(CI_high(:))];
                ciPatchHandles(i) = fill(x_patch, y_patch, RP_COLORS(i,:), ...
                    'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility','off');
            end

            p(i) = plot(X_fit, RLtemp, '-.', 'Color', RP_COLORS(i,:), 'LineWidth', 1.4);
        end

    case 'lognormal'
        shape = params{1}; scale_t = params{2};
        X1 = mean(shape,1); X2 = mean(scale_t,1);
        X1_95 = prctile(shape,95,1); X1_05 = prctile(shape,5,1);
        X2_95 = prctile(scale_t,95,1); X2_05 = prctile(scale_t,5,1);

        for i = 1:length(Return_Period)
            rp = Return_Period(i);
            RLtemp = logninv(1 - 1/rp, X1, exp(X2));
            RL_all{i} = RLtemp;

            if no == 1
                CI_low  = logninv(1 - 1/rp, X1_05, exp(X2_05));
                CI_high = logninv(1 - 1/rp, X1_95, exp(X2_95));
                if isscalar(CI_low)
                    CI_low = CI_low * ones(size(X_fit));
                    CI_high = CI_high * ones(size(X_fit));
                end
                x_patch = [X_fit(:) ; flipud(X_fit(:))];
                y_patch = [CI_low(:) ; flipud(CI_high(:))];
                ciPatchHandles(i) = fill(x_patch, y_patch, RP_COLORS(i,:), ...
                    'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility','off');
            end

            p(i) = plot(X_fit, RLtemp, '-.', 'Color', RP_COLORS(i,:), 'LineWidth', 1.4);
        end

    otherwise
        error('Unknown best_fit: %s. Use ''gev'', ''gp'', ''gamma'' or ''lognormal''.', best_fit);
end

% ---- Plot AMS (solid data line) ----
pData = plot(YEAR_Range, AMS, '-', 'Color', dataColor, 'LineWidth', 1.8);

% ---- Titles & Labels ----
if no1 == 1
    title('Non-Stationary', 'FontWeight', 'bold');
elseif no1 == 2
    title('Stationary', 'FontWeight', 'bold');
end

% Only add ylabel for left column tiles (1,3,5)
if any(no1 == [2,4,6])  % I think you intended left column --> 1,3,5
    ylabel(Label, 'FontName', 'Times New Roman', 'FontSize', 12);
end

% xlabel for all bottom row tiles if needed
if no3 == 1
    xlabel('Year', 'FontName', 'Times New Roman', 'FontSize', 12);
end

% ---- Legend ----
if no2 == 1
    legendHandles = [pData; p(:)]; % pData first, then the six RP lines
    legendLabels = [{'Data'}, {'2-Year RP'}, {'5-Year RP'}, {'10-Year RP'}, {'25-Year RP'}, {'50-Year RP'}, {'100-Year RP'}];
    hLegend = legend(legendHandles, legendLabels, 'Location', 'southoutside', 'Orientation', 'horizontal');
    set(hLegend, 'FontSize', 9, 'FontName', 'Times New Roman', 'Box', 'off');
end

% ---- Axes ----
xlim([min(X_fit) max(X_fit)]);
maxRL = max(cellfun(@(c) max(c(:)), RL_all));
minAMS = min(AMS(:));
% avoid negative lower bound if AMS can be zero/negative
ylim([min(minAMS * 0.9, min(cellfun(@(c) min(c(:)), RL_all))) , maxRL * 1.1]);
grid on; box on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 11, 'LineWidth', 1);

% ---- Outputs ----
[RL, RL1, RL2, RL3, RL4, RL5] = deal(RL_all{1}, RL_all{2}, RL_all{3}, RL_all{4}, RL_all{5}, RL_all{6});

end
