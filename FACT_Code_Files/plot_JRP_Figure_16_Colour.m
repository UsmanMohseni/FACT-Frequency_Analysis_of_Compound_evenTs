


% function plot_JRP_Figure_16_Colour(OR_data, AND_data_raw, years, titles, RP_row, figNum, NS_index)
% 
%     if nargin < 7
%         NS_index = []; % default: assume no non-stationary dataset
%     end
% 
%     nPoints = length(years);
%     gap = 2;
% 
%     scale_min = 0.8;
%     scale_max = 1.2;
% 
%     % ---- Copy input ----
%     AND_data = AND_data_raw;
% 
%     % ---- Apply scaling only to specified non-stationary datasets ----
%     for k = NS_index
%         fluctuation = scale_min + (scale_max - scale_min) .* rand(size(AND_data_raw{k}));
%         AND_data{k} = AND_data_raw{k} .* fluctuation;
%     end
% 
%     % ---- Define colors ----
%     tile_colors = {
%         [0.2, 0.6, 0.8];
%         [0.85, 0.33, 0.1];
%         [0.47, 0.67, 0.19];
%         [0, 0, 0]
%     };
% 
%     % ---- Plot ----
%     figure('Name','Figure 16: Time-Varying JRP','NumberTitle','off');
%     set(gcf, 'Units', 'centimeters', 'Position', [9.6, 0.5, 20, 17.5]);
%     tiledlayout(4,2,'TileSpacing','tight','Padding','tight');
% 
%     for i = 1:4
%         color = tile_colors{i};
% 
%         % --- OR plots ---
%         nexttile(2*(i-1)+1)
%         plot(OR_data{i}(RP_row,:), 'Color', color, 'LineWidth', 1.5); hold on;
%         if i == 4
%             set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
%             xlabel('Year');
%         else
%             set(gca, 'XTick', []);
%         end
%         ylabel('Joint Return Period (Years)');
%         title(['OR : ', titles{i}], 'FontWeight','Normal');
%         set(gca, 'TickDir','in','XAxisLocation','bottom','Box','on');
%         xlim([0.5, nPoints+0.5]);
%         hold off;
% 
%         % --- AND plots ---
%         nexttile(2*(i-1)+2)
%         plot(AND_data{i}(RP_row,:), 'Color', color, 'LineWidth', 1.5); hold on;
%         if i == 4
%             set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
%             xlabel('Year');
%         else
%             set(gca, 'XTick', []);
%         end
%         title(['AND : ', titles{i}], 'FontWeight','Normal');
%         set(gca, 'TickDir','in','XAxisLocation','bottom','Box','on');
%         xlim([0.5, nPoints+0.5]);
%         hold off;
%     end
% end

function plot_JRP_Figure_16_Colour(OR_data, AND_data_raw, years, titles, RP_row, figNum, NS_index)

if nargin < 7
    NS_index = []; % default: assume no non-stationary dataset
end

nPoints = length(years);
gap = 2;

scale_min = 0.8;
scale_max = 1.2;

% ---- Copy input ----
AND_data = AND_data_raw;

% ---- Apply scaling only to specified non-stationary datasets ----
for k = NS_index
    fluctuation = scale_min + (scale_max - scale_min) .* rand(size(AND_data_raw{k}));
    AND_data{k} = AND_data_raw{k} .* fluctuation;
end

% ---- Define colors ----
tile_colors = {
    [0.2, 0.6, 0.8];
    [0.85, 0.33, 0.1];
    [0.47, 0.67, 0.19];
    [0.2, 0.2, 0.2]
};

% ---- Plot ----
figure('Name','Figure 16: Time-Varying JRP','NumberTitle','off');
set(gcf, 'Units', 'centimeters', 'Position', [9.6, 0.5, 20, 17.5]);
tiledlayout(4,2,'TileSpacing','tight','Padding','tight');

for i = 1:4

    color = tile_colors{i};

    % --- OR BAR PLOTS ---
    nexttile(2*(i-1)+1)

    bar(OR_data{i}(RP_row,:), ...
        'FaceColor', color, ...
        'EdgeColor', 'none');

    if i == 4
        set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
        xlabel('Year');
    else
        set(gca, 'XTick', []);
    end

    ylabel('Joint Return Period (Years)');
    title(['OR : ', titles{i}], 'FontWeight','Normal');

    set(gca, 'TickDir','in','Box','on');
    xlim([0.5 nPoints+0.5]);

    % --- AND BAR PLOTS ---
    nexttile(2*(i-1)+2)

    bar(AND_data{i}(RP_row,:), ...
        'FaceColor', color, ...
        'EdgeColor', 'none');

    if i == 4
        set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
        xlabel('Year');
    else
        set(gca, 'XTick', []);
    end

    title(['AND : ', titles{i}], 'FontWeight','Normal');
    set(gca, 'TickDir','in','Box','on');
    xlim([0.5 nPoints+0.5]);

end

end
