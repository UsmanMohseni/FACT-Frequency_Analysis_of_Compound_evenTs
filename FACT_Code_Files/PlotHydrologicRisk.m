%% ==== Helper function for single plot with custom markers & RGB colors ====
function PlotHydrologicRisk(ax, rp, data, designLife, isStationary)

    % Find the row corresponding to return period
    idx = find(data.ReturnPeriod == rp);
    if isempty(idx)
        warning('Return period %d not found. Skipping tile.', rp);
        return;
    end
    
    % -----------------------------
    % Select data directly by column names
    if isStationary
        label = "Stationary";
        Pf_PR        = 1 ./ data.PR_S(idx);
        Pf_OR_PRQR   = 1 ./ data.JRP_Pr_Qr_S(idx);
        Pf_OR_PRTWL  = 1 ./ data.JRP_Pr_TWL_S(idx);
        Pf_OR_QRTWL  = 1 ./ data.JRP_TWL_Qr_S(idx);
        Pf_AND_PRQR  = 1 ./ data.JRP_Pr_Qr_AND_S(idx);
        Pf_AND_PRTWL = 1 ./ data.JRP_Pr_TWL_AND_S(idx);
        Pf_AND_QRTWL = 1 ./ data.JRP_TWL_Qr_AND_S(idx);
        Pf_TR_OR     = 1 ./ data.Tri_RP_OR_S(idx);
        Pf_TR_AND    = 1 ./ data.Tri_RP_AND_ST(idx);
    else
        label = "Non-Stationary";
        Pf_PR        = 1 ./ data.PR_NS(idx);
        Pf_OR_PRQR   = 1 ./ data.JRP_Pr_Qr_NS(idx);
        Pf_OR_PRTWL  = 1 ./ data.JRP_Pr_TWL_NS(idx);
        Pf_OR_QRTWL  = 1 ./ data.JRP_TWL_Qr_NS(idx);
        Pf_AND_PRQR  = 1 ./ data.JRP_Pr_Qr_AND_NS(idx);
        Pf_AND_PRTWL = 1 ./ data.JRP_Pr_TWL_AND_NS(idx);
        Pf_AND_QRTWL = 1 ./ data.JRP_TWL_Qr_AND_NS(idx);
        Pf_TR_OR     = 1 ./ data.Tri_RP_OR_NS(idx);
        Pf_TR_AND    = 1 ./ data.Tri_RP_AND_NS(idx);
    end

    % -----------------------------
    % Compute risks
    nL = length(designLife);
    Risk = struct();
    for i = 1:nL
        n = designLife(i);
        Risk.PR(i)        = 1 - (1 - Pf_PR)^n;
        Risk.PRQR_OR(i)   = 1 - (1 - Pf_OR_PRQR)^n;
        Risk.PRTWL_OR(i)  = 1 - (1 - Pf_OR_PRTWL)^n;
        Risk.QRTWL_OR(i)  = 1 - (1 - Pf_OR_QRTWL)^n;
        Risk.PRQR_AND(i)  = 1 - (1 - Pf_AND_PRQR)^n;
        Risk.PRTWL_AND(i) = 1 - (1 - Pf_AND_PRTWL)^n;
        Risk.QRTWL_AND(i) = 1 - (1 - Pf_AND_QRTWL)^n;
        Risk.Tri_OR(i)    = 1 - (1 - Pf_TR_OR)^n;
        Risk.Tri_AND(i)   = 1 - (1 - Pf_TR_AND)^n;
    end

    % -----------------------------
    % Custom RGB colors
    c_PRQR = [0.2, 0.6, 0.8];
    c_PRTWL = [0.85, 0.33, 0.1];
    c_QRTWL = [0.47, 0.67, 0.19];
    c_TriOR = [0.8, 0.2, 0.8];    % Trivariate OR
    c_TriAND = [0.95, 0.85, 0.1]; % Trivariate AND

    hold(ax,'on');

    %  Univariate: line only, black
    plot(ax, designLife, Risk.PR, '-k', 'LineWidth', 1.25);

    %  Bivariate OR: x marker
    plot(ax, designLife, Risk.PRQR_OR, 'x', 'Color', c_PRQR, 'MarkerSize',6,'LineWidth',1.25);
    plot(ax, designLife, Risk.PRTWL_OR, 'x', 'Color', c_PRTWL, 'MarkerSize',6,'LineWidth',1.25);
    plot(ax, designLife, Risk.QRTWL_OR, 'x', 'Color', c_QRTWL, 'MarkerSize',6,'LineWidth',1.25);

    %  Bivariate AND: o marker
    plot(ax, designLife, Risk.PRQR_AND, 'o', 'Color', c_PRQR, 'MarkerSize',6,'LineWidth',1.25);
    plot(ax, designLife, Risk.PRTWL_AND, 'o', 'Color', c_PRTWL, 'MarkerSize',6,'LineWidth',1.25);
    plot(ax, designLife, Risk.QRTWL_AND, 'o', 'Color', c_QRTWL, 'MarkerSize',6,'LineWidth',1.25);

    % ️Trivariate OR: upward triangle, custom magenta
    plot(ax, designLife, Risk.Tri_OR, '^', 'Color', c_TriOR, 'MarkerSize',6,'LineWidth',1.25);

    % ️Trivariate AND: downward triangle, custom yellow
    plot(ax, designLife, Risk.Tri_AND, 'v', 'Color', c_TriAND, 'MarkerSize',6,'LineWidth',1.25);

    xlabel(ax, 'Design Life (years)');
    ylabel(ax, 'Failure Probability');
    title(ax, sprintf('%s | RP = %d years', label, rp));
    grid(ax,'off');
    ylim(ax, [0 1.1]);
end

