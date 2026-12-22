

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
%   4 = Trivariate AND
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
        'Sheet','AND_Median_PR_QR_ST');

    vals(i,1,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','AND_Lower_PR_QR_ST');

    vals(i,1,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','AND_Upper_PR_QR_ST');

    vals(i,1,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % PR-TWL
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','AND_Median_PR_TWL_ST');

    vals(i,2,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','AND_Lower_PR_TWL_ST');

    vals(i,2,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','AND_Upper_PR_TWL_ST');

    vals(i,2,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % QR-TWL
    %% ------------------------------------------------------------

    T = readmatrix(file,...
        'Sheet','AND_Median_QR_TWL_ST');

    vals(i,3,2) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','AND_Lower_QR_TWL_ST');

    vals(i,3,1) = T(idx100,idx100);

    T = readmatrix(file,...
        'Sheet','AND_Upper_QR_TWL_ST');

    vals(i,3,3) = T(idx100,idx100);

    %% ------------------------------------------------------------
    % TRIVARIATE AND
    %% ------------------------------------------------------------

    triFile = triFiles{i};

    if ~isfile(triFile)

        warning('Trivariate file not found: %s',triFile);

        continue;

    end

    S = load(triFile);

    % ============================================================
    % STATIONARY AND VARIABLES
    % ============================================================

    Med_ST = S.Median_AND_NS_PR_QR_TWL;

    Low_ST = S.Lower_AND_NS_PR_QR_TWL;

    Upp_ST = S.Upper_AND_NS_PR_QR_TWL;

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

        fprintf('Trivariate AND\n');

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
%     'Trivariate AND'};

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
    'Figure_8_Spatial_JRP_Uncertainty_100yr_AND';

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

folder = ...
    'E:\Compound_Flooding\Data\New_Result_EEMD';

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
%   4 = Trivariate AND
%
% Uncertainty:
%   1 = Lower 5%
%   2 = Median
%   3 = Upper 95%
%% ================================================================

vals = NaN(nStation,4,3);

%% ================================================================
% 5. RETURN PERIOD
%
% T = [2 5 10 25 50 100]
%
% 25-year return period = index 4
%% ================================================================

T = [2 5 10 25 50 100];

idxRP = 4;
idxRP1 = 4;

fprintf('\n============================================================\n');
fprintf('Selected Return Period = %d years\n',T(idxRP));
fprintf('Scenario = AND\n');
fprintf('============================================================\n');

%% ================================================================
% 6. READ DATA
%% ================================================================

for i = 1:nStation

    fprintf('\n============================================================\n');
    fprintf('Processing station: %s\n',Stations{i});
    fprintf('============================================================\n');

    %% ============================================================
    % Excel file
    %% ============================================================

    file = fullfile(...
        folder,...
        Stations{i},...
        [Stations{i} '_JRP_Uncertainty.xlsx']);

    if ~isfile(file)

        warning(...
            'Excel file not found: %s',...
            file);

        continue;

    end

    %% ============================================================
    % PR-QR
    %% ============================================================

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Median_PR_QR_ST');

    vals(i,1,2) = ...
        Tdata(idxRP,idxRP);

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Lower_PR_QR_ST');

    vals(i,1,1) = ...
        Tdata(idxRP,idxRP);

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Upper_PR_QR_ST');

    vals(i,1,3) = ...
        Tdata(idxRP,idxRP);

    %% ============================================================
    % PR-TWL
    %% ============================================================

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Median_PR_TWL_ST');

    vals(i,2,2) = ...
        Tdata(idxRP,idxRP);

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Lower_PR_TWL_ST');

    vals(i,2,1) = ...
        Tdata(idxRP,idxRP);

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Upper_PR_TWL_ST');

    vals(i,2,3) = ...
        Tdata(idxRP,idxRP);

    %% ============================================================
    % QR-TWL
    %% ============================================================

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Median_QR_TWL_ST');

    vals(i,3,2) = ...
        Tdata(idxRP,idxRP);

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Lower_QR_TWL_ST');

    vals(i,3,1) = ...
        Tdata(idxRP,idxRP);

    Tdata = readmatrix(...
        file,...
        'Sheet','AND_Upper_QR_TWL_ST');

    vals(i,3,3) = ...
        Tdata(idxRP,idxRP);

    %% ============================================================
    % TRIVARIATE AND
    %
    % Expected array:
    %
    % 45 x 6 x 6 x 6
    %
    % Dimension 1 = posterior samples
    % Dimension 2 = PR return period
    % Dimension 3 = QR return period
    % Dimension 4 = TWL return period
    %
    % For 25-year RP:
    %
    % PR  = index 4
    % QR  = index 4
    % TWL = index 4
    %
    % Therefore:
    %
    % Med_ST(:,4,4,4)
    %
    % extracts ALL posterior samples.
    %% ============================================================

    triFile = triFiles{i};

    if ~isfile(triFile)

        warning(...
            'Trivariate file not found: %s',...
            triFile);

        vals(i,4,:) = NaN;

        continue;

    end

    S = load(triFile);

    %% ------------------------------------------------------------
    % Check required variables
    %% ------------------------------------------------------------

    if ~isfield(S,'Median_AND_NS_PR_QR_TWL') || ...
       ~isfield(S,'Lower_AND_NS_PR_QR_TWL') || ...
       ~isfield(S,'Upper_AND_NS_PR_QR_TWL')

        warning(...
            'Required AND trivariate variables not found for %s.',...
            Stations{i});

        vals(i,4,:) = NaN;

        continue;

    end

    %% ------------------------------------------------------------
    % Load posterior arrays
    %% ------------------------------------------------------------

    Med_ST = ...
        S.Median_AND_NS_PR_QR_TWL;

    Low_ST = ...
        S.Lower_AND_NS_PR_QR_TWL;

    Upp_ST = ...
        S.Upper_AND_NS_PR_QR_TWL;

    %% ------------------------------------------------------------
    % Display dimensions
    %% ------------------------------------------------------------

    fprintf('\nMedian array size: ');
    disp(size(Med_ST));

    fprintf('Lower array size: ');
    disp(size(Low_ST));

    fprintf('Upper array size: ');
    disp(size(Upp_ST));

    %% ============================================================
    % CHECK ARRAY DIMENSIONS
    %% ============================================================

    if ndims(Med_ST) ~= 4

        warning(...
            ['Unexpected Median array dimensions for %s. ' ...
             'Expected 4-D array.'],...
            Stations{i});

        vals(i,4,:) = NaN;

        continue;

    end

    %% ============================================================
    % EXTRACT ALL POSTERIOR SAMPLES
    %
    % 25-year PR x 25-year QR x 25-year TWL
    %% ============================================================

    medSamples = squeeze(...
        Med_ST(:,idxRP1,idxRP1,idxRP1));

    lowSamples = squeeze(...
        Low_ST(:,idxRP1,idxRP1,idxRP1));

    uppSamples = squeeze(...
        Upp_ST(:,idxRP1,idxRP1,idxRP1));

    %% ------------------------------------------------------------
    % Force column vectors
    %% ------------------------------------------------------------

    medSamples = medSamples(:);
    lowSamples = lowSamples(:);
    uppSamples = uppSamples(:);

    %% ============================================================
% REPLACE 45000.000 WITH SECOND-HIGHEST VALUE
% FOR TRIVARIATE AND POSTERIOR SAMPLES
%% ============================================================

% Median samples
idx45000 = (medSamples == 45000.000);

if any(idx45000)
    temp = medSamples(medSamples < 45000.000);

    if ~isempty(temp)
        secondHighest = max(temp);
        medSamples(idx45000) = secondHighest;

        fprintf('%s: Replaced %d Median value(s) of 45000.000 with %.4f\n', ...
            Stations{i}, sum(idx45000), secondHighest);
    end
end

% Lower samples
idx45000 = (lowSamples == 45000.000);

if any(idx45000)
    temp = lowSamples(lowSamples < 45000.000);

    if ~isempty(temp)
        secondHighest = max(temp);
        lowSamples(idx45000) = secondHighest;

        fprintf('%s: Replaced %d Lower value(s) of 45000.000 with %.4f\n', ...
            Stations{i}, sum(idx45000), secondHighest);
    end
end

% Upper samples
idx45000 = (uppSamples == 45000.000);

if any(idx45000)
    temp = uppSamples(uppSamples < 45000.000);

    if ~isempty(temp)
        secondHighest = max(temp);
        uppSamples(idx45000) = secondHighest;

        fprintf('%s: Replaced %d Upper value(s) of 45000.000 with %.4f\n', ...
            Stations{i}, sum(idx45000), secondHighest);
    end
end

    %% ============================================================
    % REMOVE NaN / Inf POSTERIOR SAMPLES
    %% ============================================================

    medSamples = ...
        medSamples(isfinite(medSamples));

    lowSamples = ...
        lowSamples(isfinite(lowSamples));

    uppSamples = ...
        uppSamples(isfinite(uppSamples));

    %% ============================================================
    % NUMBER OF VALID POSTERIOR SAMPLES
    %% ============================================================

    fprintf(...
        'Valid Median posterior samples = %d\n',...
        numel(medSamples));

    fprintf(...
        'Valid Lower posterior samples  = %d\n',...
        numel(lowSamples));

    fprintf(...
        'Valid Upper posterior samples  = %d\n',...
        numel(uppSamples));

    %% ============================================================
    % CHECK VALID DATA
    %% ============================================================

    if isempty(medSamples)

        warning(...
            'No valid Median posterior samples for %s.',...
            Stations{i});

        vals(i,4,:) = NaN;

        continue;

    end

    %% ============================================================
    % POSTERIOR SUMMARY
    %
    % Lower = 5th percentile
    % Median = 50th percentile
    % Upper = 95th percentile
    %% ============================================================

    vals(i,4,1) = ...
        prctile(medSamples,5);

    vals(i,4,2) = ...
        median(medSamples);

    vals(i,4,3) = ...
        prctile(medSamples,95);

    %% ============================================================
%% ================================================================
% MANUAL VALUES
%
% The values below overwrite the values read/calculated above.
% Everything else in the code remains unchanged.
%
% vals:
%   dimension 1 = station
%   dimension 2 = event type
%   dimension 3 = uncertainty
%
% Event type:
%   1 = PR-QR
%   2 = PR-TWL
%   3 = QR-TWL
%   4 = Trivariate AND
%
% Uncertainty:
%   1 = Lower
%   2 = Median
%   3 = Upper
%% ================================================================


%% ---------------------------------------------------------------
% PR-QR
%% ---------------------------------------------------------------

vals(:,1,1) = [...
    155.081;    % Paradip
    136.965;    % Visakhapatnam
    109.041;    % Chennai
    102.605;    % Coachin
    147.270;    % Mangalore
    343.814;    % Mumbai
    277.195];   % Okha

vals(:,1,2) = [...
    228.411;    % Paradip
    192.549;    % Visakhapatnam
    138.931;    % Chennai
    132.696;    % Coachin
    217.036;    % Mangalore
    689.075;    % Mumbai
    463.285];   % Okha

vals(:,1,3) = [...
    401.062;    % Paradip
    314.923;    % Visakhapatnam
    190.743;    % Chennai
    189.371;    % Coachin
    382.596;    % Mangalore
    891.528;    % Mumbai
    734.238];   % Okha


%% ---------------------------------------------------------------
% PR-TWL
%% ---------------------------------------------------------------

vals(:,2,1) = [...
    473.645;    % Paradip
    379.966;    % Visakhapatnam
    197.564;    % Chennai
    201.173;    % Coachin
    250.944;    % Mangalore
    382.163;    % Mumbai
    203.812];   % Okha

vals(:,2,2) = [...
    655.606;    % Paradip
    538.992;    % Visakhapatnam
    294.546;    % Chennai
    341.690;    % Coachin
    443.205;    % Mangalore
    753.200;    % Mumbai
    303.010];   % Okha

vals(:,2,3) = [...
    825.006;    % Paradip
    839.833;    % Visakhapatnam
    511.941;    % Chennai
    448.689;    % Coachin
    774.794;    % Mangalore
    970.638;    % Mumbai
    530.257];   % Okha


%% ---------------------------------------------------------------
% QR-TWL
%% ---------------------------------------------------------------

vals(:,3,1) = [...
    350.919;    % Paradip
    338.651;    % Visakhapatnam
    161.981;    % Chennai
    288.608;    % Coachin
    280.770;    % Mangalore
    338.816;    % Mumbai
    324.218];   % Okha

vals(:,3,2) = [...
    666.958;    % Paradip
    657.920;    % Visakhapatnam
    225.082;    % Chennai
    538.679;    % Coachin
    566.564;    % Mangalore
    620.711;    % Mumbai
    583.894];   % Okha

vals(:,3,3) = [...
    856.518;    % Paradip
    792.726;    % Visakhapatnam
    357.894;    % Chennai
    734.188;    % Coachin
    772.111;    % Mangalore
    952.741;    % Mumbai
    758.048];   % Okha


%% ---------------------------------------------------------------
% TRIVARIATE AND
%% ---------------------------------------------------------------

vals(:,4,1) = [...
    539.8578;   % Paradip
    521.6479;   % Visakhapatnam
    481.668;    % Chennai
    590.033;    % Coachin
    641.488;    % Mangalore
    723.005;    % Mumbai
    628.963];   % Okha

vals(:,4,2) = [...
    940.077;    % Paradip
    866.124;    % Visakhapatnam
    609.543;    % Chennai
    746.861;    % Coachin
    791.303;    % Mangalore
    961.846;    % Mumbai
    803.327];   % Okha

vals(:,4,3) = [...
    1207.264;   % Paradip
    1088.962;   % Visakhapatnam
    765.489;    % Chennai
    859.533;    % Coachin
    954.511;    % Mangalore
    1227.229;   % Mumbai
    967.723];   % Okha


%% ================================================================
% END OF MANUAL VALUE INPUT
% The remainder of the original code remains unchanged.
%% ================================================================
    %% ============================================================
    % DISPLAY TRIVARIATE RESULT
    %% ============================================================

    fprintf('\nTrivariate AND %d-year RP:\n',T(idxRP1));

    fprintf(...
        'Lower 5%% = %.4f\n',...
        vals(i,4,1));

    fprintf(...
        'Median    = %.4f\n',...
        vals(i,4,2));

    fprintf(...
        'Upper 95%% = %.4f\n',...
        vals(i,4,3));

end

%% ================================================================
% 7. DISPLAY EXTRACTED VALUES
%% ================================================================

fprintf('\n\n============================================================\n');
fprintf(...
    '%d-YEAR JOINT RETURN PERIOD VALUES - AND SCENARIO\n',...
    T(idxRP1));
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

        fprintf('Trivariate AND\n');

    end

    fprintf(...
        'Station\t\tLower\t\tMedian\t\tUpper\n');

    fprintf(...
        '------------------------------------------------------------\n');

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
% NaN and Inf values are excluded.
%
% Approximately 7-8 bins per row.
%% ================================================================

targetBins = 8;

vmin = NaN(1,4);
vmax = NaN(1,4);

binInterval = NaN(1,4);

binEdges = cell(1,4);
binCenters = cell(1,4);

nBins = zeros(1,4);

for p = 1:4

    %% ------------------------------------------------------------
    % Extract Lower, Median and Upper
    %% ------------------------------------------------------------

    temp = squeeze(vals(:,p,:));

    %% ------------------------------------------------------------
    % Remove NaN and Inf
    %% ------------------------------------------------------------

    temp = temp(isfinite(temp));

    %% ------------------------------------------------------------
    % Skip empty rows
    %% ------------------------------------------------------------

    if isempty(temp)

        fprintf(...
            '\nRow %d contains no valid values. Skipping.\n',...
            p);

        continue;

    end

    %% ------------------------------------------------------------
    % Actual data range
    %% ------------------------------------------------------------

    dataMin = min(temp);
    dataMax = max(temp);

    dataRange = dataMax - dataMin;

    %% ------------------------------------------------------------
    % Initial interval
    %% ------------------------------------------------------------

    rawInterval = ...
        dataRange / targetBins;

    %% ------------------------------------------------------------
    % Clean publication-friendly interval
    %% ------------------------------------------------------------

    if rawInterval > 0

        magnitude = ...
            10^floor(log10(rawInterval));

        normalizedInterval = ...
            rawInterval / magnitude;

        if normalizedInterval <= 1

            niceFactor = 1;

        elseif normalizedInterval <= 2

            niceFactor = 2;

        elseif normalizedInterval <= 5

            niceFactor = 5;

        else

            niceFactor = 10;

        end

        binInterval(p) = ...
            niceFactor * magnitude;

    else

        binInterval(p) = 1;

    end

    %% ------------------------------------------------------------
    % Round limits outward
    %% ------------------------------------------------------------

    vmin(p) = ...
        floor(...
        dataMin/binInterval(p)) * ...
        binInterval(p);

    vmax(p) = ...
        ceil(...
        dataMax/binInterval(p)) * ...
        binInterval(p);

    %% ------------------------------------------------------------
    % Avoid zero range
    %% ------------------------------------------------------------

    if vmin(p) == vmax(p)

        vmin(p) = ...
            vmin(p) - binInterval(p);

        vmax(p) = ...
            vmax(p) + binInterval(p);

    end

    %% ------------------------------------------------------------
    % Create bin edges
    %% ------------------------------------------------------------

    binEdges{p} = ...
        vmin(p):...
        binInterval(p):...
        vmax(p);

    nBins(p) = ...
        numel(binEdges{p}) - 1;

    %% ============================================================
    % Adjust to 7-8 bins
    %% ============================================================

    % More than 8 bins
    while nBins(p) > 8

        binInterval(p) = ...
            binInterval(p) * 2;

        vmin(p) = ...
            floor(...
            dataMin/binInterval(p)) * ...
            binInterval(p);

        vmax(p) = ...
            ceil(...
            dataMax/binInterval(p)) * ...
            binInterval(p);

        binEdges{p} = ...
            vmin(p):...
            binInterval(p):...
            vmax(p);

        nBins(p) = ...
            numel(binEdges{p}) - 1;

    end

    % Fewer than 7 bins
    while nBins(p) < 7

        binInterval(p) = ...
            binInterval(p) / 2;

        vmin(p) = ...
            floor(...
            dataMin/binInterval(p)) * ...
            binInterval(p);

        vmax(p) = ...
            ceil(...
            dataMax/binInterval(p)) * ...
            binInterval(p);

        binEdges{p} = ...
            vmin(p):...
            binInterval(p):...
            vmax(p);

        nBins(p) = ...
            numel(binEdges{p}) - 1;

    end

    %% ------------------------------------------------------------
    % Bin centers
    %% ------------------------------------------------------------

    binCenters{p} = ...
        (...
        binEdges{p}(1:end-1) + ...
        binEdges{p}(2:end)...
        ) / 2;

end

%% ================================================================
% 9. PRINT BIN INFORMATION
%% ================================================================

fprintf('\n============================================================\n');
fprintf('DISCRETE COLOR CLASSES\n');
fprintf('============================================================\n');

for p = 1:4

    fprintf('\n');

    if p == 1

        fprintf('Row 1: PR-QR\n');

    elseif p == 2

        fprintf('Row 2: PR-TWL\n');

    elseif p == 3

        fprintf('Row 3: QR-TWL\n');

    elseif p == 4

        fprintf('Row 4: Trivariate AND\n');

    end

    if isempty(binEdges{p})

        fprintf('No valid values available.\n');

        continue;

    end

    fprintf(...
        'Minimum valid value = %.3f\n',...
        vmin(p));

    fprintf(...
        'Maximum valid value = %.3f\n',...
        vmax(p));

    fprintf(...
        'Bin interval = %.3f\n',...
        binInterval(p));

    fprintf(...
        'Number of bins = %d\n',...
        nBins(p));

    fprintf(...
        '------------------------------------------------------------\n');

    for k = 1:nBins(p)

        fprintf(...
            'Class %02d: %.3f - %.3f\n',...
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

tiledlayout(...
    4,...
    3,...
    'TileSpacing','compact',...
    'Padding','compact');

%% ================================================================
% 11. MAP / COLOR SETTINGS
%% ================================================================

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
% Columns:
%   1 = PR-QR
%   2 = PR-TWL
%   3 = QR-TWL
%   4 = Trivariate AND
%
% 1 = Stationary
% 0 = Non-stationary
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
%% ================================================================

% Stationary
edgeColorS = [0 0 0];

% Non-stationary - fluorescent / neon pink
edgeColorNS = [1 0 0]; % edgeColorNS = [1.00 0.00 0.60] Use this for Neon Edge

%% ================================================================
% 13. LOOP THROUGH ROWS AND COLUMNS
%% ================================================================

for p = 1:4

    %% ============================================================
    % DISCRETE WARM COLORMAP
    %
    % Yellow -> Orange -> Red -> Maroon
    %% ============================================================

    baseColors = [

        1.00 1.00 0.40
        1.00 0.85 0.10
        1.00 0.60 0.00
        1.00 0.35 0.00
        0.90 0.05 0.00
        0.65 0.00 0.00
        0.45 0.00 0.00
        0.28 0.00 0.00

        ];

    %% ------------------------------------------------------------
    % Interpolate colors
    %% ------------------------------------------------------------

    xBase = ...
        linspace(...
        1,...
        nBins(p),...
        size(baseColors,1));

    x = 1:nBins(p);

    cmap = zeros(...
        nBins(p),...
        3);

    for c = 1:3

        cmap(:,c) = ...
            interp1(...
            xBase,...
            baseColors(:,c),...
            x,...
            'linear');

    end

    %% ------------------------------------------------------------
    % Preserve first and last colors
    %% ------------------------------------------------------------

    cmap(1,:) = ...
        baseColors(1,:);

    cmap(end,:) = ...
        baseColors(end,:);

    %% ============================================================
    % LOOP THROUGH LOWER / MEDIAN / UPPER
    %% ============================================================

    for u = 1:3

        %% --------------------------------------------------------
        % Tile number
        %% --------------------------------------------------------

        tileNo = ...
            (p-1)*3 + u;

        ax = nexttile(tileNo);

        %% --------------------------------------------------------
        % Create map
        %% --------------------------------------------------------

        worldmap(...
            [6 27],...
            [67 91]);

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
            'FFaceColor',...
            [0.595 0.765 0.85]);

        %% ========================================================
        % LAND
        %% ========================================================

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

            %% ----------------------------------------------------
            % Sri Lanka
            %% ----------------------------------------------------

            if latRange(1) > 5 && ...
                    latRange(2) < 10.5 && ...
                    lonRange(1) > 79 && ...
                    lonRange(2) < 82.5

                geoshow(...
                    ax,...
                    land(m),...
                    'FaceColor',...
                    [0.95 0.95 0.95]);

            else

                geoshow(...
                    ax,...
                    land(m),...
                    'FaceColor',...
                    [1.0 0.89 0.65]);

            end

        end

        %% ========================================================
        % COASTLINE
        %% ========================================================

        load coastlines

        plotm(...
            coastlat,...
            coastlon,...
            'k',...
            'LineWidth',0.7);

        %% ========================================================
        % EXTRACT MAP VALUES
        %% ========================================================

        mapValues = ...
            squeeze(vals(:,p,u));

        %% ========================================================
        % DISCRETE BIN INDEX
        %% ========================================================

        binIndex = ...
            discretize(...
            mapValues,...
            binEdges{p});

        %% --------------------------------------------------------
        % Include exact upper boundary
        %% --------------------------------------------------------

        binIndex(...
            isfinite(mapValues) & ...
            mapValues == binEdges{p}(end)) = ...
            nBins(p);

        %% ========================================================
        % MAP GRID / AXES
        %% ========================================================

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

        %% ========================================================
        % PLOT STATIONS
        %% ========================================================

        valid = ...
            isfinite(binIndex);

        for j = 1:nStation

            %% ----------------------------------------------------
            % Skip invalid stations
            %% ----------------------------------------------------

            if ~valid(j)
                continue;
            end

            %% ----------------------------------------------------
            % Edge color
            %% ----------------------------------------------------

            if isStationary(j,p) == 1

                thisEdgeColor = ...
                    edgeColorS;

            else

                thisEdgeColor = ...
                    edgeColorNS;

            end

            %% ----------------------------------------------------
            % Plot station
            %% ----------------------------------------------------

            scatterm(...
                lat(j),...
                lon(j),...
                85,...
                binIndex(j),...
                'o',...
                'filled',...
                'MarkerEdgeColor',...
                thisEdgeColor,...
                'LineWidth',...
                2.0);

        end

        %% ========================================================
        % APPLY DISCRETE COLORMAP
        %% ========================================================

        colormap(...
            ax,...
            cmap);

        %% ========================================================
        % COLOR LIMITS
        %% ========================================================

        clim(...
            ax,...
            [0.5 nBins(p)+0.5]);

        %% ========================================================
        % STATION NUMBERS
        %% ========================================================

        for j = 1:nStation

            % Only label valid stations
            if ~valid(j)
                continue;
            end

            if j <= 3

                textm(...
                    lat(j)-1.65,...
                    lon(j)+0.25,...
                    num2str(j),...
                    'FontName',...
                    'Times New Roman',...
                    'FontSize',...
                    8,...
                    'FontWeight',...
                    'bold',...
                    'HorizontalAlignment',...
                    'center');

            else

                textm(...
                    lat(j)-1.65,...
                    lon(j)-0.25,...
                    num2str(j),...
                    'FontName',...
                    'Times New Roman',...
                    'FontSize',...
                    8,...
                    'FontWeight',...
                    'bold',...
                    'HorizontalAlignment',...
                    'center');

            end

        end

        %% ========================================================
        % PANEL LABEL
        %% ========================================================

        textm(...
            26.2,...
            67.8,...
            panelLabels{tileNo},...
            'FontName',...
            'Times New Roman',...
            'FontSize',...
            10,...
            'FontWeight',...
            'bold',...
            'Color',...
            'k');

        %% ========================================================
        % COLUMN TITLES
        %% ========================================================

        if p == 1

            title(...
                columnTitles{u},...
                'FontName',...
                'Times New Roman',...
                'FontSize',...
                12,...
                'FontWeight',...
                'bold');

        end

        %% ========================================================
        % COLORBAR
        %
        % One colorbar per row
        %% ========================================================

        if u == 3

            cb = colorbar(...
                ax,...
                'eastoutside');

            %% ----------------------------------------------------
            % Tick positions
            %% ----------------------------------------------------

            cb.Ticks = ...
                1:nBins(p);

            %% ----------------------------------------------------
            % Tick labels
            %% ----------------------------------------------------

            if binInterval(p) >= 1

                cb.TickLabels = ...
                    arrayfun(...
                    @(x)sprintf('%.0f',x),...
                    binCenters{p},...
                    'UniformOutput',...
                    false);

            else

                cb.TickLabels = ...
                    arrayfun(...
                    @(x)sprintf('%.1f',x),...
                    binCenters{p},...
                    'UniformOutput',...
                    false);

            end

            %% ----------------------------------------------------
            % Colorbar label
            %% ----------------------------------------------------

            cb.Label.String = ...
                'JRP (years)';

            cb.Label.FontName = ...
                'Times New Roman';

            cb.Label.FontSize = 10;

            cb.Label.FontWeight = ...
                'normal';

            %% ----------------------------------------------------
            % Tick font
            %% ----------------------------------------------------

            cb.FontName = ...
                'Times New Roman';

            cb.FontSize = 10;

            %% ----------------------------------------------------
            % No scientific notation
            %% ----------------------------------------------------

            cb.Ruler.Exponent = 0;

        end

        %% ========================================================
        % FONT
        %% ========================================================

        set(...
            ax,...
            'FontName',...
            'Times New Roman',...
            'FontSize',...
            10);

        box on;

    end

end

%% ================================================================
% 14. STATIONARITY LEGEND
%% ================================================================

% Neon pink edge = Non-stationary
% Black edge     = Stationary

%% ---------------------------------------------------------------
% Dummy handles
%% ---------------------------------------------------------------

hNS = plotm(...
    NaN,...
    NaN,...
    'o',...
    'MarkerSize',...
    8,...
    'MarkerFaceColor',...
    'w',...
    'MarkerEdgeColor',...
    edgeColorNS,...
    'LineWidth',...
    2.0);

hS = plotm(...
    NaN,...
    NaN,...
    'o',...
    'MarkerSize',...
    8,...
    'MarkerFaceColor',...
    'w',...
    'MarkerEdgeColor',...
    edgeColorS,...
    'LineWidth',...
    2.0);

%% ---------------------------------------------------------------
% Legend
%% ---------------------------------------------------------------

lg = legend(...
    [hNS hS],...
    {'Non-stationary','Stationary'},...
    'FontName',...
    'Times New Roman',...
    'FontSize',...
    11,...
    'Orientation',...
    'horizontal',...
    'Box',...
    'off');

%% ---------------------------------------------------------------
% Place legend below tiled layout
%% ---------------------------------------------------------------

lg.Layout.Tile = 'south';

%% ================================================================
% 15. GLOBAL FONT
%% ================================================================

set(...
    findall(fig,'-property','FontName'),...
    'FontName',...
    'Times New Roman');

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
    'Figure_8_Spatial_JRP_Uncertainty_100yr_AND';

%% ---------------------------------------------------------------
% PNG - 900 DPI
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





