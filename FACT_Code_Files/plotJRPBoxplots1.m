
function plotJRPBoxplots1(JRP_NS,JRP_Stat,Tlist,nObs, ...
    scenario,fontName,fontSize,cNS,cStat,years,figNum)

%% Validate inputs
years = years(:);

assert(numel(years) == nObs, ...
    'The year vector must contain one value per observation.');

assert(size(JRP_NS,1) == nObs, ...
    'JRP_NS must have nObs observations.');

assert(size(JRP_NS,2) == numel(Tlist), ...
    'The number of JRP_NS return periods must match Tlist.');

%% First and last year indices
idxFirst = 1;
idxLast  = nObs;

yearFirst = years(idxFirst);
yearLast  = years(idxLast);

%% Figure
fig = figure(figNum);

set(fig, ...
    'Color','w', ...
    'Units','centimeters', ...
    'Position',[2 2 22.5 17], ...
    'NumberTitle','off', ...
    'Name',sprintf('Trivariate JRP (%s)',scenario));

tl = tiledlayout(fig,3,2, ...
    'TileSpacing','compact', ...
    'Padding','compact');

%% Colors
% First year: lighter shade
% Last year: original color

cFirst = 0.45*cNS + 0.55*[1 1 1];
cLast  = cNS;

%% X positions
xFirst = 1;
xLast  = 2;

xPositions = [xFirst xLast];

%% Store legend handles
hFirst = [];
hLast  = [];
hStat  = [];

%% Loop over return periods
for k = 1:numel(Tlist)

    ax = nexttile(tl);
    hold(ax,'on');
    box(ax,'on');

    %% ------------------------------------------------------------
    % 1. Stationary posterior samples
    %% ------------------------------------------------------------

    statSamples = JRP_Stat(k,:)';
    
    statSamples = statSamples( ...
        isfinite(statSamples) & statSamples > 0);

    if isempty(statSamples)
        warning('No finite stationary samples for T=%g.',Tlist(k));
        continue;
    end

    statMedian = median(statSamples);

    %% ------------------------------------------------------------
    % 2. First-year non-stationary posterior samples
    %% ------------------------------------------------------------

    samplesFirst = squeeze(JRP_NS(idxFirst,k,:));
    samplesFirst = samplesFirst(:);

    samplesFirst = samplesFirst( ...
        isfinite(samplesFirst) & samplesFirst > 0);

    if isempty(samplesFirst)
        warning('No finite first-year samples for T=%g.',Tlist(k));
        continue;
    end

    medFirst = median(samplesFirst);
    ciFirst = prctile(samplesFirst,[5 95]);

    %% ------------------------------------------------------------
    % 3. Last-year non-stationary posterior samples
    %% ------------------------------------------------------------

    samplesLast = squeeze(JRP_NS(idxLast,k,:));
    samplesLast = samplesLast(:);

    samplesLast = samplesLast( ...
        isfinite(samplesLast) & samplesLast > 0);

    if isempty(samplesLast)
        warning('No finite last-year samples for T=%g.',Tlist(k));
        continue;
    end

    medLast = median(samplesLast);
    ciLast = prctile(samplesLast,[5 95]);

    %% ------------------------------------------------------------
    % 4. Plot first-year and last-year bars
    %% ------------------------------------------------------------

    b1 = bar(ax,xFirst,medFirst,0.55, ...
        'FaceColor',cFirst, ...
        'EdgeColor',cFirst, ...
        'FaceAlpha',0.90, ...
        'LineWidth',0.8);

    b2 = bar(ax,xLast,medLast,0.55, ...
        'FaceColor',cLast, ...
        'EdgeColor',cLast, ...
        'FaceAlpha',0.90, ...
        'LineWidth',0.8);

    %% ------------------------------------------------------------
    % 5. 90% credible intervals
    %% ------------------------------------------------------------

    e1 = errorbar(ax,xFirst,medFirst, ...
        medFirst-ciFirst(1), ...
        ciFirst(2)-medFirst, ...
        'k','LineStyle','none', ...
        'LineWidth',1.0, ...
        'CapSize',6);

    e2 = errorbar(ax,xLast,medLast, ...
        medLast-ciLast(1), ...
        ciLast(2)-medLast, ...
        'k','LineStyle','none', ...
        'LineWidth',1.0, ...
        'CapSize',6);

    %% ------------------------------------------------------------
    % 6. Stationary median reference line
    %% ------------------------------------------------------------

    hS = yline(ax,statMedian,'--', ...
        'Color',cStat, ...
        'LineWidth',1.5);

    %% Save handles for shared legend
    if k == 1
        hFirst = b1;
        hLast  = b2;
        hStat  = hS;
    end

    %% ------------------------------------------------------------
    % 7. Axes formatting
    %% ------------------------------------------------------------

    set(ax, ...
        'YScale','linear', ...
        'FontName',fontName, ...
        'FontSize',fontSize, ...
        'LineWidth',0.8, ...
        'TickDir','out', ...
        'XTick',xPositions, ...
        'XTickLabel',{num2str(yearFirst), ...
                      num2str(yearLast)});
    ylim(ax,[0 inf]);

    xlim(ax,[0.4 2.6]);

    ylabel(ax,'JRP (Years)', ...
        'FontName',fontName, ...
        'FontWeight','bold');

    %% X-axis label only on bottom row
    if k == 5 || k == 6
        xlabel(ax,'Year', ...
            'FontName',fontName, ...
            'FontWeight','bold');
    else
        ax.XTickLabel = [];
    end

    %% Panel title
    panelLetter = char('a' + k - 1);

    title(ax,sprintf('(%c) %g years', ...
        panelLetter,Tlist(k)), ...
        'FontName',fontName, ...
        'FontSize',fontSize+1, ...
        'FontWeight','bold');

    %% Grid
    grid(ax,'on');
    ax.GridAlpha = 0.15;
    ax.Layer = 'top';

end

%% ------------------------------------------------------------
% 8. Shared legend
%% ------------------------------------------------------------

% lgd = legend(tl, ...
%     [hFirst hLast hStat], ...
%     {sprintf('Non-stationary %d',yearFirst), ...
%      sprintf('Non-stationary %d',yearLast), ...
%      'Stationary median'}, ...
%     'Orientation','horizontal', ...
%     'FontName',fontName, ...
%     'FontSize',fontSize, ...
%     'Box','off');
% 
% lgd.Layout.Tile = 'north';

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

%% Export can be added here if required

end
