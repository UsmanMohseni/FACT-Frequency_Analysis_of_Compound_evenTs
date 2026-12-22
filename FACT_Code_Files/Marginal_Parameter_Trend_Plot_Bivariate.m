function Marginal_Parameter_Trend_Plot_Bivariate(AMS1,int_MW_par1, dist_type, years, MW, No)

    years = years(MW/2+1:end-MW/2);

    % Number of time steps
    [~, NN] = size(int_MW_par1(:, :, 1));

    % Create figure in centimeters
    figure(No);
    clf;
    set(gcf, 'Color', 'w', 'Units', 'centimeters', ...
        'Position', [13, 3.25, 17.15, 10.25]);

    % Plot order: PR scale, PR location, QR scale, QR location
    plotindex = [1, 2, 3, 4];

    % Colors: Precipitation and River Discharge
    tsColors = [
        0.3, 0.6, 0.1;  % Green: Precipitation
        0.1, 0.4, 0.8   % Blue: River Discharge
    ];

    trendColor = [0, 0, 0];

%     TITLE = {
%         'Precipitation';
%         'Precipitation';
%         'River Discharge';
%         'River Discharge'
%     };

        TITLE = {
            char(string(AMS1{1,2}));
            char(string(AMS1{1,2}));
            char(string(AMS1{1,3}));
            char(string(AMS1{1,3}))
        };
        
        % Format river discharge units with superscript 3
        TITLE{3} = strrep(TITLE{3}, 'm3/sec', 'm^3/s');
        TITLE{4} = strrep(TITLE{4}, 'm3/sec', 'm^3/s');
        
        TITLE{3} = strrep(TITLE{3}, 'm3/s', 'm^3/s');
        TITLE{4} = strrep(TITLE{4}, 'm3/s', 'm^3/s');

    tiledlayout(2, 2, ...
        'TileSpacing', 'loose', 'Padding', 'compact');

    % Loop over the two variables: PR and QR
    for j = 1:2

        switch lower(dist_type{j})

            case 'gev'
                y_label = {'\sigma', '\mu'};
                param_idx = [2, 3];
                scale_param_row = 2;

            case 'gp'
                y_label = {'\sigma', '\gamma'};
                param_idx = [1, 2];
                scale_param_row = 1;

            case 'gamma'
                y_label = {'\alpha', '\beta'};
                param_idx = [1, 2];
                scale_param_row = 2;

            case {'lognormal', 'normal', 'ev', 'logistic'}
                y_label = {'\mu', '\sigma'};
                param_idx = [1, 2];
                scale_param_row = 2;

            case 'weibull'
                y_label = {'\alpha', '\beta'};
                param_idx = [1, 2];
                scale_param_row = 2;

            otherwise
                error('Unsupported distribution: %s', dist_type{j});
        end

        % Extract parameters for the current variable
        int_MW_par = int_MW_par1(:, :, j);

        % Correct non-positive scale parameters for plotting
        if any(int_MW_par(scale_param_row, :) <= 0)
            warning(['Non-positive scale parameter detected for %s. ' ...
                     'Using absolute values for plotting.'], dist_type{j});

            int_MW_par(scale_param_row, :) = ...
                abs(int_MW_par(scale_param_row, :)) + eps;
        end

        % Plot the two selected parameters
        for idx = 1:2

            i = param_idx(idx);
            nexttile(plotindex((j-1)*2 + idx));

            % Parameter time series
            plot(1:NN, int_MW_par(i, :), ...
                'Color', tsColors(j, :), 'LineWidth', 1.5);
            hold on;

            % Linear trend
            Coeff = polyfit(1:NN, int_MW_par(i, :), 1);
            Trend = polyval(Coeff, 1:NN);

            plot(1:NN, Trend, '-.', ...
                'Color', trendColor, 'LineWidth', 1.25);

            % Trend slope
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
            ymin = min(int_MW_par(i, :));
            ymax = max(int_MW_par(i, :));
            yrange = ymax - ymin;

            if yrange == 0
                yrange = max(abs(ymin), 1);
            end

            ylim([ymin - 0.05*yrange, ymax + 0.05*yrange]);
            xlim([1-0.5, NN+0.5]);

%              % X-axis ticks and year labels
%             nYears = min(NN, numel(years));
%             tick_idx = unique([1:3:nYears, nYears]);
%             
%             xticks(tick_idx);
%             xticklabels(years(tick_idx));
%             xtickangle(0);
%             xlim([1-0.5, NN+0.5]);

            xticks(1:3:NN);  
            xticklabels(years(1:3:end));  
            xtickangle(0)

            xlabel('Years', ...
                'FontName', 'Times New Roman', ...
                'FontSize', 10, 'FontWeight', 'bold');

            ylabel(y_label{idx}, ...
                'FontName', 'Times New Roman', ...
                'FontSize', 10, 'FontWeight', 'bold');

%             title(TITLE{(j-1)*2 + idx}, ...
%                 'FontName', 'Times New Roman', ...
%                 'FontSize', 12, 'FontWeight', 'bold');

            title(TITLE{(j-1)*2 + idx}, ...
                'Interpreter', 'tex', ...
                'FontName', 'Times New Roman', ...
                'FontSize', 12);

            set(gca, ...
                'FontName', 'Times New Roman', ...
                'FontSize', 10, ...
                'Box', 'on', ...
                'TickDir', 'out', ...
                'LineWidth', 1);

            hold off;
        end
    end
end

