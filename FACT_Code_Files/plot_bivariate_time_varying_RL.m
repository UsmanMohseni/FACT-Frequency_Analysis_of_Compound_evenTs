% function plot_bivariate_time_varying_RL(RP_OR, RP_AND, F1, F2, st_RP_OR, st_RP_AND, st_F1, st_F2, T, var1, var2,RGB,X,Y)
% 
%     nexttile;
%     
%     [C1, h1] = contour(F1, F2, RP_OR, T, 'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [1 0 0]); % Red
%     hold on;
%     [C2, h2] = contour(st_F1, st_F2, st_RP_OR, T, 'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [0 0 0]); % Black
%     hold on;
%     scatter(var1, var2,20, 'filled', 'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none', 'LineWidth', 1.5); % Yellow markers
%     
%     % Add labels to contours
%     clabel(C1, h1, 'FontSize', 10, 'Color', [1 0 0], 'FontName', 'Times New Roman');
%     clabel(C2, h2, 'FontSize', 10, 'Color', [0 0 0], 'FontName', 'Times New Roman');
%     xlabel(X)
%     ylabel(Y)
%     nexttile;
%     [C3, h3] = contour(F1, F2, RP_AND, T, 'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [1 0 0]); % Red
%     hold on;
%     [C4, h4] = contour(st_F1, st_F2, st_RP_AND, T, 'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [0 0 0]); % Black
%     hold on;
%     scatter(var1, var2, 20, 'filled', 'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none', 'LineWidth', 1.5); % Cyan markers
%     
%     % Add labels to contours
%     clabel(C3, h3, 'FontSize', 10, 'Color', [1 0 0], 'FontName', 'Times New Roman');
%     clabel(C4, h4, 'FontSize', 10, 'Color', [0 0 0], 'FontName', 'Times New Roman');
%     xlabel(X)
%     ylabel(Y)
% end



function plot_bivariate_time_varying_RL(RP_OR, RP_AND, F1, F2, ...
    st_RP_OR, st_RP_AND, st_F1, st_F2, T, var1, var2, RGB, X, Y)

    % OR condition
    nexttile;

    [C1, h1] = contour(F1, F2, RP_OR, T, ...
        'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [1 0 0]);
    hold on;

    [C2, h2] = contour(st_F1, st_F2, st_RP_OR, T, ...
        'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [0 0 0]);

    scatter(var1, var2, 20, 'filled', ...
        'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none');

    clabel(C1, h1, 'FontSize', 10, 'Color', [1 0 0], ...
        'FontName', 'Times New Roman');
    clabel(C2, h2, 'FontSize', 10, 'Color', [0 0 0], ...
        'FontName', 'Times New Roman');

    xlabel(X, 'Interpreter', 'tex', ...
        'FontName', 'Times New Roman', 'FontSize', 11);
    ylabel(Y, 'Interpreter', 'tex', ...
        'FontName', 'Times New Roman', 'FontSize', 11);

    set(gca, 'FontName', 'Times New Roman', 'FontSize', 10);
    box on;
    grid off;

    % AND condition
    nexttile;

    [C3, h3] = contour(F1, F2, RP_AND, T, ...
        'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [1 0 0]);
    hold on;

    [C4, h4] = contour(st_F1, st_F2, st_RP_AND, T, ...
        'LineStyle', '-.', 'LineWidth', 1.5, 'LineColor', [0 0 0]);

    scatter(var1, var2, 20, 'filled', ...
        'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none');

    clabel(C3, h3, 'FontSize', 10, 'Color', [1 0 0], ...
        'FontName', 'Times New Roman');
    clabel(C4, h4, 'FontSize', 10, 'Color', [0 0 0], ...
        'FontName', 'Times New Roman');

    xlabel(X, 'Interpreter', 'tex', ...
        'FontName', 'Times New Roman', 'FontSize', 11);
    ylabel(Y, 'Interpreter', 'tex', ...
        'FontName', 'Times New Roman', 'FontSize', 11);

    set(gca, 'FontName', 'Times New Roman', 'FontSize', 10);
    box on;
    grid off;

end
