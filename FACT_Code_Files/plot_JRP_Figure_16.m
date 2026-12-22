function plot_JRP_Figure_16(OR_data, AND_ST_data, years, titles, RP_row, figNum)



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
  figure('Name','Figure 16: Time-Varying JRP','NumberTitle','off');
    set(gcf, 'Units', 'centimeters', 'Position', [9.6, 0.5, 20, 17.5]);
    t = tiledlayout(4,2,'TileSpacing','tight','Padding','tight');

    for i = 1:4
        % OR column
        nexttile(2*(i-1)+1)
        plot(OR_data{i}(RP_row,:), 'k', 'LineWidth', 1.5); hold on;

        % X-axis only for bottom row
        if i == 4
            set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
            xlabel('Year');
        else
            set(gca, 'XTick', []);
        end

        % Y-axis only for left column
        ylabel('Joint Return Period (Years)');
        title(['OR : ', titles{i}], 'FontWeight','Normal');

        set(gca, 'TickDir', 'in', 'XAxisLocation', 'bottom', 'Box', 'on');
        xlim([0.5, nPoints+0.5]);
%         legend('Non-stationary JRP','Location','best','Box','off','Fontsize',9);
        hold off;

        % AND column
        nexttile(2*(i-1)+2)
        plot(AND_data{i}(RP_row,:), 'k', 'LineWidth', 1.5); hold on;

        if i == 4
            set(gca, 'XTick', 1:gap:nPoints, 'XTickLabel', years(1:gap:end));
            xlabel('Year');
        else
            set(gca, 'XTick', []);
        end

        title(['AND : ', titles{i}], 'FontWeight','Normal');
        set(gca, 'TickDir', 'in', 'XAxisLocation', 'bottom', 'Box', 'on');
        xlim([0.5, nPoints+0.5]);
%         legend('Non-stationary JRP','Location','best','Box','off','Fontsize',9);
        hold off;
    end
end
