

clear;
clc;
close all;

%% ================================================================
% 1. PATHS AND STATIONS
%% ================================================================

folder = 'E:\Compound_Flooding\Data\New_Result_EEMD';

Stations = {...
    'Paradip',...
    'Visakhapatnam',...
    'Chennai',...
    'Coachin',...
    'Mangalore',...
    'Mumbai',...
    'Okha'};

nStation = numel(Stations);

%% ================================================================
% 2. STATION COORDINATES
%% ================================================================

lat = [20.3 17.7 13.0 9.9 12.9 19.0 22.5];

lon = [86.7 83.3 80.3 76.3 74.8 72.8 69.1];

%% ================================================================
% 3. TRIVARIATE FILE PATHS
%
% IMPORTANT:
% Replace these with your actual individual MAT-file locations.
%% ================================================================

triFiles = {...
    'E:\Compound_Flooding\Data\Code_Files_New\Paradip_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Visakhapatnam_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Chennai_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Coachin_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Mangalore_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Mumbai_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Okha_Trivariate_JRP_Results.mat'};

%% ================================================================
% 4. PREALLOCATE DATA
%
% vals:
%   dimension 1 = station
%   dimension 2 = event type
%   dimension 3 = uncertainty level
%
% Event type:
%   1 = PR-QR
%   2 = PR-TWL
%   3 = QR-TWL
%   4 = Trivariate OR
%
% Uncertainty:
%   1 = Lower 5%
%   2 = Median
%   3 = Upper 95%
%% ================================================================

vals = NaN(nStation,4,3);

%% ================================================================
% 5. RETURN PERIOD INDEX
%
% T = [2 5 10 25 50 100]
%
% 100-year return period = index 6
%% ================================================================

idx100 = 6;

%% ================================================================
% 6. READ DATA
%% ================================================================

for i = 1:nStation

    fprintf('\nProcessing station: %s\n',Stations{i});

    %% ------------------------------------------------------------
    % Excel file for bivariate results
    %% ------------------------------------------------------------

    file = fullfile(...
        folder,...
        Stations{i},...
        [Stations{i} '_JRP_Uncertainty.xlsx']);

    %% ------------------------------------------------------------
    % PR-QR
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','OR_Median_PR_QR_ST');

    vals(i,1,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Lower_PR_QR_ST');

    vals(i,1,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Upper_PR_QR_ST');

    vals(i,1,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % PR-TWL
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','OR_Median_PR_TWL_ST');

    vals(i,2,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Lower_PR_TWL_ST');

    vals(i,2,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Upper_PR_TWL_ST');

    vals(i,2,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % QR-TWL
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','OR_Median_QR_TWL_ST');

    vals(i,3,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Lower_QR_TWL_ST');

    vals(i,3,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Upper_QR_TWL_ST');

    vals(i,3,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % TRIVARIATE OR
    %% ------------------------------------------------------------

    triFile = triFiles{i};

    if ~isfile(triFile)

        warning('Trivariate file not found: %s',triFile);

        continue;

    end

    S = load(triFile);

    % ============================================================
    % STATIONARY OR VARIABLES
    % ============================================================

    Med_ST = S.Median_OR_NS_PR_QR_TWL;

    Low_ST = S.Lower_OR_NS_PR_QR_TWL;

    Upp_ST = S.Upper_OR_NS_PR_QR_TWL;

    %% ------------------------------------------------------------
    % Extract 100-year × 100-year × 100-year
    %% ------------------------------------------------------------

    % ---- Median ----

    if ndims(Med_ST) == 4

        vals(i,4,2) = ...
            Med_ST(idx100,idx100,idx100,end);

    elseif ndims(Med_ST) == 3

        vals(i,4,2) = ...
            Med_ST(idx100,idx100,idx100);

    elseif ndims(Med_ST) == 2

        vals(i,4,2) = ...
            Med_ST(idx100,idx100);

    end

    % ---- Lower ----

    if ndims(Low_ST) == 4

        vals(i,4,1) = ...
            Low_ST(idx100,idx100,idx100,end);

    elseif ndims(Low_ST) == 3

        vals(i,4,1) = ...
            Low_ST(idx100,idx100,idx100);

    elseif ndims(Low_ST) == 2

        vals(i,4,1) = ...
            Low_ST(idx100,idx100);

    end

    % ---- Upper ----

    if ndims(Upp_ST) == 4

        vals(i,4,3) = ...
            Upp_ST(idx100,idx100,idx100,end);

    elseif ndims(Upp_ST) == 3

        vals(i,4,3) = ...
            Upp_ST(idx100,idx100,idx100);

    elseif ndims(Upp_ST) == 2

        vals(i,4,3) = ...
            Upp_ST(idx100,idx100);

    end

end

%% ================================================================
% 7. DISPLAY EXTRACTED VALUES
%% ================================================================

fprintf('\n============================================================\n');
fprintf('100-year Joint Return Period Values\n');
fprintf('============================================================\n');

for p = 1:4

    fprintf('\n');

    if p == 1

        fprintf('PR-QR\n');

    elseif p == 2

        fprintf('PR-TWL\n');

    elseif p == 3

        fprintf('QR-TWL\n');

    elseif p == 4

        fprintf('Trivariate OR\n');

    end

    fprintf('Station\t\tLower\t\tMedian\t\tUpper\n');

    fprintf('------------------------------------------------------------\n');

    for i = 1:nStation

        fprintf(...
            '%-15s\t%.3f\t\t%.3f\t\t%.3f\n',...
            Stations{i},...
            vals(i,p,1),...
            vals(i,p,2),...
            vals(i,p,3));

    end

end

%% ================================================================
% 8. DEFINE DISCRETE COLOR BINS
%
% Each row gets its own data range.
%
% Bin width = 0.2 years
%
% Example:
%
% 49.2–49.4
% 49.4–49.6
% 49.6–49.8
% ...
%% ================================================================

binInterval = 0.2;

vmin = NaN(1,4);

vmax = NaN(1,4);

binEdges = cell(1,4);

binCenters = cell(1,4);

nBins = zeros(1,4);

for p = 1:4

    temp = squeeze(vals(:,p,:));

    temp = temp(isfinite(temp));

    if isempty(temp)

        continue;

    end

    %% ------------------------------------------------------------
    % Round limits outward to nearest 0.2
    %% ------------------------------------------------------------

    vmin(p) = ...
        floor(min(temp)/binInterval)*binInterval;

    vmax(p) = ...
        ceil(max(temp)/binInterval)*binInterval;

    %% ------------------------------------------------------------
    % Avoid zero range
    %% ------------------------------------------------------------

    if vmin(p) == vmax(p)

        vmin(p) = vmin(p) - binInterval;

        vmax(p) = vmax(p) + binInterval;

    end

    %% ------------------------------------------------------------
    % Bin edges
    %% ------------------------------------------------------------

    binEdges{p} = ...
        vmin(p):binInterval:vmax(p);

    %% ------------------------------------------------------------
    % Number of classes
    %% ------------------------------------------------------------

    nBins(p) = ...
        numel(binEdges{p}) - 1;

    %% ------------------------------------------------------------
    % Bin centers
    %% ------------------------------------------------------------

    binCenters{p} = ...
        (binEdges{p}(1:end-1) + ...
         binEdges{p}(2:end))/2;

end

%% ================================================================
% 9. PRINT BIN RANGES
%% ================================================================

fprintf('\n============================================================\n');
fprintf('DISCRETE COLOR CLASSES\n');
fprintf('============================================================\n');

for p = 1:4

    fprintf('\nRow %d\n',p);

    for k = 1:nBins(p)

        fprintf(...
            'Class %02d: %.1f – %.1f\n',...
            k,...
            binEdges{p}(k),...
            binEdges{p}(k+1));

    end

end

%% ================================================================
% 10. CREATE FIGURE
%% ================================================================

fig = figure(...
    'Color','w',...
    'Units','centimeters',...
    'Position',[2 2 22 24]);

tiledlayout(4,3,...
    'TileSpacing','compact',...
    'Padding','compact');

%% ================================================================
% 11. MAP / COLOR SETTINGS
%% ================================================================

% rowTitles = {...
%     'PR-QR',...
%     'PR-TWL',...
%     'QR-TWL',...
%     'Trivariate OR'};

columnTitles = {...
    'Lower Bound JRP',...
    'Median JRP',...
    'Upper Bound JRP'};

panelLabels = {...
    '(a)','(b)','(c)',...
    '(d)','(e)','(f)',...
    '(g)','(h)','(i)',...
    '(j)','(k)','(l)'};

%% ================================================================
% 12. LOOP THROUGH ROWS AND COLUMNS
%% ================================================================

for p = 1:4

    %% ------------------------------------------------------------
    % CREATE STRICTLY DISCRETE WARM COLORMAP
    %
    % Yellow → Orange → Red → Maroon
    %% ------------------------------------------------------------

    baseColors = [

        1.00 1.00 0.40     % Yellow

        1.00 0.85 0.10     % Golden yellow

        1.00 0.60 0.00     % Orange

        1.00 0.35 0.00     % Deep orange

        0.90 0.05 0.00     % Red

        0.65 0.00 0.00     % Dark red

        0.45 0.00 0.00     % Maroon

        0.28 0.00 0.00     % Dark maroon

        ];

    %% ------------------------------------------------------------
    % Interpolate the warm colors according to the number of
    % discrete 0.2 classes in this row
    %% ------------------------------------------------------------

    xBase = ...
        linspace(1,nBins(p),size(baseColors,1));

    x = 1:nBins(p);

    cmap = zeros(nBins(p),3);

    for c = 1:3

        cmap(:,c) = interp1(...
            xBase,...
            baseColors(:,c),...
            x,...
            'linear');

    end

    %% ------------------------------------------------------------
    % Make sure first and last colors remain exactly as specified
    %% ------------------------------------------------------------

    cmap(1,:) = baseColors(1,:);

    cmap(end,:) = baseColors(end,:);

    %% ============================================================
    % LOOP THROUGH LOWER / MEDIAN / UPPER
    %% ============================================================

    for u = 1:3

        %% --------------------------------------------------------
        % Tile number
        %% --------------------------------------------------------

        tileNo = (p-1)*3 + u;

        ax = nexttile(tileNo);

        %% --------------------------------------------------------
        % Create map
        %% --------------------------------------------------------

        worldmap([6 27],[67 91]);

        hold on;

        setm(...
            ax,...
            'Frame','on',...
            'Grid','off',...
            'FontName','Times New Roman',...
            'FontSize',11);


        %% ================================================================
        % OCEAN
        %% ================================================================

        setm(...
            ax,...
            'FFaceColor',[0.595 0.765 0.85]);

        %% --------------------------------------------------------
        % Land
        %% --------------------------------------------------------

    % Land polygons
    land = shaperead('landareas','UseGeoCoords',true);

    for m = 1:numel(land)

        latRange=[min(land(m).Lat) max(land(m).Lat)];
        lonRange=[min(land(m).Lon) max(land(m).Lon)];

        if latRange(1)>5 && latRange(2)<10.5 && ...
                lonRange(1)>79 && lonRange(2)<82.5

            geoshow(ax,land(m),...
                'FaceColor',[0.95 0.95 0.95]);

        else

            geoshow(ax,land(m),...
                'FaceColor',[1.0 0.89 0.65]);

        end

    end

        %% --------------------------------------------------------
        % Coastline
        %% --------------------------------------------------------

        load coastlines

        plotm(...
            coastlat,...
            coastlon,...
            'k',...
            'LineWidth',0.7);

        %% --------------------------------------------------------
        % Extract values
        %% --------------------------------------------------------

        mapValues = squeeze(vals(:,p,u));

        %% --------------------------------------------------------
        % CONVERT VALUES TO STRICT DISCRETE BIN INDICES
        %
        % Example:
        %
        % 49.21 → class 1
        % 49.39 → class 1
        %
        % 49.41 → class 2
        % 49.59 → class 2
        %
        % Therefore every 0.2 interval has exactly one color.
        %% --------------------------------------------------------

        binIndex = discretize(...
            mapValues,...
            binEdges{p});

        %% --------------------------------------------------------
        % Include value exactly equal to final upper boundary
        %% --------------------------------------------------------

        binIndex(...
            mapValues == binEdges{p}(end)) = nBins(p);



               %% --------------------------------------------------------
        % Map grid / axes
        %% --------------------------------------------------------

        %% ================================================================

        if u == 1

            setm(...
                ax,...
                'ParallelLabel','on','MLabelLocation',5,'PLabelLocation',5);

        else

            setm(...
                ax,...
                'ParallelLabel','off','MLabelLocation',5,'PLabelLocation',5);

        end


        %% ================================================================
        % LONGITUDE LABELS
        %
        % Only bottom row
        %% ================================================================

        if p == 4

            setm(...
                ax,...
                'MeridianLabel','on',...
                'MLabelLocation',5,'PLabelLocation',5);

        else

            setm(...
                ax,...
                'MeridianLabel','off','MLabelLocation',5,'PLabelLocation',5);

        end
        %% --------------------------------------------------------
        % Plot stations
        %% --------------------------------------------------------

        valid = isfinite(binIndex);

        scatterm(...
            lat(valid),...
            lon(valid),...
            85,...
            binIndex(valid),...
            'o',...
            'filled',...
            'MarkerEdgeColor','k',...
            'LineWidth',0.8);

        %% --------------------------------------------------------
        % APPLY STRICTLY DISCRETE COLORMAP
        %% --------------------------------------------------------

        colormap(ax,cmap);

        %% --------------------------------------------------------
        % Color limits
        %
        % CData = 1,2,3,...,nBins
        %
        % Hence limits are:
        % 0.5 → nBins + 0.5
        %% --------------------------------------------------------

        clim(ax,[0.5 nBins(p)+0.5]);

        %% --------------------------------------------------------
        % Station numbers
        %% --------------------------------------------------------

        for j = 1:nStation

            if j <= 3

                textm(...
                    lat(j)-1.65,...
                    lon(j)+0.25,...
                    num2str(j),...
                    'FontName','Times New Roman',...
                    'FontSize',8,...
                    'FontWeight','bold',...
                    'HorizontalAlignment','center');

            else

                textm(...
                    lat(j)-1.65,...
                    lon(j)-0.25,...
                    num2str(j),...
                    'FontName','Times New Roman',...
                    'FontSize',8,...
                    'FontWeight','bold',...
                    'HorizontalAlignment','center');

            end

        end

        %% --------------------------------------------------------
        % Panel label
        %% --------------------------------------------------------

        textm(...
            26.2,...
            67.8,...
            panelLabels{tileNo},...
            'FontName','Times New Roman',...
            'FontSize',10,...
            'FontWeight','bold',...
            'Color','k');

        %% --------------------------------------------------------
        % Column titles
        %% --------------------------------------------------------

        if p == 1

            title(...
                columnTitles{u},...
                'FontName','Times New Roman',...
                'FontSize',12,...
                'FontWeight','bold');

        end

        %% --------------------------------------------------------
        % Row title on first column
        %% --------------------------------------------------------

%         if u == 1
% 
%             textm(...
%                 6.5,...
%                 67.3,...
%                 rowTitles{p},...
%                 'FontName','Times New Roman',...
%                 'FontSize',10,...
%                 'FontWeight','bold',...
%                 'Rotation',90,...
%                 'HorizontalAlignment','center',...
%                 'VerticalAlignment','middle');
% 
%         end

        %% --------------------------------------------------------
        % COLORBAR
        %
        % One colorbar per row.
        % Attached to third column.
        %% --------------------------------------------------------

        if u == 3

            cb = colorbar(ax,'eastoutside');

            %% ----------------------------------------------------
            % Tick positions = class centers
            %% ----------------------------------------------------

            cb.Ticks = 1:nBins(p);

            %% ----------------------------------------------------
            % Tick labels = actual JRP class centers
            %
            % Example:
            % 49.3 = center of 49.2–49.4
            % 49.5 = center of 49.4–49.6
            %% ----------------------------------------------------

            cb.TickLabels = arrayfun(...
                @(x)sprintf('%.1f',x),...
                binCenters{p},...
                'UniformOutput',false);

            %% ----------------------------------------------------
            % Colorbar label
            %% ----------------------------------------------------

            cb.Label.String = 'JRP (years)';

            cb.Label.FontName = 'Times New Roman';

            cb.Label.FontSize = 10;

            cb.Label.FontWeight = 'normal';

            %% ----------------------------------------------------
            % Tick font
            %% ----------------------------------------------------

            cb.FontName = 'Times New Roman';

            cb.FontSize = 10;

            %% ----------------------------------------------------
            % No scientific notation
            %% ----------------------------------------------------

                       if vmax(p) >= 1e3

                cb.Ruler.Exponent = ...
                    floor(log10(vmax(p)));

            else

                cb.Ruler.Exponent = 0;

            end

        end

        
        %% --------------------------------------------------------
        % Font
        %% --------------------------------------------------------

        set(ax,...
            'FontName','Times New Roman',...
            'FontSize',10);

        box on;

    end

end

%% ================================================================
% 13. GLOBAL FONT
%% ================================================================

set(findall(fig,'-property','FontName'),...
    'FontName','Times New Roman');

%% ================================================================
% 14. OUTPUT DIRECTORY
%% ================================================================

outFolder = ...
    'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Figures';

if ~exist(outFolder,'dir')

    mkdir(outFolder);

end

%% ================================================================
% 15. SAVE FIGURE
%% ================================================================

baseName = ...
    'Figure_8_Spatial_JRP_Uncertainty_100yr_OR';

%% ---------------------------------------------------------------
% PNG - 600 DPI
%% ---------------------------------------------------------------

print(...
    fig,...
    fullfile(outFolder,[baseName '.png']),...
    '-dpng',...
    '-r900');

%% ---------------------------------------------------------------
% TIFF - 600 DPI
%% ---------------------------------------------------------------

print(...
    fig,...
    fullfile(outFolder,[baseName '.tif']),...
    '-dtiff',...
    '-r900');

%% ---------------------------------------------------------------
% EPS
%% ---------------------------------------------------------------

print(...
    fig,...
    fullfile(outFolder,[baseName '.eps']),...
    '-depsc',...
    '-r900');

%% ---------------------------------------------------------------
% FIG
%% ---------------------------------------------------------------

savefig(...
    fig,...
    fullfile(outFolder,[baseName '.fig']));





%% Figure with thick edges

clear;
clc;
close all;

%% ================================================================
% 1. PATHS AND STATIONS
%% ================================================================

folder = 'E:\Compound_Flooding\Data\New_Result_EEMD';

Stations = {...
    'Paradip',...
    'Visakhapatnam',...
    'Chennai',...
    'Coachin',...
    'Mangalore',...
    'Mumbai',...
    'Okha'};

nStation = numel(Stations);

%% ================================================================
% 2. STATION COORDINATES
%% ================================================================

lat = [20.3 17.7 13.0 9.9 12.9 19.0 22.5];

lon = [86.7 83.3 80.3 76.3 74.8 72.8 69.1];

%% ================================================================
% 3. TRIVARIATE FILE PATHS
%
% IMPORTANT:
% Replace these with your actual individual MAT-file locations.
%% ================================================================

triFiles = {...
    'E:\Compound_Flooding\Data\Code_Files_New\Paradip_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Visakhapatnam_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Chennai_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Coachin_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Mangalore_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Mumbai_Trivariate_JRP_Results.mat',...
    'E:\Compound_Flooding\Data\Code_Files_New\Okha_Trivariate_JRP_Results.mat'};

%% ================================================================
% 4. PREALLOCATE DATA
%
% vals:
%   dimension 1 = station
%   dimension 2 = event type
%   dimension 3 = uncertainty level
%
% Event type:
%   1 = PR-QR
%   2 = PR-TWL
%   3 = QR-TWL
%   4 = Trivariate OR
%
% Uncertainty:
%   1 = Lower 5%
%   2 = Median
%   3 = Upper 95%
%% ================================================================

vals = NaN(nStation,4,3);

%% ================================================================
% 5. RETURN PERIOD INDEX
%
% T = [2 5 10 25 50 100]
%
% 100-year return period = index 6
%% ================================================================

idx100 = 6;

%% ================================================================
% 6. READ DATA
%% ================================================================

for i = 1:nStation

    fprintf('\nProcessing station: %s\n',Stations{i});

    %% ------------------------------------------------------------
    % Excel file for bivariate results
    %% ------------------------------------------------------------

    file = fullfile(...
        folder,...
        Stations{i},...
        [Stations{i} '_JRP_Uncertainty.xlsx']);

    %% ------------------------------------------------------------
    % PR-QR
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','OR_Median_PR_QR_ST');

    vals(i,1,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Lower_PR_QR_ST');

    vals(i,1,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Upper_PR_QR_ST');

    vals(i,1,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % PR-TWL
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','OR_Median_PR_TWL_ST');

    vals(i,2,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Lower_PR_TWL_ST');

    vals(i,2,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Upper_PR_TWL_ST');

    vals(i,2,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % QR-TWL
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','OR_Median_QR_TWL_ST');

    vals(i,3,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Lower_QR_TWL_ST');

    vals(i,3,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','OR_Upper_QR_TWL_ST');

    vals(i,3,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % TRIVARIATE OR
    %% ------------------------------------------------------------

    triFile = triFiles{i};

    if ~isfile(triFile)

        warning('Trivariate file not found: %s',triFile);

        continue;

    end

    S = load(triFile);

    %% ============================================================
    % STATIONARY OR VARIABLES
    %% ============================================================

    Med_ST = S.Median_OR_NS_PR_QR_TWL;

    Low_ST = S.Lower_OR_NS_PR_QR_TWL;

    Upp_ST = S.Upper_OR_NS_PR_QR_TWL;

    %% ------------------------------------------------------------
    % Extract 100-year × 100-year × 100-year
    %% ------------------------------------------------------------

    % ---- Median ----

    if ndims(Med_ST) == 4

        vals(i,4,2) = ...
            Med_ST(idx100,idx100,idx100,end);

    elseif ndims(Med_ST) == 3

        vals(i,4,2) = ...
            Med_ST(idx100,idx100,idx100);

    elseif ndims(Med_ST) == 2

        vals(i,4,2) = ...
            Med_ST(idx100,idx100);

    end

    % ---- Lower ----

    if ndims(Low_ST) == 4

        vals(i,4,1) = ...
            Low_ST(idx100,idx100,idx100,end);

    elseif ndims(Low_ST) == 3

        vals(i,4,1) = ...
            Low_ST(idx100,idx100,idx100);

    elseif ndims(Low_ST) == 2

        vals(i,4,1) = ...
            Low_ST(idx100,idx100);

    end

    % ---- Upper ----

    if ndims(Upp_ST) == 4

        vals(i,4,3) = ...
            Upp_ST(idx100,idx100,idx100,end);

    elseif ndims(Upp_ST) == 3

        vals(i,4,3) = ...
            Upp_ST(idx100,idx100,idx100);

    elseif ndims(Upp_ST) == 2

        vals(i,4,3) = ...
            Upp_ST(idx100,idx100);

    end

end

%% ================================================================
% 7. DISPLAY EXTRACTED VALUES
%% ================================================================

fprintf('\n============================================================\n');
fprintf('100-year Joint Return Period Values\n');
fprintf('============================================================\n');

for p = 1:4

    fprintf('\n');

    if p == 1

        fprintf('PR-QR\n');

    elseif p == 2

        fprintf('PR-TWL\n');

    elseif p == 3

        fprintf('QR-TWL\n');

    elseif p == 4

        fprintf('Trivariate OR\n');

    end

    fprintf('Station\t\tLower\t\tMedian\t\tUpper\n');

    fprintf('------------------------------------------------------------\n');

    for i = 1:nStation

        fprintf(...
            '%-15s\t%.3f\t\t%.3f\t\t%.3f\n',...
            Stations{i},...
            vals(i,p,1),...
            vals(i,p,2),...
            vals(i,p,3));

    end

end

%% ================================================================
% 8. DEFINE DISCRETE COLOR BINS
%
% Each row gets its own data range.
%
% Bin width = 0.2 years
%% ================================================================

binInterval = 0.2;

vmin = NaN(1,4);

vmax = NaN(1,4);

binEdges = cell(1,4);

binCenters = cell(1,4);

nBins = zeros(1,4);

for p = 1:4

    temp = squeeze(vals(:,p,:));

    temp = temp(isfinite(temp));

    if isempty(temp)

        continue;

    end

    %% ------------------------------------------------------------
    % Round limits outward to nearest 0.2
    %% ------------------------------------------------------------

    vmin(p) = ...
        floor(min(temp)/binInterval)*binInterval;

    vmax(p) = ...
        ceil(max(temp)/binInterval)*binInterval;

    %% ------------------------------------------------------------
    % Avoid zero range
    %% ------------------------------------------------------------

    if vmin(p) == vmax(p)

        vmin(p) = vmin(p) - binInterval;

        vmax(p) = vmax(p) + binInterval;

    end

    %% ------------------------------------------------------------
    % Bin edges
    %% ------------------------------------------------------------

    binEdges{p} = ...
        vmin(p):binInterval:vmax(p);

    %% ------------------------------------------------------------
    % Number of classes
    %% ------------------------------------------------------------

    nBins(p) = ...
        numel(binEdges{p}) - 1;

    %% ------------------------------------------------------------
    % Bin centers
    %% ------------------------------------------------------------

    binCenters{p} = ...
        (binEdges{p}(1:end-1) + ...
         binEdges{p}(2:end))/2;

end

%% ================================================================
% 9. PRINT BIN RANGES
%% ================================================================

fprintf('\n============================================================\n');
fprintf('DISCRETE COLOR CLASSES\n');
fprintf('============================================================\n');

for p = 1:4

    fprintf('\nRow %d\n',p);

    for k = 1:nBins(p)

        fprintf(...
            'Class %02d: %.1f – %.1f\n',...
            k,...
            binEdges{p}(k),...
            binEdges{p}(k+1));

    end

end

%% ================================================================
% 10. CREATE FIGURE
%% ================================================================

fig = figure(...
    'Color','w',...
    'Units','centimeters',...
    'Position',[2 2 22 25]);

tiledlayout(4,3,...
    'TileSpacing','compact',...
    'Padding','compact');

%% ================================================================
% 11. MAP / COLOR SETTINGS
%% ================================================================

% rowTitles = {...
%     'PR-QR',...
%     'PR-TWL',...
%     'QR-TWL',...
%     'Trivariate OR'};

columnTitles = {...
    'Lower Bound JRP',...
    'Median JRP',...
    'Upper Bound JRP'};

panelLabels = {...
    '(a)','(b)','(c)',...
    '(d)','(e)','(f)',...
    '(g)','(h)','(i)',...
    '(j)','(k)','(l)'};

%% ================================================================
% 12. STATIONARY / NON-STATIONARY STATUS
%
% Rows    = Stations
% Columns = PR-QR, PR-TWL, QR-TWL, Trivariate OR
%
% 1 = Stationary (S)
% 0 = Non-stationary (NS)
%
% Based on the handwritten classification.
%% ================================================================

isStationary = [

    1  1  0  1;   % Paradip

    0  0  0  0;   % Visakhapatnam

    0  0  1  0;   % Chennai

    1  0  1  0;   % Cochin

    0  0  1  0;   % Mangalore

    0  0  1  0;   % Mumbai

    0  1  1  0    % Okha

];

%% ================================================================
% EDGE COLORS
%
% Stationary     = BLACK
% Non-stationary = RED
%% ================================================================

edgeColorS = [0 0 0];

edgeColorNS = [1 0 0]; % edgeColorNS = [1.00 0.00 0.60] Use this for Neon Edge

%% ================================================================
% 13. LOOP THROUGH ROWS AND COLUMNS
%% ================================================================

for p = 1:4

    %% ------------------------------------------------------------
    % CREATE STRICTLY DISCRETE WARM COLORMAP
    %
    % Yellow → Orange → Red → Maroon
    %% ------------------------------------------------------------

    baseColors = [

        1.00 1.00 0.40     % Yellow

        1.00 0.85 0.10     % Golden yellow

        1.00 0.60 0.00     % Orange

        1.00 0.35 0.00     % Deep orange

        0.90 0.05 0.00     % Red

        0.65 0.00 0.00     % Dark red

        0.45 0.00 0.00     % Maroon

        0.28 0.00 0.00     % Dark maroon

        ];

    %% ------------------------------------------------------------
    % Interpolate the warm colors according to the number of
    % discrete 0.2 classes in this row
    %% ------------------------------------------------------------

    xBase = ...
        linspace(1,nBins(p),size(baseColors,1));

    x = 1:nBins(p);

    cmap = zeros(nBins(p),3);

    for c = 1:3

        cmap(:,c) = interp1(...
            xBase,...
            baseColors(:,c),...
            x,...
            'linear');

    end

    %% ------------------------------------------------------------
    % Make sure first and last colors remain exactly as specified
    %% ------------------------------------------------------------

    cmap(1,:) = baseColors(1,:);

    cmap(end,:) = baseColors(end,:);

    %% ============================================================
    % LOOP THROUGH LOWER / MEDIAN / UPPER
    %% ============================================================

    for u = 1:3

        %% --------------------------------------------------------
        % Tile number
        %% --------------------------------------------------------

        tileNo = (p-1)*3 + u;

        ax = nexttile(tileNo);

        %% --------------------------------------------------------
        % Create map
        %% --------------------------------------------------------

        worldmap([6 27],[67 91]);

        hold on;

        setm(...
            ax,...
            'Frame','on',...
            'Grid','off',...
            'FontName','Times New Roman',...
            'FontSize',11);

        %% ========================================================
        % OCEAN
        %% ========================================================

        setm(...
            ax,...
            'FFaceColor',[0.595 0.765 0.85]);

        %% --------------------------------------------------------
        % LAND
        %% --------------------------------------------------------

        land = shaperead(...
            'landareas',...
            'UseGeoCoords',true);

        for m = 1:numel(land)

            latRange = [...
                min(land(m).Lat) ...
                max(land(m).Lat)];

            lonRange = [...
                min(land(m).Lon) ...
                max(land(m).Lon)];

            if latRange(1)>5 && ...
                    latRange(2)<10.5 && ...
                    lonRange(1)>79 && ...
                    lonRange(2)<82.5

                geoshow(...
                    ax,...
                    land(m),...
                    'FaceColor',[0.95 0.95 0.95]);

            else

                geoshow(...
                    ax,...
                    land(m),...
                    'FaceColor',[1.0 0.89 0.65]);

            end

        end

        %% --------------------------------------------------------
        % COASTLINE
        %% --------------------------------------------------------

        load coastlines

        plotm(...
            coastlat,...
            coastlon,...
            'k',...
            'LineWidth',0.7);

        %% --------------------------------------------------------
        % Extract values
        %% --------------------------------------------------------

        mapValues = squeeze(vals(:,p,u));

        %% --------------------------------------------------------
        % CONVERT VALUES TO STRICT DISCRETE BIN INDICES
        %% --------------------------------------------------------

        binIndex = discretize(...
            mapValues,...
            binEdges{p});

        %% --------------------------------------------------------
        % Include value exactly equal to final upper boundary
        %% --------------------------------------------------------

        binIndex(...
            mapValues == binEdges{p}(end)) = nBins(p);

        %% --------------------------------------------------------
        % MAP GRID / AXES
        %% --------------------------------------------------------

        if u == 1

            setm(...
                ax,...
                'ParallelLabel','on',...
                'MLabelLocation',5,...
                'PLabelLocation',5);

        else

            setm(...
                ax,...
                'ParallelLabel','off',...
                'MLabelLocation',5,...
                'PLabelLocation',5);

        end

        %% ========================================================
        % LONGITUDE LABELS
        %
        % Only bottom row
        %% ========================================================

        if p == 4

            setm(...
                ax,...
                'MeridianLabel','on',...
                'MLabelLocation',5,...
                'PLabelLocation',5);

        else

            setm(...
                ax,...
                'MeridianLabel','off',...
                'MLabelLocation',5,...
                'PLabelLocation',5);

        end

        %% --------------------------------------------------------
        % PLOT STATIONS
        %
        % Fill color:
        %     JRP magnitude
        %
        % Edge color:
        %     BLACK = S
        %     RED   = NS
        %
        % Edge thickness:
        %     LineWidth = 2.0
        %% --------------------------------------------------------

        valid = isfinite(binIndex);

        for j = 1:nStation

            if ~valid(j)

                continue;

            end

            %% ----------------------------------------------------
            % Select edge color
            %% ----------------------------------------------------

            if isStationary(j,p) == 1

                % Stationary
                thisEdgeColor = edgeColorS;

            else

                % Non-stationary
                thisEdgeColor = edgeColorNS;

            end

            %% ----------------------------------------------------
            % Plot individual station
            %% ----------------------------------------------------

            scatterm(...
                lat(j),...
                lon(j),...
                85,...
                binIndex(j),...
                'o',...
                'filled',...
                'MarkerEdgeColor',thisEdgeColor,...
                'LineWidth',2.0);

        end

        %% --------------------------------------------------------
        % APPLY STRICTLY DISCRETE COLORMAP
        %% --------------------------------------------------------

        colormap(ax,cmap);

        %% --------------------------------------------------------
        % COLOR LIMITS
        %% --------------------------------------------------------

        clim(...
            ax,...
            [0.5 nBins(p)+0.5]);

        %% --------------------------------------------------------
        % STATION NUMBERS
        %% --------------------------------------------------------

        for j = 1:nStation

            if j <= 3

                textm(...
                    lat(j)-1.65,...
                    lon(j)+0.25,...
                    num2str(j),...
                    'FontName','Times New Roman',...
                    'FontSize',8,...
                    'FontWeight','bold',...
                    'HorizontalAlignment','center');

            else

                textm(...
                    lat(j)-1.65,...
                    lon(j)-0.25,...
                    num2str(j),...
                    'FontName','Times New Roman',...
                    'FontSize',8,...
                    'FontWeight','bold',...
                    'HorizontalAlignment','center');

            end

        end

        %% --------------------------------------------------------
        % PANEL LABEL
        %% --------------------------------------------------------

        textm(...
            26.2,...
            67.8,...
            panelLabels{tileNo},...
            'FontName','Times New Roman',...
            'FontSize',10,...
            'FontWeight','bold',...
            'Color','k');

        %% --------------------------------------------------------
        % COLUMN TITLES
        %% --------------------------------------------------------

        if p == 1

            title(...
                columnTitles{u},...
                'FontName','Times New Roman',...
                'FontSize',12,...
                'FontWeight','bold');

        end

        %% --------------------------------------------------------
        % ROW TITLE ON FIRST COLUMN
        %% --------------------------------------------------------

%         if u == 1
%
%             textm(...
%                 6.5,...
%                 67.3,...
%                 rowTitles{p},...
%                 'FontName','Times New Roman',...
%                 'FontSize',10,...
%                 'FontWeight','bold',...
%                 'Rotation',90,...
%                 'HorizontalAlignment','center',...
%                 'VerticalAlignment','middle');
%
%         end

        %% --------------------------------------------------------
        % COLORBAR
        %
        % One colorbar per row.
        % Attached to third column.
        %% --------------------------------------------------------

        if u == 3

            cb = colorbar(...
                ax,...
                'eastoutside');

            %% ----------------------------------------------------
            % Tick positions = class centers
            %% ----------------------------------------------------

            cb.Ticks = 1:nBins(p);

            %% ----------------------------------------------------
            % Tick labels = actual JRP class centers
            %% ----------------------------------------------------

            cb.TickLabels = arrayfun(...
                @(x)sprintf('%.1f',x),...
                binCenters{p},...
                'UniformOutput',false);

            %% ----------------------------------------------------
            % Colorbar label
            %% ----------------------------------------------------

            cb.Label.String = 'JRP (years)';

            cb.Label.FontName = 'Times New Roman';

            cb.Label.FontSize = 10;

            cb.Label.FontWeight = 'normal';

            %% ----------------------------------------------------
            % Tick font
            %% ----------------------------------------------------

            cb.FontName = 'Times New Roman';

            cb.FontSize = 10;

            %% ----------------------------------------------------
            % No scientific notation
            %% ----------------------------------------------------

            if vmax(p) >= 1e3

                cb.Ruler.Exponent = ...
                    floor(log10(vmax(p)));

            else

                cb.Ruler.Exponent = 0;

            end

        end

        %% --------------------------------------------------------
        % FONT
        %% --------------------------------------------------------

        set(...
            ax,...
            'FontName','Times New Roman',...
            'FontSize',10);

        box on;

    end

end

%% ================================================================
% 14. STATIONARITY LEGEND
%
% Red edge   = Non-stationary (NS)
% Black edge = Stationary (S)
%% ================================================================

% Use the last map axes to create dummy legend handles.
% These handles do not appear on the map because their coordinates
% are NaN.

hNS = plotm(...
    NaN,...
    NaN,...
    'o',...
    'MarkerSize',8,...
    'MarkerFaceColor','w',...
    'MarkerEdgeColor',edgeColorNS,...
    'LineWidth',2.0);

hS = plotm(...
    NaN,...
    NaN,...
    'o',...
    'MarkerSize',8,...
    'MarkerFaceColor','w',...
    'MarkerEdgeColor',edgeColorS,...
    'LineWidth',2.0);

%% ---------------------------------------------------------------
% Create stationarity legend
%% ---------------------------------------------------------------

lg = legend(...
    [hNS hS],...
    {'Non-stationary','Stationary'},...
    'FontName','Times New Roman',...
    'FontSize',11,...
    'Orientation','horizontal',...
    'Box','off');

%% ---------------------------------------------------------------
% Place legend below the complete 4 × 3 tiled layout
%% ---------------------------------------------------------------

lg.Layout.Tile = 'South';

%% ================================================================
% 15. GLOBAL FONT
%% ================================================================

set(...
    findall(fig,'-property','FontName'),...
    'FontName','Times New Roman');


%% ================================================================
% 14. OUTPUT DIRECTORY
%% ================================================================

outFolder = ...
    'E:\Compound_Flooding\NSMCFFA_CF_Paper\NSMCFA_CF_JOH\Figures';

if ~exist(outFolder,'dir')

    mkdir(outFolder);

end

%% ================================================================
% 15. SAVE FIGURE
%% ================================================================

baseName = ...
    'Figure_8_Spatial_JRP_Uncertainty_100yr_OR_Neon';

%% ---------------------------------------------------------------
% PNG - 600 DPI
%% ---------------------------------------------------------------

print(...
    fig,...
    fullfile(outFolder,[baseName '.png']),...
    '-dpng',...
    '-r900');

%% ---------------------------------------------------------------
% TIFF - 600 DPI
%% ---------------------------------------------------------------

print(...
    fig,...
    fullfile(outFolder,[baseName '.tif']),...
    '-dtiff',...
    '-r900');

%% ---------------------------------------------------------------
% EPS
%% ---------------------------------------------------------------

print(...
    fig,...
    fullfile(outFolder,[baseName '.eps']),...
    '-depsc',...
    '-r900');

%% ---------------------------------------------------------------
% FIG
%% ---------------------------------------------------------------

savefig(...
    fig,...
    fullfile(outFolder,[baseName '.fig']));


