%% ========================================================================
% Figure : 100-Year OR Joint Return Period
% Bayesian Median and 90% Credible Interval
% Stationary (Top Row) & Nonstationary (Bottom Row)
% Each subplot has its own Y-axis
%% ========================================================================

clear
clc
close all

%% Folder

% folder = "E:\Compound_Flooding\Data\Code_Files_New";

folder = "E:\Compound_Flooding\Data\New_Result_EEMD\Chennai";


%% Read Excel Files

T5  = readtable(fullfile(folder,'ReturnPeriod_100_5_Percentile.xlsx'));
T50 = readtable(fullfile(folder,'ReturnPeriod_100_50_Percentile.xlsx'));
T95 = readtable(fullfile(folder,'ReturnPeriod_100_95_Percentile.xlsx'));

%% Years

Year = T50.Year;

% If Year is only an index, uncomment below
% Year = (1981:1981+height(T50)-1)';

%% Variable Names

%% Variable Names (AND Joint Return Period)

Titles = {'PR-QR','PR-TWL','QR-TWL','PR-QR-TWL'};

NSname = {...
    'JRP_PR_QR_AND_NS',...
    'JRP_PR_TWL_AND_NS',...
    'JRP_QR_TWL_AND_NS',...
    'Tri_AND_NS'};

Sname = {...
    'JRP_PR_QR_AND_S',...
    'JRP_PR_TWL_AND_S',...
    'JRP_QR_TWL_AND_S',...
    'Tri_AND_S'};

%% ========================================================================
% Figure
%% ========================================================================

figure('Units','centimeters',...
       'Position',[2 2 25 12],...
       'Color','w');

tiledlayout(2,4,...
    'TileSpacing','compact',...
    'Padding','compact');

%% ========================================================================
% FIRST ROW : STATIONARY
%% ========================================================================

for k = 1:4

    nexttile
    hold on
    box on

    %% Credible Interval

    hS_CI = fill([Year; flipud(Year)],...
                 [T5.(Sname{k}); flipud(T95.(Sname{k}))],...
                 [0.85 0.85 0.85],...
                 'EdgeColor','none',...
                 'FaceAlpha',0.60);

    %% Median

    hS = plot(Year,...
              T50.(Sname{k}),...
              'k-',...
              'LineWidth',2.5);

    %% Individual Y-axis

%     ymin = min(T5.(Sname{k}));
%     ymax = max(T95.(Sname{k}));
% 
%     pad = 0.08*(ymax-ymin);
% 
%     if pad==0
%         pad=max(abs(ymax)*0.05,1);
%     end
% 
%     ylim([ymin-pad ymax+pad])

    xlim([Year(1) Year(end)])

    title(['(' char(96+k) ') ' Titles{k}],...
        'FontWeight','bold')

    xlabel('Year')

    if k==1
        ylabel('Stationary OR Joint Return Period (years)')
    end

    grid on

    set(gca,...
        'FontName','Times New Roman',...
        'FontSize',11,...
        'LineWidth',1,...
        'TickDir','out');

end

%% ========================================================================
% SECOND ROW : NONSTATIONARY
%% ========================================================================

for k = 1:4

    nexttile
    hold on
    box on

    %% Credible Interval

    hNS_CI = fill([Year; flipud(Year)],...
                  [T5.(NSname{k}); flipud(T95.(NSname{k}))],...
                  [0.75 0.88 1],...
                  'EdgeColor','none',...
                  'FaceAlpha',0.60);

    %% Median

    hNS = plot(Year,...
               T50.(NSname{k}),...
               'b-',...
               'LineWidth',2.5);

    %% Individual Y-axis

% ymin = min(T5.(Sname{k}),[],'omitnan');
% ymax = max(T95.(Sname{k}),[],'omitnan');
% 
%     pad = 0.08*(ymax-ymin);
% 
%     if pad==0
%         pad=max(abs(ymax)*0.05,1);
%     end
% 
%     ylim([ymin-pad ymax+pad])

    xlim([Year(1) Year(end)])

    title(['(' char(100+k) ') ' Titles{k}],...
        'FontWeight','bold')

    xlabel('Year')

    if k==1
        ylabel('Nonstationary OR Joint Return Period (years)')
    end

    grid on

    set(gca,...
        'FontName','Times New Roman',...
        'FontSize',11,...
        'LineWidth',1,...
        'TickDir','out');

end

%% ========================================================================
% Legend
%% ========================================================================

lgd = legend([hS_CI hS hNS_CI hNS],...
    {'Stationary 90% CI',...
     'Stationary Median',...
     'Nonstationary 90% CI',...
     'Nonstationary Median'},...
    'Orientation','horizontal',...
    'NumColumns',4,...
    'Location','southoutside');

lgd.Box = 'off';
lgd.FontName = 'Times New Roman';
lgd.FontSize = 11;

%% ========================================================================
% Row Labels
%% ========================================================================

annotation('textbox',...
    [0.005 0.70 0.03 0.15],...
    'String','Stationary',...
    'Rotation',90,...
    'EdgeColor','none',...
    'HorizontalAlignment','center',...
    'FontName','Times New Roman',...
    'FontWeight','bold',...
    'FontSize',13);

annotation('textbox',...
    [0.005 0.22 0.03 0.20],...
    'String','Nonstationary',...
    'Rotation',90,...
    'EdgeColor','none',...
    'HorizontalAlignment','center',...
    'FontName','Times New Roman',...
    'FontWeight','bold',...
    'FontSize',13);

%% ========================================================================
% Export
%% ========================================================================

set(gcf,'PaperPositionMode','auto');

print(gcf,...
      fullfile(folder,'Figure_100yr_AND_JRP_CredibleIntervals'),...
      '-dtiff',...
      '-r600');
