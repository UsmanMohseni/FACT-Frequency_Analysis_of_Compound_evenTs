%% ================================================================
% 9. LOCAL FUNCTION
% =================================================================

function plotJRPBoxplots(JRP_NS,JRP_Stat,Tlist,nObs, ...
    scenario,fontName,fontSize,cNS,cStat,years,figNum)

    %% Validate year vector
    years = years(:);

    assert(numel(years) == nObs, ...
        'The year vector must contain one value per observation.');

%% Create the specified figure
fig = figure(figNum);

set(fig, ...
    'Color','w', ...
    'Units','centimeters', ...
    'Position',[2 2 22.5 21], ...
    'NumberTitle','off', ...
    'Name',sprintf('Figure %d: Trivariate JRP (%s)', ...
    figNum,scenario));

    tl = tiledlayout(fig,3,2, ...
        'TileSpacing','compact','Padding','loose');
     tickPositions = 1:5:nObs;
    tickLabels = string(years(tickPositions));

    for k = 1:numel(Tlist)

        ax = nexttile(tl);
        hold(ax,'on');
        box(ax,'on');

        % Extract stationary posterior samples
        statSamples = JRP_Stat(k,:)';
        statSamples = statSamples(isfinite(statSamples) & statSamples>0);

        if isempty(statSamples)
            warning('No finite stationary samples for T=%g.',Tlist(k));
            continue;
        end

        statMedian = median(statSamples);
        statCI = prctile(statSamples,[5 95]);

        % Stationary uncertainty band
        if statCI(1)>0 && statCI(2)>=statCI(1)
            patch(ax, ...
                [0.5 nObs+0.5 nObs+0.5 0.5], ...
                [statCI(1) statCI(1) statCI(2) statCI(2)], ...
                cStat,'FaceAlpha',0.12,'EdgeColor','none', ...
                'HandleVisibility','off');
        end

        % Stationary posterior median
        hStat = yline(ax,statMedian,'--', ...
            'Color',cStat,'LineWidth',1.4);

        % Create boxplots for all observations
        group = [];
        values = [];

        nInfinite = 0;
        nTotal = 0;

        for i = 1:nObs

            samples = squeeze(JRP_NS(i,k,:));
            samples = samples(:);

            nTotal = nTotal + sum(~isnan(samples));
            nInfinite = nInfinite + sum(isinf(samples));

            % Ordinary boxplots cannot represent Inf or nonpositive values
            samples = samples(isfinite(samples) & samples>0);

            if ~isempty(samples)
                group = [group; repmat(i,numel(samples),1)]; %#ok<AGROW>
                values = [values; samples]; %#ok<AGROW>
            end
        end

        if isempty(values)
            warning('No finite non-stationary samples for T=%g.',Tlist(k));
            continue;
        end

   

        % Non-stationary boxplots: box and whiskers only
        boxchart(ax,group,values, ...
            'BoxFaceColor',cNS, ...
            'BoxFaceAlpha',0.65, ...
            'MarkerStyle','none', ...
            'WhiskerLineColor',cNS, ...
            'LineWidth',0.8);

        % Replot stationary median above the boxes
        uistack(hStat,'top');

        set(ax,'YScale','log', ...
            'FontName',fontName,'FontSize',fontSize, ...
            'LineWidth',0.8,'TickDir','out');

        xlim(ax,[0 nObs+1]);
        xticks(ax,1:5:nObs);
        xticks(ax,tickPositions);

        xticklabels(ax,tickLabels);

        %% X-axis label only on bottom row
        if ismember(k,[5 6])
            xlabel(ax,'Years','FontName',fontName,'Fontweight','bold');
        else
            xlabel(ax,'');
            ax.XTickLabel = [];
        end

        %% Y-axis label only on left column
        if ismember(k,[1 2 3 4 5 6])
            ylabel(ax,'JRP (Years)','FontName',fontName,'Fontweight','bold');
        else
            ylabel(ax,'');
            ax.YTickLabel = [];
        end



%         title(ax,sprintf('(a): %g years',Tlist(k)), ...
%             'FontName',fontName,'FontSize',fontSize+1, ...
%             'FontWeight','bold');

        panelLetter = char('a' + k - 1);
        
        title(ax, sprintf('(%c) %g years', panelLetter, Tlist(k)), ...
            'FontName', fontName, ...
            'FontSize', fontSize + 1, ...
            'FontWeight', 'bold');

        grid(ax,'on');
        ax.GridAlpha = 0.15;

%         if k == 1
%             hBox = plot(ax,NaN,NaN,'s', ...
%                 'MarkerFaceColor',cNS,'MarkerEdgeColor',cNS);
%             hBand = patch(ax,NaN,NaN,cStat, ...
%                 'FaceAlpha',0.12,'EdgeColor','none');
% 
%             legend(ax,[hBox hStat hBand], ...
%                 {'Non-stationary posterior distribution', ...
%                  'Stationary posterior median', ...
%                  'Stationary 95% CrI'}, ...
%                 'Location','best','FontSize',7);
%         end

        if nInfinite > 0
            warning(['Scenario %s, T=%g: %d of %d posterior ', ...
                'JRP draws are infinite. Inspect their probabilities.'], ...
                scenario,Tlist(k),nInfinite,nTotal);
        end
    end

%% Shared legend outside all tiles

% Create invisible axes for dummy legend handles
axLegend = axes('Parent', fig, ...
    'Position', [0 0 1 1], ...
    'Visible', 'off', ...
    'HitTest', 'off');

hold(axLegend, 'on');

% Dummy handle: non-stationary posterior distribution
hBox = plot(axLegend, NaN, NaN, 's', ...
    'MarkerFaceColor', cNS, ...
    'MarkerEdgeColor', cNS, ...
    'LineStyle', 'none');

% Dummy handle: stationary posterior median
hStatLegend = plot(axLegend, NaN, NaN, '--', ...
    'Color', cStat, ...
    'LineWidth', 1.4);

% Dummy handle: stationary 90% credible interval
hBand = patch(axLegend, ...
    'XData', NaN, ...
    'YData', NaN, ...
    'FaceColor', cStat, ...
    'FaceAlpha', 0.12, ...
    'EdgeColor', 'none');

% Create legend using the axes, not the tiled layout
lgd = legend(axLegend, ...
    [hBox, hStatLegend], ...
    {'Non-stationary JRP with CI', ...
     'Stationary median JRP', ...
     ''}, ...
    'Orientation', 'horizontal', ...
    'FontName', fontName, ...
    'FontSize', 11, ...
    'Box', 'off');

% Position legend below the six panels
lgd.Units = 'normalized';
lgd.Position = [0.186 0.96 0.70 0.035];

% Export after the legend has been created

end




% %% ================================================================
% % 9. LOCAL FUNCTION
% % =================================================================
% 
% function plotJRPBoxplots(JRP_NS,JRP_Stat,Tlist,nObs, ...
%     scenario,fontName,fontSize,cNS,cStat,years,figNum)
% 
%     %% Validate year vector
%     years = years(:);
% 
%     assert(numel(years) == nObs, ...
%         'The year vector must contain one value per observation.');
% 
%     %% Create the specified figure
%     fig = figure(figNum);
% 
%     set(fig, ...
%         'Color','w', ...
%         'Units','centimeters', ...
%         'Position',[2 2 22.5 21], ...
%         'NumberTitle','off', ...
%         'Name',sprintf('Figure %d: Trivariate JRP (%s)', ...
%         figNum,scenario));
% 
%     tl = tiledlayout(fig,3,2, ...
%         'TileSpacing','compact','Padding','loose');
% 
%     tickPositions = 1:5:nObs;
%     tickLabels = string(years(tickPositions));
% 
%     %% Loop through return periods
%     for k = 1:numel(Tlist)
% 
%         ax = nexttile(tl);
%         hold(ax,'on');
%         box(ax,'on');
% 
%         %% Extract stationary posterior samples
%         statSamples = JRP_Stat(k,:)';
% 
%         statSamples = statSamples( ...
%             isfinite(statSamples) & statSamples > 0);
% 
%         if isempty(statSamples)
%             warning('No finite stationary samples for T=%g.',Tlist(k));
%             continue;
%         end
% 
%         statMedian = median(statSamples);
%         statCI = prctile(statSamples,[5 95]);
% 
%         %% Stationary uncertainty band
%         if statCI(1)>0 && statCI(2)>=statCI(1)
% 
%             patch(ax, ...
%                 [0.5 nObs+0.5 nObs+0.5 0.5], ...
%                 [statCI(1) statCI(1) statCI(2) statCI(2)], ...
%                 cStat, ...
%                 'FaceAlpha',0.12, ...
%                 'EdgeColor','none', ...
%                 'HandleVisibility','off');
% 
%         end
% 
%         %% Stationary posterior median
%         hStat = yline(ax,statMedian,'--', ...
%             'Color',cStat, ...
%             'LineWidth',1.4);
% 
%         %% Initialize non-stationary posterior statistics
%         medianJRP = nan(nObs,1);
%         lowerCI   = nan(nObs,1);
%         upperCI   = nan(nObs,1);
% 
%         nInfinite = 0;
%         nTotal = 0;
% 
%         %% Calculate posterior median and credible interval
%         for i = 1:nObs
% 
%             samples = squeeze(JRP_NS(i,k,:));
%             samples = samples(:);
% 
%             nTotal = nTotal + sum(~isnan(samples));
%             nInfinite = nInfinite + sum(isinf(samples));
% 
%             % Keep finite, positive JRP samples
%             samples = samples(isfinite(samples) & samples>0);
% 
%             if ~isempty(samples)
% 
%                 % Posterior median
%                 medianJRP(i) = median(samples);
% 
%                 % 90% credible interval
%                 CI = prctile(samples,[5 95]);
% 
%                 lowerCI(i) = CI(1);
%                 upperCI(i) = CI(2);
% 
%             end
% 
%         end
% 
%         %% Non-stationary posterior median with 90% CrI
%         valid = isfinite(medianJRP) & ...
%                 isfinite(lowerCI) & ...
%                 isfinite(upperCI);
% 
%         hError = errorbar(ax, ...
%             find(valid), ...
%             medianJRP(valid), ...
%             medianJRP(valid)-lowerCI(valid), ...
%             upperCI(valid)-medianJRP(valid), ...
%             'o', ...
%             'Color',cNS, ...
%             'MarkerFaceColor',cNS, ...
%             'MarkerEdgeColor',cNS, ...
%             'MarkerSize',4, ...
%             'LineWidth',1.1, ...
%             'CapSize',4, ...
%             'LineStyle','none');
% 
%         %% Replot stationary median above error bars
%         uistack(hStat,'top');
% 
%         %% Axes formatting
%         set(ax,'YScale','log', ...
%             'FontName',fontName, ...
%             'FontSize',fontSize, ...
%             'LineWidth',0.8, ...
%             'TickDir','out');
% 
%         xlim(ax,[0 nObs+1]);
% 
%         xticks(ax,tickPositions);
%         xticklabels(ax,tickLabels);
% 
%         %% X-axis label only on bottom row
%         if ismember(k,[5 6])
% 
%             xlabel(ax,'Years', ...
%                 'FontName',fontName, ...
%                 'FontWeight','bold');
% 
%         else
% 
%             xlabel(ax,'');
%             ax.XTickLabel = [];
% 
%         end
% 
%         %% Y-axis label
%         ylabel(ax,'JRP (Years)', ...
%             'FontName',fontName, ...
%             'FontWeight','bold');
% 
%         %% Panel title
%         panelLetter = char('a' + k - 1);
% 
%         title(ax,sprintf('(%c) %g years', ...
%             panelLetter,Tlist(k)), ...
%             'FontName',fontName, ...
%             'FontSize',fontSize+1, ...
%             'FontWeight','bold');
% 
%         %% Grid
%         grid(ax,'on');
%         ax.GridAlpha = 0.15;
% 
%         %% Warning for infinite posterior samples
%         if nInfinite > 0
% 
%             warning(['Scenario %s, T=%g: %d of %d posterior ', ...
%                 'JRP draws are infinite. Inspect their probabilities.'], ...
%                 scenario,Tlist(k),nInfinite,nTotal);
% 
%         end
% 
%     end
% 
%     %% ============================================================
%     % Shared legend outside all tiles
%     % =============================================================
% 
%     % Create invisible axes for dummy legend handles
%     axLegend = axes('Parent',fig, ...
%         'Position',[0 0 1 1], ...
%         'Visible','off', ...
%         'HitTest','off');
% 
%     hold(axLegend,'on');
% 
%     %% Non-stationary median with credible interval
%     hBox = errorbar(axLegend,NaN,NaN,NaN,NaN, ...
%         'o', ...
%         'Color',cNS, ...
%         'MarkerFaceColor',cNS, ...
%         'MarkerEdgeColor',cNS, ...
%         'MarkerSize',4, ...
%         'LineWidth',1.1, ...
%         'CapSize',4, ...
%         'LineStyle','none');
% 
%     %% Stationary posterior median
%     hStatLegend = plot(axLegend,NaN,NaN,'--', ...
%         'Color',cStat, ...
%         'LineWidth',1.4);
% 
%     %% Stationary 90% credible interval
%     hBand = patch(axLegend, ...
%         'XData',NaN, ...
%         'YData',NaN, ...
%         'FaceColor',cStat, ...
%         'FaceAlpha',0.12, ...
%         'EdgeColor','none');
% 
%     %% Create legend
%     lgd = legend(axLegend, ...
%         [hBox,hStatLegend,hBand], ...
%         {'Non-stationary median with 90% CrI', ...
%          'Stationary median JRP', ...
%          'Stationary 90% CrI'}, ...
%         'Orientation','horizontal', ...
%         'FontName',fontName, ...
%         'FontSize',11, ...
%         'Box','off');
% 
%     %% Position legend
%     lgd.Units = 'normalized';
%     lgd.Position = [0.12 0.96 0.78 0.035];
% 
%     %% Export after legend creation
% 
% end
% 
