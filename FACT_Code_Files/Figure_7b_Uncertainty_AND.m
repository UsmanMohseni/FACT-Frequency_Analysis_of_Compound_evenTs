%% ===============================================================
% Bayesian Joint Return Period Uncertainty
% AND Condition
% 100-Year Marginal Event
% Selected Pairs:
% Black = Stationary
% Red   = Nonstationary
%% ===============================================================

clear
clc
close all

%% Folder

folder='E:\Compound_Flooding\Data\New_Result_EEMD';

%% Stations

Stations={...
    'Paradip',...
    'Visakhapatnam',...
    'Chennai',...
    'Coachin',...
    'Mangalore',...
    'Mumbai',...
    'Okha'};

%% ===============================================================
% Find Global Limits
%% ===============================================================

xmin=inf;
xmax=-inf;

for i=1:length(Stations)

    file=fullfile(folder,...
        Stations{i},...
        [Stations{i} '_JRP_Uncertainty.xlsx']);

    %% Stationary

    Low_PR_QR=readmatrix(file,'Sheet','AND_Lower_PR_QR_ST');
    Low_PR_TWL=readmatrix(file,'Sheet','AND_Lower_PR_TWL_ST');
    Low_QR_TWL=readmatrix(file,'Sheet','AND_Lower_QR_TWL_ST');

    Upp_PR_QR=readmatrix(file,'Sheet','AND_Upper_PR_QR_ST');
    Upp_PR_TWL=readmatrix(file,'Sheet','AND_Upper_PR_TWL_ST');
    Upp_QR_TWL=readmatrix(file,'Sheet','AND_Upper_QR_TWL_ST');

    vals=[...
        Low_PR_QR(6,6) Upp_PR_QR(6,6)...
        Low_PR_TWL(6,6) Upp_PR_TWL(6,6)...
        Low_QR_TWL(6,6) Upp_QR_TWL(6,6)];

    xmin=min(xmin,min(vals));
    xmax=max(xmax,max(vals));

end

%% ===============================================================
% Figure
%% ===============================================================

figure('Color','w',...
    'Units','centimeters',...
    'Position',[12.7,0.873,10,25]);

tiledlayout(7,1,...
    'TileSpacing','compact',...
    'Padding','compact');

y=[1.25 2 2.75];

%% ===============================================================
% Plot
%% ===============================================================

for i=1:length(Stations)

    nexttile
    hold on

    file=fullfile(folder,...
        Stations{i},...
        [Stations{i} '_JRP_Uncertainty.xlsx']);

    %% Read

    Med_PR_QR=readmatrix(file,'Sheet','AND_Median_PR_QR_ST');
    Med_PR_TWL=readmatrix(file,'Sheet','AND_Median_PR_TWL_ST');
    Med_QR_TWL=readmatrix(file,'Sheet','AND_Median_QR_TWL_ST');

    Low_PR_QR=readmatrix(file,'Sheet','AND_Lower_PR_QR_ST');
    Low_PR_TWL=readmatrix(file,'Sheet','AND_Lower_PR_TWL_ST');
    Low_QR_TWL=readmatrix(file,'Sheet','AND_Lower_QR_TWL_ST');

    Upp_PR_QR=readmatrix(file,'Sheet','AND_Upper_PR_QR_ST');
    Upp_PR_TWL=readmatrix(file,'Sheet','AND_Upper_PR_TWL_ST');
    Upp_QR_TWL=readmatrix(file,'Sheet','AND_Upper_QR_TWL_ST');

    %% Default colours

    c1='r';
    c2='r';
    c3='r';

    %% Black pairs

    if strcmp(Stations{i},'Paradip') || strcmp(Stations{i},'Coachin')
        c1='k';
    end

    if strcmp(Stations{i},'Paradip') || strcmp(Stations{i},'Mumbai')
        c2='k';
    end

    if strcmp(Stations{i},'Coachin') || ...
            strcmp(Stations{i},'Mangalore') || ...
            strcmp(Stations{i},'Mumbai') || ...
            strcmp(Stations{i},'Okha')

        c3='k';

    end
        %% ===========================================================
    % P-Q
    %% ===========================================================

    errorbar(...
        Med_PR_QR(6,6),...
        y(1),...
        Med_PR_QR(6,6)-Low_PR_QR(6,6),...
        Upp_PR_QR(6,6)-Med_PR_QR(6,6),...
        'horizontal','s',...
        'Color',c1,...
        'MarkerFaceColor',c1,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);

    %% ===========================================================
    % P-SL
    %% ===========================================================

    errorbar(...
        Med_PR_TWL(6,6),...
        y(2),...
        Med_PR_TWL(6,6)-Low_PR_TWL(6,6),...
        Upp_PR_TWL(6,6)-Med_PR_TWL(6,6),...
        'horizontal','s',...
        'Color',c2,...
        'MarkerFaceColor',c2,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);

    %% ===========================================================
    % Q-SL
    %% ===========================================================

    errorbar(...
        Med_QR_TWL(6,6),...
        y(3),...
        Med_QR_TWL(6,6)-Low_QR_TWL(6,6),...
        Upp_QR_TWL(6,6)-Med_QR_TWL(6,6),...
        'horizontal','s',...
        'Color',c3,...
        'MarkerFaceColor',c3,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);

    %% ===========================================================
% Formatting
%% ===========================================================

set(gca,...
    'YTick',y,...
    'YTickLabel',{'P-Q','P-SL','Q-SL'},...
    'FontName','Times New Roman',...
    'FontSize',12,...
    'LineWidth',1.2,...
    'XScale','log',...
    'TickLabelInterpreter','tex');

xlim([1000 100000])

% Log-scale ticks
xticks([1e3 1e4 1e5])
xticklabels({'10^{3}','10^{4}','10^{5}'})

grid on
box on

labels = {'(h)','(i)','(j)','(k)','(l)','(m)','(n)'};

title(labels{i},...
    'FontName','Times New Roman',...
    'FontWeight','bold',...
    'FontSize',13);

% title(Stations{i},...
%     'FontName','Times New Roman',...
%     'FontWeight','bold',...
%     'FontSize',12);

if i~=length(Stations)
    set(gca,'XTickLabel',[]);
else
    xlabel('Joint Return Period (years)',...
        'FontName','Times New Roman',...
        'FontWeight','bold',...
        'FontSize',12);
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

lgd = legend([h1 h2],...
    {'Stationary','Nonstationary'},...
    'Orientation','horizontal',...
    'Location','southoutside');

set(lgd,...
    'Box','off',...
    'FontName','Times New Roman',...
    'FontSize',12);

 folderPath = 'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Figures\';   % Replace with your desired folder path

% folderPath = 'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Supplementary_Figure\';   % Replace with your desired folder path

if ~exist(folderPath, 'dir'), mkdir(folderPath); end
print(fullfile(folderPath, 'Figure_7b_Uncertainty_AND'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_7b_Uncertainty_AND'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Figure_7b_Uncertainty_AND'));
hgexport(gcf, fullfile(folderPath, 'Figure_7b_Uncertainty_AND.eps'));
print(gcf, fullfile(folderPath, 'Figure_7b_Uncertainty_AND'), '-dmeta');




%% Updated Code

clear
clc
close all

%% Folder

folder='E:\Compound_Flooding\Data\New_Result_EEMD';

%% Stations

Stations={...
    'Paradip',...
    'Visakhapatnam',...
    'Chennai',...
    'Coachin',...
    'Mangalore',...
    'Mumbai',...
    'Okha'};

%% ===============================================================
% Manually specified values
%% ===============================================================

% Station order:
%
% 1 = Paradip
% 2 = Visakhapatnam
% 3 = Chennai
% 4 = Coachin
% 5 = Mangalore
% 6 = Mumbai
% 7 = Okha
%
% Columns:
% 1 = Lower
% 2 = Median
% 3 = Upper

%% PR-QR

PR_QR = [...
    155.081   228.411   401.062;     % Paradip
    136.965   192.549   314.923;     % Visakhapatnam
    109.041   138.931   190.743;     % Chennai
    102.605   132.696   189.371;     % Coachin
    147.270   217.036   382.596;     % Mangalore
    343.814   689.075   891.528;     % Mumbai
    277.195   463.285   734.238];    % Okha


%% PR-TWL

PR_TWL = [...
    473.645   655.606   825.006;     % Paradip
    379.966   538.992   839.833;     % Visakhapatnam
    197.564   294.546   511.941;     % Chennai
    201.173   341.690   448.689;     % Coachin
    250.944   443.205   774.794;     % Mangalore
    382.163   753.200   970.638;     % Mumbai
    203.812   303.010   530.257];    % Okha


%% QR-TWL

QR_TWL = [...
    350.919   666.958   856.518;     % Paradip
    338.651   657.920   792.726;     % Visakhapatnam
    161.981   225.082   357.894;     % Chennai
    288.608   538.679   734.188;     % Coachin
    280.770   566.564   772.111;     % Mangalore
    338.816   620.711   952.741;     % Mumbai
    324.218   583.894   758.048];    % Okha


%% ===============================================================
% Find Global Limits
%% ===============================================================

xmin=inf;
xmax=-inf;

for i=1:length(Stations)

    %% Values for current station

    vals=[...
        PR_QR(i,:) ...
        PR_TWL(i,:) ...
        QR_TWL(i,:)];

    xmin=min(xmin,min(vals));
    xmax=max(xmax,max(vals));

end


%% ===============================================================
% Figure
%% ===============================================================

figure('Color','w',...
    'Units','centimeters',...
    'Position',[12.7,0.873,10,25]);

tiledlayout(7,1,...
    'TileSpacing','compact',...
    'Padding','compact');

y=[1.25 2 2.75];


%% ===============================================================
% Plot
%% ===============================================================

for i=1:length(Stations)

    nexttile
    hold on

    %% ===========================================================
    % Manually supplied values
    %% ===========================================================

    % Create 6 x 6 matrices so that the original
    % plotting code using (6,6) remains unchanged.

    Med_PR_QR=zeros(6,6);
    Low_PR_QR=zeros(6,6);
    Upp_PR_QR=zeros(6,6);

    Med_PR_TWL=zeros(6,6);
    Low_PR_TWL=zeros(6,6);
    Upp_PR_TWL=zeros(6,6);

    Med_QR_TWL=zeros(6,6);
    Low_QR_TWL=zeros(6,6);
    Upp_QR_TWL=zeros(6,6);


    %% ===========================================================
    % PR-QR
    %% ===========================================================

    Low_PR_QR(6,6)=PR_QR(i,1);
    Med_PR_QR(6,6)=PR_QR(i,2);
    Upp_PR_QR(6,6)=PR_QR(i,3);


    %% ===========================================================
    % PR-TWL
    %% ===========================================================

    Low_PR_TWL(6,6)=PR_TWL(i,1);
    Med_PR_TWL(6,6)=PR_TWL(i,2);
    Upp_PR_TWL(6,6)=PR_TWL(i,3);


    %% ===========================================================
    % QR-TWL
    %% ===========================================================

    Low_QR_TWL(6,6)=QR_TWL(i,1);
    Med_QR_TWL(6,6)=QR_TWL(i,2);
    Upp_QR_TWL(6,6)=QR_TWL(i,3);


    %% Default colours

    c1='r';
    c2='r';
    c3='r';


    %% Black pairs

    if strcmp(Stations{i},'Paradip') || strcmp(Stations{i},'Coachin')
        c1='k';
    end

    if strcmp(Stations{i},'Paradip') || strcmp(Stations{i},'Mumbai')
        c2='k';
    end

    if strcmp(Stations{i},'Coachin') || ...
            strcmp(Stations{i},'Mangalore') || ...
            strcmp(Stations{i},'Mumbai') || ...
            strcmp(Stations{i},'Okha')

        c3='k';

    end


    %% ===========================================================
    % P-Q
    %% ===========================================================

    errorbar(...
        Med_PR_QR(6,6),...
        y(1),...
        Med_PR_QR(6,6)-Low_PR_QR(6,6),...
        Upp_PR_QR(6,6)-Med_PR_QR(6,6),...
        'horizontal','s',...
        'Color',c1,...
        'MarkerFaceColor',c1,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);


    %% ===========================================================
    % P-SL
    %% ===========================================================

    errorbar(...
        Med_PR_TWL(6,6),...
        y(2),...
        Med_PR_TWL(6,6)-Low_PR_TWL(6,6),...
        Upp_PR_TWL(6,6)-Med_PR_TWL(6,6),...
        'horizontal','s',...
        'Color',c2,...
        'MarkerFaceColor',c2,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);


    %% ===========================================================
    % Q-SL
    %% ===========================================================

    errorbar(...
        Med_QR_TWL(6,6),...
        y(3),...
        Med_QR_TWL(6,6)-Low_QR_TWL(6,6),...
        Upp_QR_TWL(6,6)-Med_QR_TWL(6,6),...
        'horizontal','s',...
        'Color',c3,...
        'MarkerFaceColor',c3,...
        'MarkerSize',7,...
        'LineWidth',1.8,...
        'CapSize',10);


    %% ===========================================================
    % Formatting
    %% ===========================================================

    set(gca,...
        'YTick',y,...
        'YTickLabel',{'P-Q','P-SL','Q-SL'},...
        'FontName','Times New Roman',...
        'FontSize',12,...
        'LineWidth',1.2,...
        'XScale','log',...
        'TickLabelInterpreter','tex');

  xlim([90 1050])

% xticks([1e2 1e3])
% xticklabels({'10^{2}','10^{3}'})

xticks([100 200 400 600 800 1000])
xticklabels({'100','200','400','600','800','1000'})

    grid on
    box on

    labels = {'(h)','(i)','(j)','(k)','(l)','(m)','(n)'};

    title(labels{i},...
        'FontName','Times New Roman',...
        'FontWeight','bold',...
        'FontSize',13);

    % title(Stations{i},...
    %     'FontName','Times New Roman',...
    %     'FontWeight','bold',...
    %     'FontSize',12);

    if i~=length(Stations)
        set(gca,'XTickLabel',[]);
    else
        xlabel('Joint Return Period (years)',...
            'FontName','Times New Roman',...
            'FontWeight','bold',...
            'FontSize',12);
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

lgd = legend([h1 h2],...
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

folderPath = 'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Figures\';

% folderPath = 'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Supplementary_Figure\';

if ~exist(folderPath, 'dir'), mkdir(folderPath); end

print(fullfile(folderPath, 'Figure_7b_Uncertainty_AND'), '-dpng', '-r900');

print(fullfile(folderPath, 'Figure_7b_Uncertainty_AND'), '-dtiff', '-r900');

savefig(fullfile(folderPath, 'Figure_7b_Uncertainty_AND'));

hgexport(gcf, fullfile(folderPath, 'Figure_7b_Uncertainty_AND.eps'));

print(gcf, fullfile(folderPath, 'Figure_7b_Uncertainty_AND'), '-dmeta');


