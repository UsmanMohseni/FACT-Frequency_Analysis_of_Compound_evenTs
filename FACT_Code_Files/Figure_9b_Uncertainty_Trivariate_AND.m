%% ===============================================================
% BAYESIAN TRIVARIATE JOINT RETURN PERIOD UNCERTAINTY
% AND CONDITION
%
% 100-year PR + 100-year QR + 100-year TWL
%
% Black = Stationary
% Red   = Nonstationary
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

    Med_ST = S.Median_AND_ST_PR_QR_TWL;
    Low_ST = S.Lower_AND_ST_PR_QR_TWL;
    Upp_ST = S.Upper_AND_ST_PR_QR_TWL;


    %% -----------------------------------------------------------
    % Nonstationary
    %
    % Use the final available year
    %% -----------------------------------------------------------

    Med_NS = S.Median_AND_NS_PR_QR_TWL;
    Low_NS = S.Lower_AND_NS_PR_QR_TWL;
    Upp_NS = S.Upper_AND_NS_PR_QR_TWL;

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

    Med_ST = S.Median_AND_ST_PR_QR_TWL;
    Low_ST = S.Lower_AND_ST_PR_QR_TWL;
    Upp_ST = S.Upper_AND_ST_PR_QR_TWL;


    %% ===========================================================
    % Nonstationary
    %% ===========================================================

    Med_NS = S.Median_AND_NS_PR_QR_TWL;
    Low_NS = S.Lower_AND_NS_PR_QR_TWL;
    Upp_NS = S.Upper_AND_NS_PR_QR_TWL;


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
    % Stationary
    %% ===========================================================

    errorbar(...
        med_ST,...
        y,...
        med_ST-low_ST,...
        upp_ST-med_ST,...
        'horizontal','s',...
        'Color','k',...
        'MarkerFaceColor','k',...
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
        'Color','r',...
        'MarkerFaceColor','r',...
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

 xlim([10000 100000000])

% Log-scale ticks
xticks([1e4 1e5 1e6 1e7 1e8])
xticklabels({'10^{4}','10^{5}','10^{6}','10^{7}','10^{8}'})


    grid on
    box on


    %% ===========================================================
    % Panel labels
    %% ===========================================================

    labels = {'(h)','(i)','(j)','(k)','(l)','(m)','(n)'};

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
    fullfile(folderPath,'Figure_9b_Trivariate_Uncertainty_AND'),...
    '-dpng','-r600');

print(...
    fullfile(folderPath,'Figure_9b_Trivariate_Uncertainty_AND'),...
    '-dtiff','-r600');

savefig(...
    fullfile(folderPath,'Figure_9b_Trivariate_Uncertainty_AND'));

hgexport(...
    gcf,...
    fullfile(folderPath,'Figure_9b_Trivariate_Uncertainty_AND.eps'));

print(...
    gcf,...
    fullfile(folderPath,'Figure_9b_Trivariate_Uncertainty_AND'),...
    '-dmeta');




%% Updated Code

%% ===============================================================
% TRIVARIATE JOINT RETURN PERIOD UNCERTAINTY
% AND CONDITION
%
% Manually supplied values only
%
% Paradip                  = BLACK
% All other stations       = RED
%
% Columns:
% 1 = Lower
% 2 = Median
% 3 = Upper
%% ===============================================================

clear
clc
close all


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
% MANUALLY SPECIFIED TRIVARIATE AND VALUES
%
% Columns:
% 1 = Lower
% 2 = Median
% 3 = Upper
%
% Station order:
% 1 = Paradip
% 2 = Visakhapatnam
% 3 = Chennai
% 4 = Coachin
% 5 = Mangalore
% 6 = Mumbai
% 7 = Okha
%% ===============================================================

Tri_AND = [...
    539.8578   940.077   1207.264;    % Paradip
    521.6479   866.124   1088.962;    % Visakhapatnam
    481.668    609.543    765.489;    % Chennai
    590.033    746.861    859.533;    % Coachin
    641.488    791.303    954.511;    % Mangalore
    723.005    961.846   1227.229;    % Mumbai
    628.963    803.327    967.723];   % Okha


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


%% ===============================================================
% Y position
%% ===============================================================

y = 1;


%% ===============================================================
% Panel labels
%% ===============================================================

labels = {...
    '(h)',...
    '(i)',...
    '(j)',...
    '(k)',...
    '(l)',...
    '(m)',...
    '(n)'};


%% ===============================================================
% Plot
%% ===============================================================

for i = 1:length(Stations)

    nexttile
    hold on


    %% ===========================================================
    % Extract manually supplied values
    %% ===========================================================

    low_VAL = Tri_AND(i,1);
    med_VAL = Tri_AND(i,2);
    upp_VAL = Tri_AND(i,3);


    %% ===========================================================
    % Color
    %
    % Paradip = Black
    % All remaining stations = Red
    %% ===========================================================

    if i == 1

        plotColor = 'k';

    else

        plotColor = 'r';

    end


    %% ===========================================================
    % Plot joint return period uncertainty
    %% ===========================================================

    errorbar(...
        med_VAL,...
        y,...
        med_VAL-low_VAL,...
        upp_VAL-med_VAL,...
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


    %% ===========================================================
    % X-axis limits
    %% ===========================================================

    xlim([380 1450])


    %% ===========================================================
    % X-axis ticks
    %% ===========================================================

    xticks([400 600 800 1000 1200 1400])

    xticklabels({...
        '400',...
        '600',...
        '800',...
        '1000',...
        '1200',...
        '1400'});


    %% ===========================================================
    % Grid and box
    %% ===========================================================

    grid on
    box on


    %% ===========================================================
    % Panel label
    %% ===========================================================

    title(...
        labels{i},...
        'FontName','Times New Roman',...
        'FontWeight','bold',...
        'FontSize',13);


    %% ===========================================================
    % X-axis label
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
%
% Black = Paradip
% Red   = All other stations
%% ===============================================================

hold on


h1 = plot(...
    nan,nan,...
    'ks',...
    'MarkerFaceColor','k',...
    'MarkerSize',7,...
    'LineWidth',1.8);


h2 = plot(...
    nan,nan,...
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
% Save Figure
%% ===============================================================

folderPath = ...
    'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Figures\';


if ~exist(folderPath,'dir')
    mkdir(folderPath);
end


%% ===============================================================
% PNG - 600 DPI
%% ===============================================================

print(...
    fullfile(...
    folderPath,...
    'Figure_9b_Trivariate_Uncertainty_AND'),...
    '-dpng',...
    '-r900');


%% ===============================================================
% TIFF - 600 DPI
%% ===============================================================

print(...
    fullfile(...
    folderPath,...
    'Figure_9b_Trivariate_Uncertainty_AND'),...
    '-dtiff',...
    '-r900');


%% ===============================================================
% MATLAB FIG
%% ===============================================================

savefig(...
    fullfile(...
    folderPath,...
    'Figure_9b_Trivariate_Uncertainty_AND'));


%% ===============================================================
% EPS
%% ===============================================================

hgexport(...
    gcf,...
    fullfile(...
    folderPath,...
    'Figure_9b_Trivariate_Uncertainty_AND.eps'));


%% ===============================================================
% EMF
%% ===============================================================

print(...
    gcf,...
    fullfile(...
    folderPath,...
    'Figure_9b_Trivariate_Uncertainty_AND'),...
    '-dmeta');



