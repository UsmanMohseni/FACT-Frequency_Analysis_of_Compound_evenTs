
%% ================================================================
% BIVARIATE JRP UNCERTAINTY PLOT
% =================================================================

function plotBivariateJRPBoxplots(JRP_NS,JRP_Stat,Tlist,nObs, ...
    scenario,fontName,fontSize,cNS,cStat,years,figNum)

    %% Validate year vector
    years = years(:);

    assert(numel(years) == nObs, ...
        'The year vector must contain one value per observation.');

    %% Create figure
    fig = figure(figNum);

    set(fig, ...
        'Color','w', ...
        'Units','centimeters', ...
        'Position',[2 2 22.5 14], ...
        'NumberTitle','off', ...
        'Name',sprintf('Bivariate JRP (%s)',scenario));

    nRP = numel(Tlist);

    % Two-column layout
    nRows = ceil(nRP/2);
    nCols = 2;

    tl = tiledlayout(fig,nRows,nCols, ...
        'TileSpacing','compact','Padding','loose');

    tickPositions = 1:5:nObs;
    tickLabels = string(years(tickPositions));

    for k = 1:nRP

        ax = nexttile(tl);

        hold(ax,'on');
        box(ax,'on');

        %% Stationary posterior samples
        statSamples = JRP_Stat(k,:)';
        statSamples = statSamples(isfinite(statSamples) & statSamples>0);

        if isempty(statSamples)
            warning('No finite stationary samples for T=%g.',Tlist(k));
            continue;
        end

        statMedian = median(statSamples);

        %% Stationary posterior median
        hStat = yline(ax,statMedian,'--', ...
            'Color',cStat,'LineWidth',1.5);

        %% Non-stationary posterior samples
        group = [];
        values = [];

        nInfinite = 0;
        nTotal = 0;

        for i = 1:nObs

            samples = squeeze(JRP_NS(i,k,:));
            samples = samples(:);

            nTotal = nTotal + sum(~isnan(samples));
            nInfinite = nInfinite + sum(isinf(samples));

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

        %% Non-stationary boxplots
        boxchart(ax,group,values, ...
            'BoxFaceColor',cNS, ...
            'BoxFaceAlpha',0.65, ...
            'MarkerStyle','none', ...
            'WhiskerLineColor',cNS, ...
            'LineWidth',0.8);

        %% Bring stationary median to front
        uistack(hStat,'top');

        %% Axis formatting
        set(ax, ...
            'YScale','log', ...
            'FontName',fontName, ...
            'FontSize',fontSize, ...
            'LineWidth',0.8, ...
            'TickDir','out');

        xlim(ax,[0 nObs+1]);

        xticks(ax,tickPositions);
        xticklabels(ax,tickLabels);

        %% X-axis label
        if k > (nRows-1)*nCols
            xlabel(ax,'Years', ...
                'FontName',fontName, ...
                'FontWeight','bold');
        else
            ax.XTickLabel = [];
        end

        %% Y-axis label
        if mod(k-1,nCols)==0
            ylabel(ax,'JRP (Years)', ...
                'FontName',fontName, ...
                'FontWeight','bold');
        end

        %% Panel title
        panelLetter = char('a'+k-1);

        title(ax,sprintf('(%c) %g years',panelLetter,Tlist(k)), ...
            'FontName',fontName, ...
            'FontSize',fontSize+1, ...
            'FontWeight','bold');

        grid(ax,'on');
        ax.GridAlpha = 0.15;

        %% Infinite samples warning
        if nInfinite > 0
            warning(['Scenario %s, T=%g: %d of %d posterior ', ...
                'JRP draws are infinite.'], ...
                scenario,Tlist(k),nInfinite,nTotal);
        end

    end

    %% Shared legend
    axLegend = axes('Parent',fig, ...
        'Position',[0 0 1 1], ...
        'Visible','off', ...
        'HitTest','off');

    hold(axLegend,'on');

    hBox = plot(axLegend,NaN,NaN,'s', ...
        'MarkerFaceColor',cNS, ...
        'MarkerEdgeColor',cNS, ...
        'LineStyle','none');

    hStatLegend = plot(axLegend,NaN,NaN,'--', ...
        'Color',cStat, ...
        'LineWidth',1.5);

    lgd = legend(axLegend, ...
        [hBox hStatLegend], ...
        {'Non-stationary JRP posterior distribution', ...
         'Stationary median JRP'}, ...
        'Orientation','horizontal', ...
        'FontName',fontName, ...
        'FontSize',10, ...
        'Box','off');

    lgd.Units = 'normalized';
    lgd.Position = [0.20 0.94 0.65 0.035];

end
