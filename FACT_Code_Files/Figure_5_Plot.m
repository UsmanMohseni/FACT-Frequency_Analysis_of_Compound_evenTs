clc
clear
close all

load("E:\Compound_Flooding\Data\New_Result\Okha\NSMCFFA_CCF_Okha_Final.mat")


% === Create main figure ===
fig = figure('Name','Figure 5: Univariate_RL_RP', ...
             'NumberTitle','off', ...
             'Color','w', ...
             'Units', 'centimeters', 'Position', [1, 1, 20, 17]);

t = tiledlayout(fig, 3, 2, 'TileSpacing','compact', 'Padding','compact');

% === Subplots ===
nexttile
Figure_5_Sta_P(sta_params_PR,best_fit_PR,Time,'RL (Precipitation mm)');

nexttile
Figure_5_Non_Sta_P(params_PR,best_fit_PR,Time,'RL (Precipitation mm)');

nexttile
Figure_5_Sta_Q(sta_params_QR,best_fit_QR,Time,'RL (River Discharge m^3/sec)');

nexttile
  Figure_5_Non_Sta_Q(sta_params_QR,best_fit_QR,Time,'RL (River Discharge m^3/sec)');
%  Figure_5_Non_Sta_Q(params_QR,best_fit_QR,Time,'RL (River Discharge m^3/sec)');

nexttile
Figure_5_Sta_SL(sta_params_TWL,best_fit_TWL,Time,'RL (Sea Level mm)');

nexttile
Figure_5_Non_Sta_SL(sta_params_TWL,best_fit_TWL,Time,'RL (Sea Level mm)');
%  Figure_5_Non_Sta_SL(params_TWL,best_fit_TWL,Time,'RL (Sea Level mm)');



folderPath = 'E:\Compound_Flooding\NSMCFFA_CF_Paper\Figure_5\';  

if ~exist(folderPath, 'dir'), mkdir(folderPath); end
print(fullfile(folderPath, 'Figure_5_Okha'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_5_Okha'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Figure_5_Okha'));
hgexport(gcf, fullfile(folderPath, 'Figure_5_Okha.eps'));
print(gcf, fullfile(folderPath, 'Figure_5_Okha'), '-dmeta');


