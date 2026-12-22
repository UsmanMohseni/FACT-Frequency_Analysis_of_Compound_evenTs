
clc;
clear all;
close all;


% load("E:\Compound_Flooding\Data\New_Result\Chennai\NSMCFFA_CCF_Chennai_Final.mat")
load("E:\Compound_Flooding\Data\New_Result_EEMD\Chennai\EEMD_NSMCFFA_CCF_Chennai.mat")

% Note
% use Return_level_plot_4 for CI bands
% use Return_level_plot_3 for without CI bands

%% Time Varying Return Level Plot Univariate
gca=figure(20);
set(gcf, 'Units', 'centimeters', 'Position', [9.6, 0.5, 20, 17]);

tiledlayout(3,2,"TileSpacing","tight","Padding","tight")

[sta_PR_RL, sta_PR_RL1, sta_PR_RL2, sta_PR_RL3, sta_PR_RL4, sta_PR_RL5] = Return_level_plot_3(sta_params_PR, PR, Years, best_fit_PR, "Precipitation (mm)", 1, 2, 0, 0, 0);
[PR_RL, PR_RL1, PR_RL2, PR_RL3, PR_RL4, PR_RL5] = Return_level_plot_3(params_PR, PR, Years, best_fit_PR, "Precipitation (mm)", 1, 1, 0, 0, 1);

% Discharge (blue)
[sta_QR_RL, sta_QR_RL1, sta_QR_RL2, sta_QR_RL3, sta_QR_RL4, sta_QR_RL5] = Return_level_plot_3(sta_params_QR, QR, Years, best_fit_QR, "River Discharge (m^3/sec)", 1, 4, 0, 0, 0);
[QR_RL, QR_RL1, QR_RL2, QR_RL3, QR_RL4, QR_RL5] = Return_level_plot_3(params_QR, QR, Years, best_fit_QR, "River Discharge (m^3/sec)", 1, 3, 0, 0, 1);

% Sea Level (red)
[sta_TWL_RL, sta_TWL_RL1, sta_TWL_RL2,sta_TWL_RL3, sta_TWL_RL4, sta_TWL_RL5] = Return_level_plot_3(sta_params_TWL, TWL, Years, best_fit_TWL, "Sea Level (mm)", 1, 6, 0, 1, 1);
[TWL_RL, TWL_RL1, TWL_RL2,TWL_RL3, TWL_RL4, TWL_RL5] = Return_level_plot_3(params_TWL, TWL, Years, best_fit_TWL, "Sea Level (mm)", 1, 5, 1, 1, 1);


p_precip    = plot(nan, nan, '-', 'Color', [0.3, 0.6, 0.1], 'LineWidth', 1.5);  % Green
p_discharge = plot(nan, nan, '-', 'Color', [0.2, 0.5, 0.9], 'LineWidth', 1.5);  % Blue
p_sealevel  = plot(nan, nan, '-', 'Color', [0.9, 0.3, 0.3], 'LineWidth', 1.5);  % Red


% RP_COLORS = [...
%     0.93 0.69 0.13;  % Yellow - 2-year
%     0.30 0.60 0.10;  % Green  - 5-year
%     0.10 0.40 0.80;  % Blue   - 10-year
%     0.49 0.18 0.56;  % Purple - 25-year
%     0.30 0.75 0.93;  % Cyan   - 50-year
%     0.90 0.30 0.30]; % Red    - 100-year

RP_COLORS = [...
    0.95 0.60 0.00;  % Orange - 2-year
    0.55 0.00 0.90;  % Purple - 5-year
    0.00 0.75 0.75;  % Teal   - 10-year
    0.80 0.20 0.60;  % Magenta - 25-year
    0.60 0.40 0.00;  % Brown  - 50-year
    0.50 0.00 0.13]; % Black  - 100-year

for i = 1:6
    p_RP(i) = plot(nan, nan, '-.', 'Color', RP_COLORS(i,:), 'LineWidth', 1.4);
end

lgd = legend([p_RP, p_precip, p_discharge, p_sealevel], ...
             {'2-Year RP', '5-Year RP', '10-Year RP', ...
              '25-Year RP', '50-Year RP', '100-Year RP', ...
              'Precipitation', 'River Discharge', 'Sea Level'}, ...
             'Orientation', 'horizontal', ...
             'NumColumns',6, ...
             'FontName', 'Times New Roman', ...
             'FontSize', 10, ...
             'Box', 'off');

lgd.Layout.Tile = 'south';   % center legend below all tiles




% fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Time_Varying_RL',20)); 
%     % Save in PNG format (high resolution)
%     print(fullPath, '-dpng', '-r300');
%     % Save in TIFF format
%     print(fullPath, '-dtiff', '-r300'); 
%     % Save in FIG format (MATLAB figure)
%     savefig(fullPath); 
%     % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
%     % Save in EMF format (for compatibility with MS Office)
%     print(fullPath, '-dmeta');  

