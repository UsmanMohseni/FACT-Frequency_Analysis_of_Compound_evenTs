function copula_trend_plot(int_MW_par,years,MW, No)
years=years(MW/2+1:end-MW/2);
    % Define legends, labels, and title
    LEG = {'PF & PD', 'Trend'; 'PF & PV', 'Trend'; 'PD & PV', 'Trend'};
    y_label = {'\theta', '\theta', '\theta'};
    TITLE = 'Trend in Frank Copula Parameter'; 

    [MM, NN] = size(int_MW_par);
    
    % Create the figure with appropriate size (in inches) for Word embedding
    figure(No);
    set(gcf, 'Color', 'w', 'Units', 'inches', 'Position', [1, 1, 5, 1.8]);  
    % [left, bottom, width, height] in inches

    % Define vibrant colors
    vibrantColor = [0.1, 0.62, 0.94];  % Bright blue for data lines
    trendColor = [0.85, 0.33, 0.1];    % Red-orange for trend lines
    tiledlayout(1,3,"TileSpacing","loose","Padding","compact")
    % Loop to create subplots
    for i = 1:3
        % subplot(1, 3, i);
        nexttile(i)

        % Plot the data line
        plot(int_MW_par(i, :), 'Color', vibrantColor, 'LineWidth', 1.5);
        hold on;

        % Fit and plot the trend line
        Coeff = polyfit(1:NN, int_MW_par(i, :), 1);
        Trend = polyval(Coeff, 1:NN);
        plot(1:NN, Trend, '-.', 'Color', trendColor, 'LineWidth', 2);

        % Adjust axis limits for zoomed-out view
        xlim([-5, NN + 5]);  % Extra space on the x-axis
        ylim([min(int_MW_par(i, :)) - 0.5, max(int_MW_par(i, :)) + 0.5]);  % Extra padding on y-axis
        xticks(1:10:NN);  % Show xticks at intervals of 5 units
        xticklabels(years(1:10:end));  % Display the corresponding years   
        xtickangle(45)
        % Set axis labels and legend
        xlabel('Year', 'FontName', 'Times New Roman', 'FontSize', 8,'FontWeight','bold');
        ylabel(y_label{i}, 'FontName', 'Times New Roman', 'FontSize', 8,'FontWeight','bold');
        % legend(LEG(i, :), 'Location', 'southoutside', 'Orientation', 'vertical');

        % % Add title to the first subplot only
        % if i == 1
        %     title(TITLE, 'FontName', 'Times New Roman', 'FontSize', 14, 'FontWeight', 'bold');
        % end

        % Improve plot appearance
        set(gca, 'FontName', 'Times New Roman', 'FontSize', 10, 'Box', 'on', ...
            'TickDir', 'out', 'LineWidth', 1);
        hold off;
    end


end
