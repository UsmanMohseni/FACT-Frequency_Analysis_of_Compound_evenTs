function Copula_Parameter_Trend_Plot_Bivariate(int_MW_par, years, MW, No)

    % Moving-window center years
    years = years(MW/2+1:end-MW/2);

    % Number of bivariate copula parameter series
    [nPairs, NN] = size(int_MW_par);

    if nPairs < 1
        error('int_MW_par must contain at least one copula parameter series.');
    end

    % Create figure in centimeters
    figure(No);
    clf;
    set(gcf, 'Color', 'w', 'Units', 'centimeters', ...
        'Position', [18, 7, 11, 6.5]); 

    % Color for P-Q copula
    tsColor = [0.2, 0.6, 0.8];
    trendColor = [0, 0, 0];

    % Bivariate pair title
    pairTitle = '';

    % Y-axis label
    y_label = '\theta';

    tiledlayout(1, 1, 'TileSpacing', 'loose', 'Padding', 'compact');

    % Plot the PR-QR copula parameter
    nexttile;

    plot(1:NN, int_MW_par(1, :), ...
        'Color', tsColor, 'LineWidth', 1.5);
    hold on;

    % Fit and plot linear trend
    Coeff = polyfit(1:NN, int_MW_par(1, :), 1);
    Trend = polyval(Coeff, 1:NN);

    plot(1:NN, Trend, '-.', ...
        'Color', trendColor, 'LineWidth', 1.25);

    % Calculate trend slope
    S = Coeff(1);

    text(0.95, 0.95, sprintf('S = %.3f', S), ...
        'Units', 'normalized', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 10, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'right', ...
        'VerticalAlignment', 'top', ...
        'Color', 'k');

    % Axis limits
    xlim([1-0.5, NN+0.5]);

    ymin = min(int_MW_par(1, :));
    ymax = max(int_MW_par(1, :));
    yrange = ymax - ymin;

    if yrange == 0
        yrange = max(abs(ymin), 1);
    end

    ylim([ymin - 0.05*yrange, ymax + 0.05*yrange]);

    % X ticks and year labels
%     nYears = min(NN, numel(years));
%     tick_idx = unique([1:3:nYears, nYears]);
% 
%     xticks(tick_idx);
%     xticklabels(years(tick_idx));
%     xtickangle(0);

        xticks(1:3:NN);  
        xticklabels(years(1:3:end));  
        xtickangle(0)

    % Labels and title
    xlabel('Years', 'FontName', 'Times New Roman', ...
        'FontSize', 10, 'FontWeight', 'bold');

    ylabel(y_label, 'FontName', 'Times New Roman', ...
        'FontSize', 10, 'FontWeight', 'bold');

    title(pairTitle, 'FontName', 'Times New Roman', ...
        'FontSize', 12, 'FontWeight', 'bold');

    % Axis styling
    set(gca, 'FontName', 'Times New Roman', ...
        'FontSize', 10, 'Box', 'on', ...
        'TickDir', 'out', 'LineWidth', 1);

    hold off;

end