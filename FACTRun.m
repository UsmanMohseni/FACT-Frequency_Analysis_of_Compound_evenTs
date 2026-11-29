clc
clear
close all

% Run this file from the v4 folder (one level above Codes_FACT).

w01_data_input();   % Window I: type of modelling, data file, covariate folder, number of simulations

cd(fullfile(fileparts(mfilename('fullpath')), 'Codes_FACT'));

if nVar == 3 && strcmp(TriModel, 'C-Vine')
    Trivariate_FACT_C_Vine
elseif nVar == 3
    Trivariate_FACT_FNAC_Generalized
else
    FACT_Bivariate
end
