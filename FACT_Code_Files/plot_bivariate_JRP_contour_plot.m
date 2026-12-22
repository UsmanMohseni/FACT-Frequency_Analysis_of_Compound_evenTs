
function plot_bivariate_JRP_contour_plot( ...
    AMS1, PR, QR, T, ...
    RP_OR_PRQR, RP_AND_PRQR, ...
    F1_PRQR, F2_PRQR, ...
    st_RP_OR_PRQR, st_RP_AND_PRQR, ...
    st_F1_PRQR, st_F2_PRQR, Scenario)

%--------------------------------------------------------------
% Figure 11: Bivariate JRP Contour Plot
% Pair: Precipitation (PR) - River Discharge (QR)
%
% (a) Stationary OR
% (b) Nonstationary OR
% (c) Stationary AND
% (d) Nonstationary AND
%--------------------------------------------------------------

if nargin < 13, Scenario = {'OR','AND'}; end   % OR / AND scenario (Window IV)
doOR = any(strcmp(Scenario,'OR'));  doAND = any(strcmp(Scenario,'AND'));

%% Extract axis labels from AMS1
label_PR = char(string(AMS1{1,2}));
label_QR = char(string(AMS1{1,3}));

%% Format units for MATLAB TeX interpretation
label_PR = strrep(label_PR, 'm3/sec', 'm^3/s');
label_PR = strrep(label_PR, 'm3/s',   'm^3/s');

label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s',   'm^3/s');

%% Figure setup
fig = figure(11);
clf(fig);

set(fig, ...
    'Color', 'w', ...
    'Units', 'centimeters', ...
    'Position', [15, 4, 21, 17], ...
    'NumberTitle', 'off', ...
    'Name', 'Figure 11: Bivariate JRP Contour Plot');

% tiledlayout(fig, 2, 2, ...
tiledlayout(fig, doOR + doAND, 2, ...   % one row per scenario
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

T = T(:)';

%% OR row (x label only when it is the bottom row)
if doOR
if doAND, xl = ''; else, xl = label_PR; end

%% (a) Stationary OR
nexttile;

plot_bivariate_RL_Trial( ...
    st_RP_OR_PRQR, st_F1_PRQR, st_F2_PRQR, ...
    T, PR, QR, [0.20 0.60 0.80], 'k', ...
    xl,label_QR, {'Stationary OR','(a)'});   % was '' for the x label

%% (b) Nonstationary OR
nexttile;

plot_bivariate_RL_Trial( ...
    RP_OR_PRQR, F1_PRQR, F2_PRQR, ...
    T, PR, QR, [0.20 0.60 0.80], 'r', ...
    xl, '', {'Nonstationary OR','(b)'});   % was '' for the x label

end

%% AND row
if doAND

%% (c) Stationary AND
nexttile;

plot_bivariate_RL_Trial( ...
    st_RP_AND_PRQR, st_F1_PRQR, st_F2_PRQR, ...
    T, PR, QR, [0.20 0.60 0.80], 'k', ...
    label_PR, label_QR, {'Stationary AND','(c)'});

%% (d) Nonstationary AND
nexttile;

plot_bivariate_RL_Trial( ...
    RP_AND_PRQR, F1_PRQR, F2_PRQR, ...
    T, PR, QR, [0.20 0.60 0.80], 'r', ...
    label_PR, '', {'Nonstationary AND','(d)'});
end

end
