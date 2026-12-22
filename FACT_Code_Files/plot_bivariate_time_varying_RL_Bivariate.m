
function plot_bivariate_time_varying_RL_Bivariate(RP_OR, RP_AND, F1, F2, ...
    st_RP_OR, st_RP_AND, st_F1, st_F2, T, var1, var2, RGB, X, Y)

%--------------------------------------------------------------
% 2 x 2 Bivariate Joint Return Period Contour Plots
%--------------------------------------------------------------

% Consistent contour styling
contour_width = 1.25;
font_name = 'Times New Roman';

%% (a) OR condition: Non-stationary
nexttile(1);

[C1, h1] = contour(F1, F2, RP_OR, T, ...
    'LineWidth', contour_width, ...
    'LineColor', [1 0 0], ...
    'LineStyle', '-.');
hold on;

scatter(var1, var2, 25, 'filled', ...
    'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none');

clabel(C1, h1, T, ...
    'FontSize', 12, 'FontWeight', 'bold', ...
    'FontName', font_name, 'Color', [1 0 0], ...
    'LabelSpacing', 250);

% xlabel(X, 'Interpreter', 'tex', 'FontName', font_name);
ylabel(Y, 'Interpreter', 'tex', 'FontName', font_name, 'FontWeight', 'bold');
title('(a) OR Condition (Non-stationary)', ...
    'FontWeight', 'bold', 'FontName', font_name, 'FontSize', 12);

format_axes(font_name);


%% (b) OR condition: Stationary
nexttile(2);

[C2, h2] = contour(st_F1, st_F2, st_RP_OR, T, ...
    'LineWidth', contour_width, ...
    'LineColor', [0 0 0], ...
    'LineStyle', '-.');
hold on;

scatter(var1, var2, 25, 'filled', ...
    'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none');

clabel(C2, h2, T, ...
    'FontSize', 12, 'FontWeight', 'bold', ...
    'FontName', font_name, 'Color', [0 0 0], ...
    'LabelSpacing', 250);

% xlabel(X, 'Interpreter', 'tex', 'FontName', font_name);
% ylabel(Y, 'Interpreter', 'tex', 'FontName', font_name);
title('(b) OR Condition (Stationary)', ...
    'FontWeight', 'bold', 'FontName', font_name, 'FontSize', 12);

format_axes(font_name);


%% (c) AND condition: Non-stationary
nexttile(3);

[C3, h3] = contour(F1, F2, RP_AND, T, ...
    'LineWidth', contour_width, ...
    'LineColor', [1 0 0], ...
    'LineStyle', '-.');
hold on;

scatter(var1, var2, 25, 'filled', ...
    'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none');

clabel(C3, h3, T, ...
    'FontSize', 12, 'FontWeight', 'bold', ...
    'FontName', font_name, 'Color', [1 0 0], ...
    'LabelSpacing', 250);

xlabel(X, 'Interpreter', 'tex', 'FontName', font_name, 'FontWeight', 'bold');
ylabel(Y, 'Interpreter', 'tex', 'FontName', font_name, 'FontWeight', 'bold');
title('(c) AND Condition (Non-stationary)', ...
    'FontWeight', 'bold', 'FontName', font_name, 'FontSize', 12);

format_axes(font_name);


%% (d) AND condition: Stationary
nexttile(4);

[C4, h4] = contour(st_F1, st_F2, st_RP_AND, T, ...
    'LineWidth', contour_width, ...
    'LineColor', [0 0 0], ...
    'LineStyle', '-.');
hold on;

scatter(var1, var2, 25, 'filled', ...
    'MarkerFaceColor', RGB, 'MarkerEdgeColor', 'none');

clabel(C4, h4, T, ...
    'FontSize', 12, 'FontWeight', 'bold', ...
    'FontName', font_name, 'Color', [0 0 0], ...
    'LabelSpacing', 250);

xlabel(X, 'Interpreter', 'tex', 'FontName', font_name, 'FontWeight', 'bold');
% ylabel(Y, 'Interpreter', 'tex', 'FontName', font_name);
title('(d) AND Condition (Stationary)', ...
    'FontWeight', 'bold', 'FontName', font_name, 'FontSize', 12);

format_axes(font_name);

end


function format_axes(font_name)

set(gca, ...
    'FontName', font_name, ...
    'FontSize', 11, ...
    'LineWidth', 1, ...
    'Box', 'on');

grid off;

end





