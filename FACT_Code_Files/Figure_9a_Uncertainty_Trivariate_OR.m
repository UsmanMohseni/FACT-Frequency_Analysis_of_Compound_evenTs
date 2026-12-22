%% ===============================================================
% BAYESIAN TRIVARIATE JOINT RETURN PERIOD UNCERTAINTY
% OR CONDITION
%
% 100-year PR + 100-year QR + 100-year TWL
%
% Paradip       = Black
% Other stations = Red
%% ===============================================================

clear
clc
close all


%% ===============================================================
% Folder
%% ===============================================================

folder = 'E:\Compound_Flooding\Data\Code_Files_New';


%% ===============================================================
% Stations
%% ===============================================================

Stations = {...
    'Paradip',...
    'Visakhapatnam',...
    'Chennai',...
    'Coachin',...
    'Mangalore',...
    'Mumbai',...
    'Okha'};


%% ===============================================================
% Find global limits
%% ===============================================================

xmin = inf;
xmax = -inf;

for i = 1:length(Stations)

    file = fullfile(folder,...
        [Stations{i} '_Trivariate_JRP_Results.mat']);

    if ~isfile(file)
        warning('File not found: %s',file);
        continue
    end

    S = load(file);

    %% -----------------------------------------------------------
    % Stationary
    %% -----------------------------------------------------------

    Med_ST = S.Median_OR_ST_PR_QR_TWL;
    Low_ST = S.Lower_OR_ST_PR_QR_TWL;
    Upp_ST = S.Upper_OR_ST_PR_QR_TWL;


    %% -----------------------------------------------------------
    % Nonstationary
    %
    % Use the final available year
    %% -----------------------------------------------------------

    Med_NS = S.Median_OR_NS_PR_QR_TWL;
    Low_NS = S.Lower_OR_NS_PR_QR_TWL;
    Upp_NS = S.Upper_OR_NS_PR_QR_TWL;

    yNS = size(Med_NS,1);


    %% -----------------------------------------------------------
    % 100-year PR + QR + TWL
    %
    % Index 6 = 100-year return period
    %% -----------------------------------------------------------

    med_ST = squeeze(Med_ST(end,6,6,6));
    low_ST = squeeze(Low_ST(end,6,6,6));
    upp_ST = squeeze(Upp_ST(end,6,6,6));

    med_NS = squeeze(Med_NS(yNS,6,6,6));
    low_NS = squeeze(Low_NS(yNS,6,6,6));
    upp_NS = squeeze(Upp_NS(yNS,6,6,6));


    %% -----------------------------------------------------------
    % Global limits
    %% -----------------------------------------------------------

    vals = [low_ST upp_ST low_NS upp_NS];

    vals = vals(isfinite(vals) & vals > 0);

    if ~isempty(vals)

        xmin = min(xmin,min(vals));
        xmax = max(xmax,max(vals));

    end

end


%% ===============================================================
% Figure
%% ===============================================================

figure(...
    'Color','w',...
    'Units','centimeters',...
    'Position',[12.7 0.873 10 25]);


tiledlayout(7,1,...
    'TileSpacing','compact',...
    'Padding','compact');


y = 1;


%% ===============================================================
% Plot
%% ===============================================================

for i = 1:length(Stations)

    nexttile
    hold on


    %% -----------------------------------------------------------
    % File
    %% -----------------------------------------------------------

    file = fullfile(folder,...
        [Stations{i} '_Trivariate_JRP_Results.mat']);


    if ~isfile(file)

        text(0.5,0.5,'File not found',...
            'Units','normalized',...
            'HorizontalAlignment','center',...
            'FontName','Times New Roman',...
            'FontSize',11);

        axis off

        continue

    end


    S = load(file);


    %% ===========================================================
    % Stationary
    %% ===========================================================

    Med_ST = S.Median_OR_ST_PR_QR_TWL;
    Low_ST = S.Lower_OR_ST_PR_QR_TWL;
    Upp_ST = S.Upper_OR_ST_PR_QR_TWL;


    %% ===========================================================
    % Nonstationary
    %% ===========================================================

    Med_NS = S.Median_OR_NS_PR_QR_TWL;
    Low_NS = S.Lower_OR_NS_PR_QR_TWL;
    Upp_NS = S.Upper_OR_NS_PR_QR_TWL;


    %% -----------------------------------------------------------
    % Stationary year
    %% -----------------------------------------------------------

    yST = size(Med_ST,1);


    %% -----------------------------------------------------------
    % Nonstationary final year
    %% -----------------------------------------------------------

    yNS = size(Med_NS,1);


    %% ===========================================================
    % Extract 100-year / 100-year / 100-year
    %% ===========================================================

    med_ST = squeeze(Med_ST(yST,6,6,6));
    low_ST = squeeze(Low_ST(yST,6,6,6));
    upp_ST = squeeze(Upp_ST(yST,6,6,6));


    med_NS = squeeze(Med_NS(yNS,6,6,6));
    low_NS = squeeze(Low_NS(yNS,6,6,6));
    upp_NS = squeeze(Upp_NS(yNS,6,6,6));


    %% ===========================================================
    % COLOR LOGIC
    %
    % Paradip        = BLACK
    % Other stations = RED
    %% ===========================================================

    if strcmp(Stations{i},'Paradip')

        plotColor = 'k';

    else

        plotColor = 'r';

    end


    %% ===========================================================
    % Stationary
    %% ===========================================================

    errorbar(...
        med_ST,...
        y,...
        med_ST-low_ST,...
        upp_ST-med_ST,...
        'horizontal','s',...
        'Color',plotColor,...
        'MarkerFaceColor',plotColor,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);


    %% ===========================================================
    % Nonstationary
    %% ===========================================================

    errorbar(...
        med_NS,...
        y,...
        med_NS-low_NS,...
        upp_NS-med_NS,...
        'horizontal','s',...
        'Color',plotColor,...
        'MarkerFaceColor',plotColor,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);


    %% ===========================================================
    % Formatting
    %% ===========================================================

    set(gca,...
        'YTick',y,...
        'YTickLabel',{'P-Q-SL'},...
        'FontName','Times New Roman',...
        'FontSize',12,...
        'LineWidth',1.2,...
        'XScale','log');


    %% -----------------------------------------------------------
    % Automatic common x limits
    %% -----------------------------------------------------------

    xlim([33 36])


    grid on
    box on


    %% ===========================================================
    % Panel labels
    %% ===========================================================

    labels = {'(a)','(b)','(c)','(d)','(e)','(f)','(g)'};

    title(labels{i},...
        'FontName','Times New Roman',...
        'FontWeight','bold',...
        'FontSize',13);


    %% ===========================================================
    % X-axis
    %% ===========================================================

    if i ~= length(Stations)

        set(gca,'XTickLabel',[]);

    else

        xlabel(...
            'Joint Return Period (years)',...
            'FontName','Times New Roman',...
            'FontSize',12,...
            'FontWeight','bold');

    end

end


%% ===============================================================
% Legend
%% ===============================================================

hold on


h1 = plot(nan,nan,...
    'ks',...
    'MarkerFaceColor','k',...
    'MarkerSize',7,...
    'LineWidth',1.8);


h2 = plot(nan,nan,...
    'rs',...
    'MarkerFaceColor','r',...
    'MarkerSize',7,...
    'LineWidth',1.8);


lgd = legend(...
    [h1 h2],...
    {'Stationary','Nonstationary'},...
    'Orientation','horizontal',...
    'Location','southoutside');


set(lgd,...
    'Box','off',...
    'FontName','Times New Roman',...
    'FontSize',12);


%% ===============================================================
% Save
%% ===============================================================

folderPath = ...
    'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Figures\';


if ~exist(folderPath,'dir')
    mkdir(folderPath);
end


print(...
    fullfile(folderPath,'Figure_9a_Trivariate_Uncertainty_OR'),...
    '-dpng','-r900');

print(...
    fullfile(folderPath,'Figure_9a_Trivariate_Uncertainty_OR'),...
    '-dtiff','-r900');

savefig(...
    fullfile(folderPath,'Figure_9a_Trivariate_Uncertainty_OR'));

hgexport(...
    gcf,...
    fullfile(folderPath,'Figure_9a_Trivariate_Uncertainty_OR.eps'));

print(...
    gcf,...
    fullfile(folderPath,'Figure_9a_Trivariate_Uncertainty_OR'),...
    '-dmeta');


