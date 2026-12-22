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

rowIdx   = 5;              

%% === Column mapping for 2x4 tiles ===

%  colTiles = [15 17 19 23;
%             14 16 18 22]; %% AND condition NS & S

colTiles = [9 11 13 21;
            15 17 19 23];  %% condition OR & AND (Stationary)

% colTiles = [8 10 12 20;
%             14 16 18 22];  %% condition OR & AND (Non Stationary)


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


%% === Plot 2x4 layout with colorbars east outside each row ===

figure('Name','Joint Return Period Tiles (Part 2)','NumberTitle','off'); 
set(gcf, 'Units', 'centimeters', 'Position', [5.3, 1.65, 22.5, 12.5]);

t1 = tiledlayout(2,4,'TileSpacing','compact','Padding','loose');

% Collect values for first row and second row separately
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
        
        % Plot sites on worldmap axes
        ax = worldmap([6 32],[67 91]);
        setm(ax,'Frame','on','Grid','on');

        
        % Turn meridian/parallel labels off selectively
        if r == 1
            setm(ax,'MeridianLabel','off');  % no x-axis labels for first row
        else
            setm(ax,'MeridianLabel','on');
        end
        if c ~= 1 && c ~= 5
            setm(ax,'ParallelLabel','off');  % y-axis labels only for 1st and 5th tile
        else
            setm(ax,'ParallelLabel','on');
        end
        
        load coastlines
        geoshow(ax, coastlat, coastlon,'Color','k','LineWidth',1.2);
        
        % Scatter plot of values
        scatterm(lat, lon, 80, vals, 'o', 'filled', 'MarkerEdgeColor','k');
        
        % Title as (a), (b), ...
        label = char(96 + (r-1)*4 + c);  % 97 = 'a'
        title(['(' label ')'],'FontWeight','bold','FontSize',12);
        
        % Color scale for this row
        colormap(parula);
        caxis([vminRow(r) vmaxRow(r)]);
    end
    
    % Add colorbar east outside for each row
        ax = nexttile((r-1)*4+4);  % use last tile of the row as reference
        cb = colorbar(ax,'eastoutside'); 
        cb.Layout.Tile = 'east';
        cb.Label.String = 'RP (Years)';
        cb.Label.FontWeight = 'bold';
        cb.FontSize = 11;
        
        % Adjust colorbar height and position
        pos = cb.Position;       % get current position [left bottom width height]
        pos(2) = 0.25 + (r-1)*0.45;  % adjust bottom for row 1 & 2
        pos(4) = 0.35;           % height of colorbar
        cb.Position = pos;

end






















%% === Plot 2x4 layout === "AND Condition"

figure('Name','Joint Return Period Tiles (Part 2)','NumberTitle','off');
set(gcf, 'Units', 'centimeters', 'Position', [5.3, 1.65, 22.5, 12.5]);

t1 = tiledlayout(2,4,'TileSpacing','compact','Padding','loose');

for r = 1:2
    for c = 1:4
        nexttile; hold on;
        
        colIdx = colTiles(r,c);
        
        % Extract values for this column from all sites
        vals = zeros(1, numel(files));
        for i = 1:numel(files)
            fname = fullfile(folder, files{i});
            T = readtable(fname);
            vals(i) = table2array(T(rowIdx, colIdx));
        end
        
        % Plot sites on worldmap axes
        ax = worldmap([6 32],[67 91]);
        setm(ax,'Frame','on','Grid','on');

        % Turn meridian/parallel labels off selectively
        if r == 1
            setm(ax,'MeridianLabel','off');  % no x-axis labels for first row
        else
            setm(ax,'MeridianLabel','on');
        end
        if c ~= 1 && c ~= 5
            setm(ax,'ParallelLabel','off');  % y-axis labels only for 1st and 5th tile
        else
            setm(ax,'ParallelLabel','on');
        end
        
        load coastlines
        geoshow(ax, coastlat, coastlon,'Color','k','LineWidth',1.2);
        
        % Scatter plot of values
        scatterm(lat, lon, 80, vals, 'o', 'filled', 'MarkerEdgeColor','k');
        
        % Title
        title(sprintf('Col %d', colIdx));
        
        % Color scale
        colormap(parula);
        caxis([vmin vmax]);
    end
end
