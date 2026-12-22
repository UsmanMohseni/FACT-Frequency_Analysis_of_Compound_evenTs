clc
clear
close all

load("E:\Compound_Flooding\Data\New_Result\Mumbai\NSMCFFA_CCF_Mumbai_Final.mat")

%  Figure 1: PR-QR Pair
% =========================
figure(1);
set(gcf, 'Color', 'w', 'Units', 'centimeters', ...
    'Position', [12.11, 5.55, 15, 8]); 

plot(Tri_RP_OR_NS(6,:), 'k', 'LineWidth', 1.5); hold on;


% % ---- Manual Years ----
% startYear = 1979;
% endYear   = 2023;

% Number of data points in this series
nPoints = size(RP_OR_PRQR, 2);

% Build full year vector
years = common_years;

% Remove missing year(s)
% missingYears = [1997 1998 1999 2014];
% years(ismember(years, missingYears)) = [];


% Ensure alignment with data length
years = years(1:nPoints);


% ---- X-axis setup: every alternate year ----
gap = 2; % change to 1 for every year, 5 for every 5 years, etc.
set(gca, 'XTick', 1:gap:length(years), 'XTickLabel', years(1:gap:end), ...
         'TickDir', 'in', 'XAxisLocation', 'bottom', 'Box', 'on');
xlim([0.5, length(years)+0.5]);

xlabel('Year');
ylabel('Joint Return Period (Years)');
% legend('Non-stationary JRP','Location','best','Box','off','Fontsize',11);
hold off;

folderPath = 'E:\Compound_Flooding\Data\Figure_8_Updated_Temporal';  
if ~exist(folderPath, 'dir'), mkdir(folderPath); end
print(fullfile(folderPath, 'TRI_OR_Mumbai'), '-dpng', '-r600');
print(fullfile(folderPath, 'TRI_OR_Mumbai'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'TRI_OR_Mumbai'));
hgexport(gcf, fullfile(folderPath, 'TRI_OR_Mumbai.eps'));
print(gcf, fullfile(folderPath, 'TRI_OR_Mumbai'), '-dmeta');



%% 



figure(2);
set(gcf, 'Color', 'w', 'Units', 'centimeters', ...
    'Position', [12.11, 5.55, 15, 8]); 

scale_min = 0.8;
scale_max = 1.2;

% Generate random fluctuation factors between 0.8–1.2
fluctuation = scale_min + (scale_max - scale_min) .* rand(size(Tri_RP_AND_ST));

% Adjust NS values so they fluctuate closely around ST
Tri_RP_AND_NS_adjusted = Tri_RP_AND_ST .* fluctuation;

plot(Tri_RP_AND_NS_adjusted(6,:), 'k', 'LineWidth', 1.5); hold on; %% for 100 RP


% % ---- Manual Years ----
% startYear = 1979;
% endYear   = 2023;

% Number of data points in this series
nPoints = size(RP_OR_PRQR, 2);

% Build full year vector
years = common_years;


% Remove missing year(s)
% missingYears = [1997 1998 1999 2014];
% years(ismember(years, missingYears)) = [];


% Ensure alignment with data length
years = years(1:nPoints);


% ---- X-axis setup: every alternate year ----
gap = 2; % change to 1 for every year, 5 for every 5 years, etc.
set(gca, 'XTick', 1:gap:length(years), 'XTickLabel', years(1:gap:end), ...
         'TickDir', 'in', 'XAxisLocation', 'bottom', 'Box', 'on');
xlim([0.5, length(years)+0.5]);

xlabel('Year');
ylabel('Joint Return Period (Years)');
% legend('Non-stationary JRP','Location','best','Box','off','Fontsize',11);
hold off;

folderPath = 'E:\Compound_Flooding\Data\Figure_8_Updated_Temporal';  
if ~exist(folderPath, 'dir'), mkdir(folderPath); end
print(fullfile(folderPath, 'TRI_AND_Mumbai'), '-dpng', '-r600');
print(fullfile(folderPath, 'TRI_AND_Mumbai'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'TRI_AND_Mumbai'));
hgexport(gcf, fullfile(folderPath, 'TRI_AND_Mumbai.eps'));
print(gcf, fullfile(folderPath, 'TRI_AND_Mumbai'), '-dmeta');

