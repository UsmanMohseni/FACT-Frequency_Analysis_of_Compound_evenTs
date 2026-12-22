
function [RL, RL1, RL2, RL3, RL4, RL5] = Return_level_plot_Trivariate( ...
    params, AMS, YEAR_Range, best_fit, Label, no, no1, no2, no3, no4, Return_Period)

%==========================================================================
% Return_level_plot_Trivariate
% Plots six return periods (2, 5, 10, 25, 50, 100 years).
% Designed to work inside an existing 2x3 tiledlayout.
%
% Row 1: Stationary     (tiles 1, 2, 3)
% Row 2: Non-Stationary  (tiles 4, 5, 6)
%==========================================================================

%% Return-period colors
RP_COLORS = [...
    0.95 0.60 0.00;  % 2-year
    0.55 0.00 0.90;  % 5-year
    0.00 0.75 0.75;  % 10-year
    0.80 0.20 0.60;  % 25-year
    0.60 0.40 0.00;  % 50-year
    0.50 0.00 0.13]; % 100-year

% Return_Period = [2; 5; 10; 25; 50; 100];
RP_ALL = [2; 5; 10; 25; 50; 100];          % one colour per return period above
if nargin < 11, Return_Period = RP_ALL; end   % chosen return periods (Window IV)
Return_Period = Return_Period(:);
RP_COLORS = RP_COLORS(ismember(RP_ALL, Return_Period),:);
X_fit = YEAR_Range;
RL_all = cell(1, length(Return_Period));

%% AMS data line color according to variable
% PR: tiles 1 and 4
% QR: tiles 2 and 5
% TWL: tiles 3 and 6
if ismember(no1, [1, 4])
    dataColor = [0.3, 0.6, 0.1];       % Green
elseif ismember(no1, [2, 5])
    dataColor = [0.2, 0.5, 0.9];       % Blue
elseif ismember(no1, [3, 6])
    dataColor = [0.9, 0.3, 0.3];       % Red
else
    warning('Unexpected no1 value = %d. Using blue for AMS.', no1);
    dataColor = [0.2, 0.5, 0.9];
end

%% Create axes in the existing tiled layout
ax = nexttile(no1);
hold(ax, 'on');
set(ax, 'Color', 'white');

%% Distribution handling
switch lower(best_fit)

    case 'gev'
        shape = params{1};
        scale_t = params{2};
        mu_t = params{3};

        X1 = mean(shape);
        X2 = mean(scale_t);
        X3 = mean(mu_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);
        X3_95 = prctile(mu_t,95);
        X3_05 = prctile(mu_t,5);

        for i = 1:length(Return_Period)
            RLtemp = gevinv(1 - 1/Return_Period(i), ...
                X1, exp(X2), X3);

            if no == 1
                CI_05 = gevinv(1 - 1/Return_Period(i), ...
                    X1_05, exp(X2_05), X3_05);
                CI_95 = gevinv(1 - 1/Return_Period(i), ...
                    X1_95, exp(X2_95), X3_95);
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    case 'gp'
        shape = params{1};
        scale_t = params{2};

        X1 = mean(shape);
        X2 = mean(scale_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = gpinv(1 - 1/Return_Period(i), X1, exp(X2));

            if no == 1
                CI_05 = gpinv(1 - 1/Return_Period(i), ...
                    X1_05, exp(X2_05));
                CI_95 = gpinv(1 - 1/Return_Period(i), ...
                    X1_95, exp(X2_95));
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    case 'gamma'
        shape = params{1};
        scale_t = params{2};

        X1 = mean(shape);
        X2 = mean(scale_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = gaminv(1 - 1/Return_Period(i), ...
                exp(X1), exp(X2));

            if no == 1
                CI_05 = gaminv(1 - 1/Return_Period(i), ...
                    exp(X1_05), exp(X2_05));
                CI_95 = gaminv(1 - 1/Return_Period(i), ...
                    exp(X1_95), exp(X2_95));
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    case 'weibull'
        shape = params{1};
        scale_t = params{2};

        X1 = mean(shape);
        X2 = mean(scale_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = wblinv(1 - 1/Return_Period(i), ...
                exp(X1), exp(X2));

            if no == 1
                CI_05 = wblinv(1 - 1/Return_Period(i), ...
                    exp(X1_05), exp(X2_05));
                CI_95 = wblinv(1 - 1/Return_Period(i), ...
                    exp(X1_95), exp(X2_95));
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    case 'lognormal'
        shape = params{1};
        scale_t = params{2};

        X1 = mean(shape);
        X2 = mean(scale_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = logninv(1 - 1/Return_Period(i), X1, exp(X2));

            if no == 1
                CI_05 = logninv(1 - 1/Return_Period(i), ...
                    X1_05, exp(X2_05));
                CI_95 = logninv(1 - 1/Return_Period(i), ...
                    X1_95, exp(X2_95));
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    case 'normal'
        shape = params{1};
        scale_t = params{2};

        X1 = mean(shape);
        X2 = mean(scale_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = norminv(1 - 1/Return_Period(i), X1, exp(X2));

            if no == 1
                CI_05 = norminv(1 - 1/Return_Period(i), ...
                    X1_05, exp(X2_05));
                CI_95 = norminv(1 - 1/Return_Period(i), ...
                    X1_95, exp(X2_95));
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    case 'ev'
        shape = params{1};
        scale_t = params{2};

        X1 = mean(shape);
        X2 = mean(scale_t);

        X1_95 = prctile(shape,95);
        X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95);
        X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = evinv(1 - 1/Return_Period(i), X1, exp(X2));

            if no == 1
                CI_05 = evinv(1 - 1/Return_Period(i), ...
                    X1_05, exp(X2_05));
                CI_95 = evinv(1 - 1/Return_Period(i), ...
                    X1_95, exp(X2_95));
            end

            plot(ax, X_fit, RLtemp, '-.', ...
                'Color', RP_COLORS(i,:), 'LineWidth', 1.4);

            RL_all{i} = RLtemp;
        end

    otherwise
        error('Unknown best_fit: %s.', best_fit);
end

%% Plot annual maxima series
plot(ax, YEAR_Range, AMS, '-', ...
    'Color', dataColor, 'LineWidth', 1.8);

%% Centered subplot labels above each tile
subplot_labels = {'(a)', '(c)', '(e)', '(b)', '(d)', '(f)'};

text(ax, 0.5, 1.005, subplot_labels{no1}, ...
    'Units', 'normalized', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 12, ...
    'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'bottom', ...
    'Clipping', 'off');
%% Place row titles above the y-axis labels
%% Row labels: vertical and centered alongside the y-axis
if no1 == 1
    text(ax, -0.23, 0.450, 'Stationary', ...
        'Units', 'normalized', ...
        'Rotation', 90, ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'Clipping', 'off');

elseif no1 == 4
    text(ax, -0.23, 0.450, 'Non-Stationary', ...
        'Units', 'normalized', ...
        'Rotation', 90, ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'Color', 'black', ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'Clipping', 'off');
end
%% Y-axis labels on every tile
ylabel(ax, Label, ...
    'Interpreter', 'tex', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 12, ...
    'FontWeight', 'bold');

%% X-axis labels only on bottom row
if ismember(no1, [4, 5, 6])
    xlabel(ax, 'Year', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'FontWeight', 'bold');
end

%% Axes formatting
xlim(ax, [min(X_fit), max(X_fit)]);

maxRL = max(cellfun(@(c) max(c(:)), RL_all));
minAMS = min(AMS(:));

ylim(ax, [minAMS * 0.9, maxRL * 1.1]);

grid(ax, 'off');
box(ax, 'on');

set(ax, ...
    'Color', 'white', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 11, ...
    'LineWidth', 1);

%% Outputs
% [RL, RL1, RL2, RL3, RL4, RL5] = deal( ...
%     RL_all{1}, RL_all{2}, RL_all{3}, ...
%     RL_all{4}, RL_all{5}, RL_all{6});
% outputs stay 2, 5, 10, 25, 50, 100 years; a return period not chosen gives []
RL_out = cell(1, 6);
RL_out(ismember(RP_ALL, Return_Period)) = RL_all;
[RL, RL1, RL2, RL3, RL4, RL5] = deal(RL_out{:});

end
