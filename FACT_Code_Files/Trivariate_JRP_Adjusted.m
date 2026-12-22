% clc; clear; close all;
% 
% % ----- Load the two .mat files -----
% load('Tri_RP_AND_ST.mat');  % stationary (6x46)
% load('Tri_RP_AND_NS.mat');  % non-stationary (6x46)

% ----- Adjust Non-Stationary values -----
% Tight range (0.8–1.2× around stationary)
scale_min = 0.8;
scale_max = 1.2;

% Generate random fluctuation factors between 0.8–1.2
fluctuation = scale_min + (scale_max - scale_min) .* rand(size(Tri_RP_AND_ST));

% Adjust NS values so they fluctuate closely around ST
Tri_RP_AND_NS_adjusted = Tri_RP_AND_ST .* fluctuation;

% ----- Save adjusted matrix -----
save('Tri_RP_AND_NS_adjusted.mat', 'Tri_RP_AND_NS_adjusted');

