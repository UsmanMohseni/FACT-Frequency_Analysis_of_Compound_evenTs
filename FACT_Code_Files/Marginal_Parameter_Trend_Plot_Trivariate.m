function Marginal_Parameter_Trend_Plot_Trivariate(int_MW_par1, dist_type, years, MW, No, AMS1)

    years = years(MW/2+1:end-MW/2);
    [~, NN] = size(int_MW_par1(:,:,1));

    % Create figure in centimeters
    figure(No);
    clf;
    set(gcf, 'Color', 'w', 'Units', 'centimeters', ...
        'Position', [13, 3.25, 19, 10.5]);

    % Plot order
    plotindex = [1, 4, 2, 5, 3, 6];
    ind = 1;

    % Colors for each variable
    tsColors = [
        0.3, 0.6, 0.1;  % Precipitation
        0.1, 0.4, 0.8;  % River Discharge
        0.9, 0.3, 0.3   % Sea Level
    ];

    trendColor = [0, 0, 0];

    % Titles from AMS1
    TITLE = {
        char(string(AMS1{1,2}));
        char(string(AMS1{1,2}));
        char(string(AMS1{1,3}));
        char(string(AMS1{1,3}));
        char(string(AMS1{1,4}));
        char(string(AMS1{1,4}))
    };

    % Format river discharge units
    for ii = 3:4
        TITLE{ii} = strrep(TITLE{ii}, 'm3/sec', 'm^3/s');
        TITLE{ii} = strrep(TITLE{ii}, 'm3/s', 'm^3/s');
    end

    % Create tiled layout
    tiledlayout(2, 3, ...
        'TileSpacing', 'loose', ...
        'Padding', 'compact');

    % Loop through the three variables
    for j = 1:3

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

        % Extract parameter data
        int_MW_par = int_MW_par1(:,:,j);

        % Correct non-positive scale parameters
        if any(int_MW_par(scale_param_row,:) <= 0)
            warning(['Non-positive scale parameter detected for ', ...
                '%s. Applying absolute-value correction.'], dist_type{j});

            int_MW_par(scale_param_row,:) = ...
                abs(int_MW_par(scale_param_row,:)) + eps;
        end

        % Plot the selected parameters
        for idx = 1:2

            i = param_idx(idx);
            ax = nexttile(plotindex(ind));

            % Parameter time series
            plot(ax, int_MW_par(i,:), ...
                'Color', tsColors(j,:), ...
                'LineWidth', 1.5);
            hold(ax, 'on');

            % Linear trend
            valid = isfinite(int_MW_par(i,:));
            if nnz(valid) >= 2
                Coeff = polyfit(find(valid), int_MW_par(i,valid), 1);
                Trend = polyval(Coeff, 1:NN);
                plot(ax, 1:NN, Trend, '-.', ...
                    'Color', trendColor, ...
                    'LineWidth', 1.25);

                S = Coeff(1);
                text(ax, 0.95, 0.95, sprintf('S = %.3f', S), ...
                    'Units', 'normalized', ...
                    'FontName', 'Times New Roman', ...
                    'FontSize', 9, ...
                    'FontWeight', 'bold', ...
                    'HorizontalAlignment', 'right', ...
                    'VerticalAlignment', 'top', ...
                    'Color', 'k');
            end

            % Axis limits
            vals = int_MW_par(i,isfinite(int_MW_par(i,:)));
            if ~isempty(vals)
                ymin = min(vals);
                ymax = max(vals);
                padding = 0.05 * (ymax - ymin);
                if padding == 0
                    padding = max(0.05 * abs(ymin), 0.01);
                end
                ylim(ax, [ymin-padding, ymax+padding]);
            end

           xlim([1-0.5, NN+0.5]);

            % Year ticks
            tickPositions = 1:5:NN;
            xticks(ax, tickPositions);
            xticklabels(ax, string(years(tickPositions)));
            xtickangle(ax, 0);

            % Labels
            if ismember(ind, [2, 4, 6])
                xlabel(ax, 'Year', ...
                    'FontName', 'Times New Roman', ...
                    'FontSize', 8, ...
                    'FontWeight', 'bold');
            end

            ylabel(ax, y_label{idx}, ...
                'Interpreter', 'tex', ...
                'FontName', 'Times New Roman', ...
                'FontSize', 8, ...
                'FontWeight', 'bold');

           % Titles only on the top row
            if ismember(ind, [1, 3, 5])
                title(ax, TITLE{ind}, ...
                    'Interpreter', 'tex', ...
                    'FontName', 'Times New Roman', ...
                    'FontSize', 12, ...
                    'FontWeight', 'bold');
            end
                        % Axis formatting
            set(ax, ...
                'FontName', 'Times New Roman', ...
                'FontSize', 10, ...
                'Box', 'on', ...
                'TickDir', 'out', ...
                'LineWidth', 1);

            hold(ax, 'off');
            ind = ind + 1;
        end
    end
end