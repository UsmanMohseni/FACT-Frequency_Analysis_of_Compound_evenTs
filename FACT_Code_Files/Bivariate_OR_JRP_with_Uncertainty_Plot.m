
%% ===============================================================
% Bayesian Bivariate JRP Uncertainty
% OR Condition | P-Q Pair Only
% All Six Marginal Return Periods
% Selected Location: Handia
%
% Black = Stationary
% Red   = Nonstationary
%% ===============================================================

clc;
clear;
close all;

%% Folder and selected station

% folder = 'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_1_CFPF\Results_Handia';
folder = 'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_2_CNCCE\Results';

Station = 'Galveston';

file = fullfile(folder,[Station '_JRP_Uncertainty.xlsx']);

%% Return periods

RP_levels = [2 5 10 25 50 100];

nRP = numel(RP_levels);

%% Figure settings

fontName = 'Times New Roman';
fontSize = 11;

cStat = [0 0 0];
cNS   = [0.8 0.10 0.10];

%% ===============================================================
% Read stationary data
%% ===============================================================

Med_PR_QR = readmatrix(file,'Sheet','OR_Median_PR_QR_ST');

Low_PR_QR = readmatrix(file,'Sheet','OR_Lower_PR_QR_ST');

Upp_PR_QR = readmatrix(file,'Sheet','OR_Upper_PR_QR_ST');

%% ===============================================================
% Read nonstationary data
%% ===============================================================

Med_PR_QR_NS = readmatrix(file,'Sheet','OR_Median_PR_QR_NS');

Low_PR_QR_NS = readmatrix(file,'Sheet','OR_Lower_PR_QR_NS');

Upp_PR_QR_NS = readmatrix(file,'Sheet','OR_Upper_PR_QR_NS');

%% ===============================================================
% Determine global x-axis limits
%% ===============================================================

allValues = [...
    diag(Med_PR_QR(1:nRP,1:nRP)); ...
    diag(Low_PR_QR(1:nRP,1:nRP)); ...
    diag(Upp_PR_QR(1:nRP,1:nRP)); ...
    diag(Med_PR_QR_NS(1:nRP,1:nRP)); ...
    diag(Low_PR_QR_NS(1:nRP,1:nRP)); ...
    diag(Upp_PR_QR_NS(1:nRP,1:nRP))];

allValues = allValues(isfinite(allValues) & allValues>0);

if isempty(allValues)
    error('No valid positive JRP uncertainty values found.');
end

xmin = 10^floor(log10(min(allValues)));
xmax = 10^ceil(log10(max(allValues)));

if xmin == xmax
    xmin = xmin/2;
    xmax = xmax*2;
end

%% ===============================================================
% Create figure
%% ===============================================================

fig = figure('Color','w',...
    'Units','centimeters',...
    'Position',[2 2 8 19],...
    'NumberTitle','off',...
    'Name',sprintf('Bivariate P-Q JRP Uncertainty - %s',Station));

nRows = 6;
nCols = 1;

tl = tiledlayout(fig,nRows,nCols,...
    'TileSpacing','compact',...
    'Padding','compact');

%% ===============================================================
% Plot all six return periods
%% ===============================================================

for r = 1:nRP

    ax = nexttile(tl);

    hold(ax,'on');
    box(ax,'on');

    %% Stationary estimates

    med_ST = Med_PR_QR(r,r);
    low_ST = Low_PR_QR(r,r);
    upp_ST = Upp_PR_QR(r,r);

    %% Nonstationary estimates

    med_NS = Med_PR_QR_NS(r,r);
    low_NS = Low_PR_QR_NS(r,r);
    upp_NS = Upp_PR_QR_NS(r,r);

    %% Plot stationary uncertainty

    if all(isfinite([med_ST low_ST upp_ST])) && ...
            med_ST>0 && low_ST>0 && upp_ST>0 && ...
            low_ST<=med_ST && upp_ST>=med_ST

        errorbar(ax,...
            med_ST,1,...
            med_ST-low_ST,...
            upp_ST-med_ST,...
            'horizontal','s',...
            'Color',cStat,...
            'MarkerFaceColor',cStat,...
            'MarkerSize',7,...
            'LineWidth',1.8,...
            'CapSize',10);

    else
        warning('Invalid stationary estimate at RP=%g.',RP_levels(r));
    end

    %% Plot nonstationary uncertainty

    if all(isfinite([med_NS low_NS upp_NS])) && ...
            med_NS>0 && low_NS>0 && upp_NS>0 && ...
            low_NS<=med_NS && upp_NS>=med_NS

        errorbar(ax,...
            med_NS,1.7,...
            med_NS-low_NS,...
            upp_NS-med_NS,...
            'horizontal','s',...
            'Color',cNS,...
            'MarkerFaceColor',cNS,...
            'MarkerSize',7,...
            'LineWidth',1.8,...
            'CapSize',10);

    else
        warning('Invalid nonstationary estimate at RP=%g.',RP_levels(r));
    end

    %% Formatting

    set(ax,...
        'YTick',[1 1.7],...
        'YTickLabel',{'S','NS'},...
        'FontName',fontName,...
        'FontSize',fontSize,...
        'LineWidth',1.1,...
        'TickDir','out',...
        'XScale','log');

    if mod(r,2) == 1
    yticks([1 1.7]);
    yticklabels({'S','NS'});
else
    yticks([1 1.7]);
    yticklabels([]);
end

    xlim(ax,[xmin xmax]);
    ylim(ax,[0.5 2.2]);

    grid(ax,'on');
    box(ax,'on');

    ax.GridAlpha = 0.15;

    %% Panel title

%     panelLetter = char('a'+r-1);
% 
%     title(ax,sprintf('(%c) %g-year marginal RP',...
%         panelLetter,RP_levels(r)),...
%         'FontName',fontName,...
%         'FontSize',fontSize+1,...
%         'FontWeight','bold');

panelLetter = char('a' + r - 1);

title(ax, sprintf('(%c)', panelLetter), ...
    'FontName', fontName, ...
    'FontSize', fontSize+1, ...
    'FontWeight', 'bold');

    %% X-axis label

    if r > 5

        xlabel(ax,'Joint Return Period (Years)',...
            'FontName',fontName,...
            'FontSize',fontSize,...
            'FontWeight','bold');

    end

end

%% ===============================================================
% Shared legend
%% ===============================================================

% axLegend = axes('Parent',fig,...
%     'Position',[0 0 1 1],...
%     'Visible','off');
% 
% hold(axLegend,'on');
% 
% h1 = plot(axLegend,nan,nan,'ks',...
%     'MarkerFaceColor','k',...
%     'MarkerSize',7,...
%     'LineWidth',1.8);
% 
% h2 = plot(axLegend,nan,nan,'rs',...
%     'MarkerFaceColor','r',...
%     'MarkerSize',7,...
%     'LineWidth',1.8);
% 
% lgd = legend(axLegend,[h1 h2],...
%     {'Stationary','Nonstationary'},...
%     'Orientation','horizontal',...
%     'Location','southoutside');
% 
% set(lgd,...
%     'Box','off',...
%     'FontName',fontName,...
%     'FontSize',fontSize);

%% ===============================================================
% Save figures
%% ===============================================================

folderPath = ...
    'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_1_CFPF\Results_Handia\';

if ~exist(folderPath,'dir')
    mkdir(folderPath);
end

fileName = fullfile(folderPath,...
    sprintf('Bivariate_JRP_Uncertainty_OR_PQ_%s',Station));

exportgraphics(fig,[fileName '.png'],'Resolution',600);
exportgraphics(fig,[fileName '.tif'],'Resolution',600);


savefig(fig,[fileName '.fig']);

fprintf('\nCompleted: P-Q OR-JRP uncertainty for %s.\n',Station);