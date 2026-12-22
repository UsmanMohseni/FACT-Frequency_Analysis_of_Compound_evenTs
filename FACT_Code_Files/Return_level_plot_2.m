function [RL, RL1, RL2, RL3, RL4, RL5] = Return_level_plot_2(params, AMS, YEAR_Range, best_fit, Label, no, no1, no2, no3, no4)
%==========================================================================
% Return_level_plot_1
% Plots 6 return periods (2, 5, 10, 25, 50, 100 years) for non-stationary models
% with multiple covariates
%
% Inputs:
%   params     : cell array of parameter samples or fitted values (multi-covariate)
%   AMS        : annual maxima series
%   YEAR_Range : vector of years (x-axis)
%   best_fit   : distribution type ('gev','gp','gamma','lognormal')
%   Label      : y-axis label
%   no         : not used here (kept for compatibility)
%   no1, no2, no3, no4 : control title, legend, xlabel, ylabel
%
% Outputs:
%   RL, RL1, RL2, RL3, RL4, RL5 : Return level series for each return period
%==========================================================================

% ---- Setup ----
Return_Period = [2; 5; 10; 25; 50; 100];
COLOR = [0.9290 0.6940 0.1250; 0 0.5 0; 0 0.4470 0.7410; 0.3010 0.7450 0.9330; 0.4940 0.1840 0.5560; 0.8500 0.3250 0.0980];
LINESTYLE = {'--','--','--','--','--','--'};
LINEWIDTH = 2;

set(gcf, 'Color', 'white');
nexttile;
hold on;

% ---- Parameter extraction ----
switch lower(best_fit)
    case 'gev'
        shape = params{1};
        scale_t = params{2};
        mu_t = params{3};
        X1 = mean(shape); X2 = mean(scale_t); X3 = mean(mu_t);
        for i = 1:length(Return_Period)
            RLtemp = gevinv(1 - 1/Return_Period(i), X1, exp(X2), X3);
            plot(YEAR_Range, RLtemp, LINESTYLE{i}, 'Color', COLOR(i,:), 'LineWidth', LINEWIDTH);
            RL_all{i} = RLtemp;
        end

    case 'gp'
        shape = params{1};
        scale_t = params{2};
        X1 = mean(shape); X2 = mean(scale_t);
        for i = 1:length(Return_Period)
            RLtemp = gpinv(1 - 1/Return_Period(i), X1, exp(X2));
            plot(YEAR_Range, RLtemp, LINESTYLE{i}, 'Color', COLOR(i,:), 'LineWidth', LINEWIDTH);
            RL_all{i} = RLtemp;
        end

    case 'gamma'
        shape = params{1};
        scale_t = params{2};
        X1 = mean(shape); X2 = mean(scale_t);
        for i = 1:length(Return_Period)
            RLtemp = gaminv(1 - 1/Return_Period(i), exp(X1), exp(X2));
            plot(YEAR_Range, RLtemp, LINESTYLE{i}, 'Color', COLOR(i,:), 'LineWidth', LINEWIDTH);
            RL_all{i} = RLtemp;
        end

    case 'lognormal'
        shape = params{1};
        scale_t = params{2};
        X1 = mean(shape); X2 = mean(scale_t);
        for i = 1:length(Return_Period)
            RLtemp = logninv(1 - 1/Return_Period(i), X1, exp(X2));
            plot(YEAR_Range, RLtemp, LINESTYLE{i}, 'Color', COLOR(i,:), 'LineWidth', LINEWIDTH);
            RL_all{i} = RLtemp;
        end
end

% ---- Plot AMS data ----
plot(YEAR_Range, AMS, ':k', 'LineWidth', 1.5);

% ---- Titles ----
if no1 == 1
    title('Non-Stationary', 'FontWeight', 'bold');
elseif no1 == 2
    title('Stationary', 'FontWeight', 'bold');
end

% ---- Labels ----
if no3 == 1
    xlabel('Year', 'FontName', 'Times New Roman', 'FontSize', 12);
end
if no4 == 1
    ylabel(Label, 'FontName', 'Times New Roman', 'FontSize', 12);
end

% ---- Legend ----
if no2 == 1
    legendEntries = {'Data', '2-Year RP', '5-Year RP', ...
                     '10-Year RP', '25-Year RP', ...
                     '50-Year RP', '100-Year RP'};
    hLegend = legend(legendEntries, 'Location', 'southoutside', 'Orientation', 'horizontal');
    set(hLegend, 'FontSize', 9, 'FontName', 'Times New Roman');
end

% ---- Axis Formatting ----
xlim([min(YEAR_Range) max(YEAR_Range) + 80]); % Extend future years visually
ylim([min(AMS)*0.9 max(cellfun(@max, RL_all))*1.05]);
grid on;
box on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 11, 'LineWidth', 1);

% ---- Output ----
[RL, RL1, RL2, RL3, RL4, RL5] = deal(RL_all{1}, RL_all{2}, RL_all{3}, RL_all{4}, RL_all{5}, RL_all{6});

end
