function [RL, RL1, RL2, RL3, RL4, RL5] = Return_level_plot_1(params, AMS, YEAR_Range, best_fit, Label, no, no1, no2, no3, no4)
%==========================================================================
% Return_level_plot
% Plots 6 return periods (2, 5, 10, 25, 50, 100 years) with CI shading
%
% Inputs:
%   params     : cell array of sampled parameters
%   AMS        : annual maxima series
%   YEAR_Range : vector of years
%   best_fit   : 'gev', 'gp', 'gamma', or 'lognormal'
%   Label      : y-axis label
%   no         : show CI bands (1=yes, 0=no)
%   no1, no2, no3, no4 : control title, legend, xlabel, ylabel
%
% Outputs:
%   RL, RL1, RL2, RL3, RL4, RL5 : Return level series for each period
%==========================================================================

% ---- Colors ----
COLOR = [0.5 0 0; 0 0.5 0; 0.9290 0.6940 0.1250; 0 0.4470 0.7410; 0.4940 0.1840 0.5560; 0.3010 0.7450 0.9330];
band_color = [1 0.8 0.8; 0.8 1 0.8; 1 1 0.8; 0.8 0.9 1; 0.9 0.8 1; 0.8 1 1];
Return_Period = [2; 5; 10; 25; 50; 100];

% ---- Figure setup ----
set(gcf, 'Color', 'white');
set(gca, 'Color', 'white');
nexttile
hold on

X_fit = YEAR_Range;
RL_all = cell(1, length(Return_Period));

% ---- Distribution Handling ----
switch best_fit
    case 'gev'
        shape = params{1};
        scale_t = params{2};
        mu_t = params{3};
        X1 = mean(shape); X2 = mean(scale_t); X3 = mean(mu_t);
        X1_95 = prctile(shape,95); X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95); X2_05 = prctile(scale_t,5);
        X3_95 = prctile(mu_t,95); X3_05 = prctile(mu_t,5);

        for i = 1:length(Return_Period)
            RLtemp = gevinv(1 - 1/Return_Period(i), X1, exp(X2), X3);
            CI_05 = gevinv(1 - 1/Return_Period(i), X1_05, exp(X2_05), X3_05);
            CI_95 = gevinv(1 - 1/Return_Period(i), X1_95, exp(X2_95), X3_95);
            if no == 1
                fill([X_fit'; flipud(X_fit')], [CI_05; flipud(CI_95)], band_color(i,:), 'EdgeColor', 'none', 'FaceAlpha', 0.35);
            end
            plot(X_fit, RLtemp, 'Color', COLOR(i,:), 'LineWidth', 2);
            RL_all{i} = RLtemp;
        end

    case 'gp'
        shape = params{1};
        scale_t = params{2};
        X1 = mean(shape); X2 = mean(scale_t);
        X1_95 = prctile(shape,95); X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95); X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = gpinv(1 - 1/Return_Period(i), X1, exp(X2));
            CI_05 = gpinv(1 - 1/Return_Period(i), X1_05, exp(X2_05));
            CI_95 = gpinv(1 - 1/Return_Period(i), X1_95, exp(X2_95));
            if no == 1
                fill([X_fit'; flipud(X_fit')], [CI_05; flipud(CI_95)], band_color(i,:), 'EdgeColor', 'none', 'FaceAlpha', 0.35);
            end
            plot(X_fit, RLtemp, 'Color', COLOR(i,:), 'LineWidth', 2);
            RL_all{i} = RLtemp;
        end

    case 'gamma'
        shape = params{1};
        scale_t = params{2};
        X1 = mean(shape); X2 = mean(scale_t);
        X1_95 = prctile(shape,95); X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95); X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = gaminv(1 - 1/Return_Period(i), exp(X1), exp(X2));
            CI_05 = gaminv(1 - 1/Return_Period(i), exp(X1_05), exp(X2_05));
            CI_95 = gaminv(1 - 1/Return_Period(i), exp(X1_95), exp(X2_95));
            if no == 1
                fill([X_fit'; flipud(X_fit')], [CI_05; flipud(CI_95)], band_color(i,:), 'EdgeColor', 'none', 'FaceAlpha', 0.35);
            end
            plot(X_fit, RLtemp, 'Color', COLOR(i,:), 'LineWidth', 2);
            RL_all{i} = RLtemp;
        end

    case 'lognormal'
        shape = params{1};
        scale_t = params{2};
        X1 = mean(shape); X2 = mean(scale_t);
        X1_95 = prctile(shape,95); X1_05 = prctile(shape,5);
        X2_95 = prctile(scale_t,95); X2_05 = prctile(scale_t,5);

        for i = 1:length(Return_Period)
            RLtemp = logninv(1 - 1/Return_Period(i), X1, exp(X2));
            CI_05 = logninv(1 - 1/Return_Period(i), X1_05, exp(X2_05));
            CI_95 = logninv(1 - 1/Return_Period(i), X1_95, exp(X2_95));
            if no == 1
                fill([X_fit'; flipud(X_fit')], [CI_05; flipud(CI_95)], band_color(i,:), 'EdgeColor', 'none', 'FaceAlpha', 0.35);
            end
            plot(X_fit, RLtemp, 'Color', COLOR(i,:), 'LineWidth', 2);
            RL_all{i} = RLtemp;
        end
end

% ---- Plot AMS ----
plot(YEAR_Range, AMS, 'Color', [0 0 1], 'LineWidth', 3);
hold on

% ---- Titles & Labels ----
if no1 == 1
    title('Non-Stationary');
elseif no1 == 2
    title('Stationary');
end

if no2 == 1
    hLegend = legend({'2-yr CI','2-yr RL','5-yr CI','5-yr RL','10-yr CI','10-yr RL', ...
                      '25-yr CI','25-yr RL','50-yr CI','50-yr RL','100-yr CI','100-yr RL','AMS'}, ...
                      'Location','southoutside','Orientation','horizontal');
    set(hLegend, 'Position', [0.038 0.020 0.915 0.024]);
end

if no3 == 1
    xlabel('Year');
end
if no4 == 1
    ylabel(Label);
end

% ---- Axes Settings ----
xlim([min(X_fit) max(X_fit)]);
ylim([0 max(RL_all{6}) * 1.2]);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 12);

% ---- Outputs ----
[RL, RL1, RL2, RL3, RL4, RL5] = deal(RL_all{1}, RL_all{2}, RL_all{3}, RL_all{4}, RL_all{5}, RL_all{6});

end
