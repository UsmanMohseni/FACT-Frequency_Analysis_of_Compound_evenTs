function Copula_Parameter_Trend_Plot_Bivariate_Pair(int_MW_par, years, MW, No,AMS1)
    years = years(MW/2+1:end-MW/2);
    
    % Y-axis label
    y_label = {'\theta', '\theta', '\theta'};
    
    [~, NN] = size(int_MW_par);
    
    % Create the figure in centimeters
    figure(No);
    set(gcf, 'Color', 'w', 'Units', 'centimeters', ...
        'Position', [13, 5.60, 19, 5.5]); 

    % Colors for each time series
    tsColors = [
        0.2, 0.6, 0.8;  % Var1-2
        0.85, 0.33, 0.1; % Var1-3
        0.47, 0.67, 0.19 % Var2-3
    ];
    trendColor = [0, 0, 0];  % Black for trend line
    
    % Titles for each subplot
    pairTitles = {'(a)', '(b)', '(c)'};

%     % Extract variable labels from AMS1
%     label_PR  = char(string(AMS1{1,2}));
%     label_QR  = char(string(AMS1{1,3}));
%     label_TWL = char(string(AMS1{1,4}));
%     
%     % Define pair titles using variable abbreviations
%     pairTitles = {
%         ['(' label_PR(1:min(2,end)) '-' label_QR(1:min(2,end)) ')'], ...
%         ['(' label_PR(1:min(2,end)) '-' label_TWL(1:min(3,end)) ')'], ...
%         ['(' label_QR(1:min(2,end)) '-' label_TWL(1:min(3,end)) ')']
%     };
    
    tiledlayout(1, 3, "TileSpacing", "loose", "Padding", "compact")

    % Loop over three pairs
    for i = 1:3
        nexttile(i)

        % Plot the time series
        plot(int_MW_par(i, :), 'Color', tsColors(i, :), 'LineWidth', 1.5);
        hold on;

        % Fit and plot the trend line (always black)
        Coeff = polyfit(1:NN, int_MW_par(i, :), 1);
        Trend = polyval(Coeff, 1:NN);
        plot(1:NN, Trend, '-.', 'Color', trendColor, 'LineWidth', 1.25);

        % Calculate slope
        S = Coeff(1);

        % Add slope text (3 decimal places)
        text(0.425, 0.95, sprintf('S = %.3f', S), ...
            'Units', 'normalized', 'FontName', 'Times New Roman', ...
            'FontSize', 9, 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', ...
            'Color', 'k');

        % Axis limits
        xlim([1-0.5, NN+0.5]);  
        ylim([min(int_MW_par(i, :)) - 0.5, max(int_MW_par(i, :)) + 0.5]);  

        % X ticks and labels
        xticks(1:5:NN);  
        xticklabels(years(1:3:end));  
        xtickangle(0)

        % Labels
        xlabel('Year', 'FontName', 'Times New Roman', 'FontSize', 8, 'FontWeight', 'bold');
        ylabel(y_label{i}, 'FontName', 'Times New Roman', 'FontSize', 8, 'FontWeight', 'bold');

        % Title for each subplot
        title(pairTitles{i}, 'FontName', 'Times New Roman', 'FontSize', 10, 'FontWeight', 'bold');

        % Style
        set(gca, 'FontName', 'Times New Roman', 'FontSize', 10, ...
            'Box', 'on', 'TickDir', 'out', 'LineWidth', 1);
        hold off;
    end
end
