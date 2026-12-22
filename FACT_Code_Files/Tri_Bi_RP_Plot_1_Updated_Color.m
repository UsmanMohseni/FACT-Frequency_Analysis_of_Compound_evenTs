clc;
clear all;
close all;

%% === Setup ===

folder = "E:\Compound_Flooding\Data\Code_Files_New";  

files = { ...
    "Paradip_JRP.xlsx", ...
    "Visakhapatnam_JRP.xlsx", ...
    "Chennai_JRP.xlsx", ...
    "Coachin_JRP.xlsx", ...
    "Mangalore_JRP.xlsx", ...
    "Mumbai_JRP.xlsx", ...
    "Okha_JRP.xlsx"};

locations = {'Paradip','Visakhapatnam','Chennai','Coachin','Mangalore','Mumbai','Okha'};
lat = [20.3, 17.7, 13.0, 9.9, 12.9, 19.0, 22.5];
lon = [86.7, 83.3, 80.3, 76.3, 74.8, 72.8, 69.1];

rowIdx   = 6;      % T= { 2, 5,10, 25, 50, 100] so 6 equal to 100        

%% === Column mapping for 2x4 tiles ===

% colTiles = [9 11 13 21;
%             8 10 12 20]; %% OR condition NS & S

% colTiles = [9 11 13 21;
%             15 17 19 23];  %% condition OR & AND (Stationary)

colTiles = [8 10 12 20;
            14 16 18 22];  %% condition OR & AND (Non Stationary)

%% === Collect all values for global color scale ===
allVals = [];
for r = 1:2
    for c = 1:4
        colIdx = colTiles(r,c);
        tmp = zeros(1,numel(files));
        for i = 1:numel(files)
            fname = fullfile(folder, files{i});
            T = readtable(fname);
            tmp(i) = table2array(T(rowIdx,colIdx));
        end
        allVals = [allVals tmp];
    end
end
vmin = min(allVals);
vmax = max(allVals);

%% === Plot 2x4 layout with row-wise colorbars ===
figure('Name','Joint Return Period Tiles (Part 1)','NumberTitle','off'); 
set(gcf, 'Units', 'centimeters', 'Position', [6.5, 3, 26, 12]);

t1 = tiledlayout(2,4,'TileSpacing','compact','Padding','loose');

% Collect values for each site/row/col
valsRow = zeros(numel(files), 4, 2);  % [site x col x row]
for r = 1:2
    for c = 1:4
        colIdx = colTiles(r,c);
        for i = 1:numel(files)
            fname = fullfile(folder, files{i});
            T = readtable(fname);
            valsRow(i,c,r) = table2array(T(rowIdx,colIdx));
        end
    end
end

% Determine separate color limits for each row
vminRow = [min(valsRow(:,:,1),[],'all'), min(valsRow(:,:,2),[],'all')];
vmaxRow = [max(valsRow(:,:,1),[],'all'), max(valsRow(:,:,2),[],'all')];

for r = 1:2
    for c = 1:4
        nexttile; hold on;
        
        vals = valsRow(:,c,r);
        
        % === World map axes ===
        ax = worldmap([6 27],[67 91]);
        setm(ax,'Frame','on','Grid','off');   % no grid
        
        % === Ocean background (blue outside land) ===
        setm(ax,'FFaceColor',[0.595, 0.765, 0.85]);    % base blue fill 
        
        % === Land polygons ===
        land = shaperead('landareas','UseGeoCoords',true);
        for k = 1:numel(land)
            latRange = [min(land(k).Lat) max(land(k).Lat)];
            lonRange = [min(land(k).Lon) max(land(k).Lon)];

            % Identify Sri Lanka via bounding box
            if latRange(1) > 5 && latRange(2) < 10.5 && lonRange(1) > 79 && lonRange(2) < 82.5
                geoshow(ax, land(k), 'FaceColor',[0.95 0.95 0.95]); % off white
            else
                geoshow(ax, land(k), 'FaceColor',[1.0, 0.89, 0.65]);   % light orange
            end
        end
        
        % === Coastlines (draw black outline on top) ===
        load coastlines
        geoshow(ax, coastlat, coastlon,'Color','k','LineWidth',1.2);
        
        % === Axis labels ===
        if r == 1
            setm(ax,'MeridianLabel','off');  
        else
            setm(ax,'MeridianLabel','on');
        end
        if c ~= 1 && c ~= 5
            setm(ax,'ParallelLabel','off');  
        else
            setm(ax,'ParallelLabel','on');
        end
        
        % === Scatter values ===
        scatterm(lat, lon, 80, vals, 'o', 'filled', 'MarkerEdgeColor','k');
        
        % === Title as (a), (b), ...
        label = char(96 + (r-1)*4 + c);  % 97 = 'a'
        title(['(' label ')'],'FontWeight','bold','FontSize',12);
        
        % === Colormap and scale ===
        colormap(flipud(winter));
        caxis([vminRow(r) vmaxRow(r)]);
        
        % === Add site numbers ===
        for i = 1:numel(lat)
            if i <= 3   % First three locations
                textm(lat(i)-1.8, lon(i)+0.25, num2str(i), ...
                    'FontSize', 10, 'FontWeight', 'bold', ...
                    'HorizontalAlignment', 'center');
            else        % Last four locations
                textm(lat(i)-1.75, lon(i)-0.25, num2str(i), ...
                    'FontSize', 10, 'FontWeight', 'bold', ...
                    'HorizontalAlignment', 'center');
            end
        end
    end
    
    % === Row-wise colorbars (aligned, non-overlapping) ===
if r == 1
    cb = colorbar('eastoutside');
    cb.Label.String = 'JRP (Years)';
    cb.Label.FontWeight = 'bold';
    cb.FontSize = 11;

    pos = cb.Position;
    pos(1) = 0.92;   
    pos(2) = 0.5685;   
    pos(3) = 0.02;   
    pos(4) = 0.345;   
    cb.Position = pos;

    % === Use scientific exponent for large numbers ===
    if max(abs(cb.Limits)) >= 1e5
        cb.Ruler.Exponent = floor(log10(max(abs(cb.Limits)))); % auto exponent
    else
        cb.Ruler.Exponent = 0; % no exponent
    end

elseif r == 2
    cb = colorbar('eastoutside');
    cb.Label.String = 'JRP (Years)';
    cb.Label.FontWeight = 'bold';
    cb.FontSize = 11;

    pos = cb.Position;
    pos(1) = 0.92;   
    pos(2) = 0.125;   
    pos(3) = 0.02;   
    pos(4) = 0.345;   
    cb.Position = pos;

    % === Use scientific exponent for large numbers ===
    if max(abs(cb.Limits)) >= 1e3
        cb.Ruler.Exponent = floor(log10(max(abs(cb.Limits)))); % auto exponent
    else
        cb.Ruler.Exponent = 0; % no exponent
    end
end

end


folderPath = 'E:\Compound_Flooding\Data\Joint_Return_Period_Plot\';  % Replace with your desired folder path

% Create the folder if it doesn't exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end

%Save the figure in the specified folder

% print(fullfile(folderPath, 'Spatial_Sta_JRP_Plot_2_Color'), '-dpng', '-r600');
% print(fullfile(folderPath, 'Spatial_Sta_JRP_Plot_2_Color'), '-dtiff', '-r600');
% savefig(fullfile(folderPath, 'Spatial_Sta_JRP_Plot_2_Color'));
% hgexport(gcf, fullfile(folderPath, 'Spatial_Sta_JRP_Plot_2_Color.eps'));
% print(gcf, fullfile(folderPath, 'Spatial_Sta_JRP_Plot_2_Color'), '-dmeta');

%Save the figure in the specified folder

print(fullfile(folderPath, 'Spatial_Non_Sta_JRP_Plot_2_Color'), '-dpng', '-r600');
print(fullfile(folderPath, 'Spatial_Non_Sta_JRP_Plot_2_Color'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Spatial_Non_Sta_JRP_Plot_2_Color'));
hgexport(gcf, fullfile(folderPath, 'Spatial_Non_Sta_JRP_Plot_2_Color.eps'));
print(gcf, fullfile(folderPath, 'Spatial_Non_Sta_JRP_Plot_2_Color'), '-dmeta');



