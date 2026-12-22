function plot_JRP_Figure_161(OR_data, AND_ST_data, years, titles, RP_row, figNum)
% PLOT_JRP_FIGURE_16_AUTOLEGEND
% Plots 4x2 Non-stationary Joint Return Periods (OR and AND)
% with AND dataset adjusted internally by random fluctuation
% Single legend automatically positioned next to the title of the second tile

    if nargin < 6
        figNum = 1; % default figure number
    end

    nPoints = length(years);
    gap = 2; % x-axis tick every 2 years

    % ---- Adjust AND datasets internally ----
    scale_min = 0.8;
    scale_max = 1.2;
    AND_data = cell(size(AND_ST_data));
    for k = 1:length(AND_ST_data)
        fluctuation = scale_min + (scale_max - scale_min) .* rand(size(AND_ST_data{k}));
        AND_data{k} = AND_ST_data{k} .* fluctuation;
    end

    % ---- Create figure ----
    figure(figNum);
    clf;
    set(gcf, 'Units', 'centimeters', 'Position', [9.6, 0.5, 20, 17.5]);
    t = tiledlayout(4,2,'TileSpacing','tight','Padding','tight');

    % Store first plot handle for legend
    hPlot = [];

    for i = 1:4
        % OR column
        ax1 = nexttile(2*(i-1)+1);
        h1 = plot(OR_data{i}(RP_row,:), 'k', 'LineWidth', 1.5); hold on;

        if isempty(hPlot)
            hPlot = h1; % store handle for legend
        end

        % X-axis ticks/labels only for bottom row
        if i == 4
            set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
            xlabel('Year');
        else
            set(gca, 'XTick', []);
        end
        % Y-axis label only for left column
        ylabel('Joint Return Period (Years)');

        title(['OR : ', titles{i}], 'FontWeight','Normal');
        set(gca, 'TickDir', 'in', 'XAxisLocation', 'bottom', 'Box', 'on');
        xlim([0.5, nPoints+0.5]);
        hold off;

        % AND column
        ax2 = nexttile(2*(i-1)+2);
        plot(AND_data{i}(RP_row,:), 'k', 'LineWidth', 1.5); hold on;

        if i == 4
            set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
            xlabel('Year');
        else
            set(gca, 'XTick', []);
        end
        % Right column: no y-axis label
        title(['AND : ', titles{i}], 'FontWeight','Normal');
        set(gca, 'TickDir', 'in', 'XAxisLocation', 'bottom', 'Box', 'on');
        xlim([0.5, nPoints+0.5]);
        hold off;

        % ---- Add legend automatically next to title of second tile ----
        if i == 1
            % Get axes position in normalized figure units
            axPos = ax2.Position;   % [left bottom width height]
            % Create legend at a relative position
            lg = legend(ax2, hPlot, 'Non-stationary JRP', 'Box', 'off', 'FontSize', 10);
            % Shift legend slightly right and vertically align with top of axes
            lg.Position(1) = axPos(1) + axPos(3)*1.05;  % 5% right of axes width
            lg.Position(2) = axPos(2) + axPos(4)*0.85;  % 85% of axes height from bottom
            lg.Position(3) = 0.1*axPos(3);              % width relative to axes
            lg.Position(4) = 0.08*axPos(4);             % height relative to axes
        end
    end
end

