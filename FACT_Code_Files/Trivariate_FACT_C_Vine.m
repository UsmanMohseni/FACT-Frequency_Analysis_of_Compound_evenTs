

% clc
% clear
close all



tic
% File_Path_AMS= "E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Data\Visakhapatnam\Chennai_P_Q_SL.xlsx";
% File_path_Covariates="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Data\Covariates";% folder path containing all covariate files
% fileLocation="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai_Vine"; % location of Folder to store the figures 
% finalsave="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai_Vine\EEMD_FACT_CFPF_Chennai.mat"; % Location of folder to store the workspace
% folderPath = 'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai_Vine';

% Total_simulations= 20; % Total number of times DIC should be calculated for each model
% clc / clear and the data inputs above now come from FACTRun.m and Window I (w01_data_input)
% fileLocation, finalsave, folderPath and foldername now come from Window XI



%% Loading all the data and constructing a master matrix

list_Covariates=dir(fullfile(File_path_Covariates,'*.xlsx'));
[~, ~, AMS1] = xlsread(File_Path_AMS);
AMS=cell2mat(AMS1(2:end,[1,2]));
PR=cell2mat(AMS1(2:end,[1,2]));
QR=cell2mat(AMS1(2:end,[1,3]));
TWL=cell2mat(AMS1(2:end,[1,4]));
% Initialize a structure to store the data
dataStruct = struct();

% Loop through each XLSX file, load it, and store it with the file name (without extension) as the field name
for i = 1:numel(list_Covariates)
    fileName = list_Covariates(i).name;
    [~, name, ~] = fileparts(fileName);  % Remove the .xlsx extension
    filePath = fullfile(File_path_Covariates, fileName);
    dataStruct.(name) = xlsread(filePath); % Load XLSX data and store it with the modified file name as the field name
end

% Load Covariate data into separate matrices with corresponding variable names
for i = 1:numel(list_Covariates)
    fileName = list_Covariates(i).name;
    [~, name, ~] = fileparts(fileName);  % Remove the .xlsx extension
    eval([name ' = dataStruct.' name ';']);
end

% Combining all data into a master matrix
% First Column : Years
% Second Column: AMS
% rest columns : Covariates
common_years = unique(AMS(:, 1)); % Initialize with AMS years

% Initialize a cell array to store data with common years from all matrices
common_data = cell(1, numel(list_Covariates) + 1);

% Iterate through each matrix in dataStruct
for i = 1:numel(list_Covariates)
    fileName = list_Covariates(i).name;
    [~, name, ~] = fileparts(fileName);  % Remove the .xlsx extension
    current_matrix = dataStruct.(name);
    
    % Find common years with the current matrix
    common_years = intersect(common_years, current_matrix(:, 1));
end

% Extract and store data for the common years
common_data{1} = AMS(ismember(AMS(:, 1), common_years), 2); % Store AMS data
common_data{2} = QR(ismember(QR(:, 1), common_years), 2); % Store AMS data
common_data{3} = TWL(ismember(TWL(:, 1), common_years), 2); % Store AMS data
% Iterate through each matrix in dataStruct again
for i = 1:numel(list_Covariates)
    fileName = list_Covariates(i).name;
    [~, name, ~] = fileparts(fileName);  % Remove the .xlsx extension
    current_matrix = dataStruct.(name);
    
    % Extract data for the common years
    common_data{i + 3} = current_matrix(ismember(current_matrix(:, 1), common_years), 2);
end

common_data=cell2mat(common_data);
[m,n]=size(common_data);
Time=(1:size(common_years,1))';
DATA=nan(m,n+2);
DATA(:,1)=common_years;
DATA(:,2:end-1)=common_data;
DATA(:,end)=Time;

%% Window II: best distribution, trend test and best covariates for the three variables
w02_marginal_analysis_tri();

% %% Seperating all data
% Years=DATA(:,1);
% AMS=DATA(:,2);
% PR=DATA(:,2);
% QR=DATA(:,3);
% TWL=DATA(:,4);
% Covariate = zscore(DATA(:,5:end-1)); % Standardizing the covariates
% Covariate1=(Covariate);

%% Initializing variables to store data of all the possible models
% This section calculates the total possible models

% Get the number of variables
% numVariables = size(Covariate, 2);

% Initialize a cell array to store combinations
% allCombinations = cell(1, numVariables);

% Loop through each variable
% com=1;
% for variableIndex = 1:numVariables
    % Generate all combinations for the current variable
    % combinations = nchoosek(1:numVariables, variableIndex);
    
    % Store the combinations in the cell array
    % allCombinations{variableIndex} = combinations;
% end




% PARA_FINAL_PR1(1:25005,1:15,1:63) = 0;


% PARA_FINAL_QR1(1:25005,1:15,1:63) = 0;


% PARA_FINAL_TWL1(1:25005,1:15,1:63)= 0;


%% Finding Best Distribution fit

% fit_PR=fitmethis2_Updated(PR);
% best_fit_PR=fit_PR(1).name;
% fit_QR=fitmethis2_Updated(QR);
% best_fit_QR=fit_QR(1).name;
% fit_TWL=fitmethis2_Updated(TWL);
% best_fit_TWL=fit_TWL(1).name;

% PR
% fit_PR = fitmethis2_Updated_2_New(PR);
% fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gamma')); % Exclude 
% fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gp'));% Exclude
% fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'lognormal'));% Exclude
%  fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'weibull'));% Exclude
 %fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gev'));% Exclude
% [~, idx_PR] = min([fit_PR.aic]);  
% best_fit_PR = fit_PR(idx_PR).name;

% QR
% fit_QR = fitmethis2_Updated_2_New(QR);
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gamma')); % Exclude
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gp'));% Exclude
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'lognormal'));% Exclude
 % fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'weibull'));% Exclude
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gev'));% Exclude
% [~, idx_QR] = min([fit_QR.aic]);
% best_fit_QR = fit_QR(idx_QR).name;

% TWL
% fit_TWL = fitmethis2_Updated_2_New(TWL);
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'gamma')); % Exclude
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'gp'));% Exclude 
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'gev'));% Exclude
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'weibull'));% Exclude
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'logistic'));% Exclude
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'lognormal'));% Exclude
 % fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'ev'));% Exclude% 
% [~, idx_TWL] = min([fit_TWL.aic]);
% best_fit_TWL = fit_TWL(idx_TWL).name;



%% Simulations for DIC evaluation
% c = parcluster('local');
% parpool(c, c.NumWorkers);% For parallel computing. 
% disp('Simulations are running....')

% parfor simulation=1:Total_simulations

        % [DIC_PR1(:,simulation),~,PARA_FINAL_PR]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,PR,best_fit_PR);
        % PARA_FINAL_PR1=PARA_FINAL_PR1+PARA_FINAL_PR;
       
        
        % [DIC_QR1(:,simulation),~,PARA_FINAL_QR]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,QR,best_fit_QR);
        % PARA_FINAL_QR1=PARA_FINAL_QR1+PARA_FINAL_QR;
       
        
        % [DIC_TWL1(:,simulation),~,PARA_FINAL_TWL]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,TWL,best_fit_TWL);
        % PARA_FINAL_TWL1=PARA_FINAL_TWL1+PARA_FINAL_TWL;

        % Display=sprintf('Simulation %d done',simulation);
        % disp(Display)
        % disp('Simulations are running....')

% end



% [~,DIC_PR2,~]= model_evaluator2(numVariables,allCombinations,Covariate1,AMS,best_fit_PR);


% PARA_FINAL_PR1=PARA_FINAL_PR1./Total_simulations;
% PARA_FINAL_QR1=PARA_FINAL_QR1./Total_simulations;
% PARA_FINAL_TWL1=PARA_FINAL_TWL1./Total_simulations;


% disp('Task Completed')

% DIC_PR1_average=mean(DIC_PR1,2);
% DIC_TWL1_average=mean(DIC_TWL1,2);
% DIC_QR1_average=mean(DIC_QR1,2);
% Ending parallel Pool
% delete(gcp('nocreate'));  % Shut down the parallel pool


%%

% n = size(Covariate1,2)

% combinations = {};  % Initialize empty cell array
% index = 1;

% for k = 1:n
    % combs = nchoosek(1:n, k); % Get all combinations of k elements
    % for i = 1:size(combs, 1)
        % combinations{index} = combs(i, :); % Store each combination in a cell
        % index = index + 1;
    % end
% end




%% Best Covariates 

% [BM_PR_DIC, BM_PR_index]=(min(DIC_PR1_average));
% 
% 
% [BM_QR_DIC, BM_QR_index]=(min(DIC_QR1_average));
% 
% [BM_TWL_DIC, BM_TWL_index]=(min(DIC_TWL1_average));
% 
% 
% Best_Covariate_PR=cell2mat(combinations(BM_PR_index));
% Best_Model_PR=BM_PR_index;
% 
% Best_Covariate_QR=cell2mat(combinations(BM_QR_index));
% Best_Model_QR = BM_QR_index;
% 
% Best_Covariate_TWL = cell2mat(combinations(BM_TWL_index));
% Best_Model_TWL=BM_TWL_index;

% Best Model for Precipitation 

% DIC_PR = DIC_PR1_average(:);
% n = numel(DIC_PR);
% Model = (1:n)';

% Automatically compute number of covariates
% NumCov = cellfun(@length, combinations(:));

% T_PR = table(Model, DIC_PR, NumCov, ...
    % 'VariableNames', {'Model', 'DIC_PR','NumCov'});

% if n == 1
    % T_PR.Diff = 0;
% else
    % Compute ΔDIC
    % minDIC = min(T_PR.DIC_PR);
    % T_PR.Diff = T_PR.DIC_PR - minDIC;

    % Acceptable models
    % T_PR = T_PR(T_PR.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: minimum number of covariates
    % min_cov = min(T_PR.NumCov);

    % Step 2: simplest models
    % simple_models = T_PR(T_PR.NumCov == min_cov, :);

    % Step 3: minimum DIC among simplest
    % [~, idx] = min(simple_models.DIC_PR);
    % Best_Model_PR = simple_models.Model(idx);

    % Optional sorting
    % T_PR = sortrows(T_PR, {'NumCov','Diff'});
% end

% fprintf('Best parsimonious model (PR) = %d\n', Best_Model_PR);

% writetable(T_PR, 'Chennai_Best_model.xlsx', 'Sheet', 'PR');

% Best_Covariate_PR = combinations{Best_Model_PR};


% Best Model for River Discharge

% DIC_Q = DIC_QR1_average(:);

% n = numel(DIC_Q);
% Model = (1:n)';

% Automatically compute number of covariates
% NumCov = cellfun(@length, combinations(:));

% T_Q = table(Model, DIC_Q, NumCov, ...
    % 'VariableNames', {'Model', 'DIC_Q','NumCov'});

% if n == 1
    % T_Q.Diff = 0;

% else
    % Compute ΔDIC
    % minDIC = min(T_Q.DIC_Q);
    % T_Q.Diff = T_Q.DIC_Q - minDIC;

    % Acceptable models
    % T_Q = T_Q(T_Q.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: find minimum number of covariates among acceptable models
    % min_cov = min(T_Q.NumCov);

    % Step 2: select only those simplest models
    % simple_models = T_Q(T_Q.NumCov == min_cov, :);

    % Step 3: among them → choose minimum DIC
    % [~, idx] = min(simple_models.DIC_Q);
    % Best_Model_QR = simple_models.Model(idx);

    % Optional sorting for display
    % T_Q = sortrows(T_Q, {'NumCov','Diff'});
% end

% fprintf('Best parsimonious model (QR) = %d\n', Best_Model_QR);

% writetable(T_Q, 'Chennai_Best_model.xlsx', 'Sheet', 'QR');

% Best_Covariate_QR = combinations{Best_Model_QR};


% Best Model for Sea Level

% DIC_SL = DIC_TWL1_average(:);
% n = numel(DIC_SL);
% Model = (1:n)';

%  Automatically compute number of covariates
% NumCov = cellfun(@length, combinations(:));

% T_SL = table(Model, DIC_SL, NumCov, ...
    % 'VariableNames', {'Model', 'DIC_SL','NumCov'});

% if n == 1
    % T_SL.Diff = 0;
% else
    % Compute ΔDIC
    % minDIC = min(T_SL.DIC_SL);
    % T_SL.Diff = T_SL.DIC_SL - minDIC;

    % Acceptable models
    % T_SL = T_SL(T_SL.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: minimum number of covariates
    % min_cov = min(T_SL.NumCov);

    % Step 2: simplest models
    % simple_models = T_SL(T_SL.NumCov == min_cov, :);

    % Step 3: minimum DIC among simplest
    % [~, idx] = min(simple_models.DIC_SL);
    % Best_Model_TWL = simple_models.Model(idx);

    % Optional sorting
    % T_SL = sortrows(T_SL, {'NumCov','Diff'});
% end

% fprintf('Best parsimonious model (TWL) = %d\n', Best_Model_TWL);

% writetable(T_SL, 'Chennai_Best_model.xlsx', 'Sheet', 'TWL');

% Best_Covariate_TWL = combinations{Best_Model_TWL};

%% Window III: prior settings, one window per variable

% Variable 1
Prior_Var = 'Variable 1';   % shown in the prior window title
switch best_fit_PR
    case 'gev',       w03_marginal_prior_gev();       Prior_PR = GEV_SettingsMatrix;
    case 'gp',        w03_marginal_prior_gp();        Prior_PR = GP_Settings_Matrix;
    case 'gamma',     w03_marginal_prior_gamma();     Prior_PR = Gamma_Settings_Matrix;
    case 'lognormal', w03_marginal_prior_lognormal(); Prior_PR = Lognormal_Settings_Matrix;
    case 'weibull',   w03_marginal_prior_weibull();   Prior_PR = Weibull_Settings_Matrix;
    case 'normal',    w03_marginal_prior_normal();    Prior_PR = Normal_Settings_Matrix;
    case 'logistic',  w03_marginal_prior_logistic();  Prior_PR = Logistic_Settings_Matrix;
    case 'ev',        w03_marginal_prior_gumbel();    Prior_PR = Gumbel_Settings_Matrix;
end

% Variable 2
Prior_Var = 'Variable 2';   % shown in the prior window title
switch best_fit_QR
    case 'gev',       w03_marginal_prior_gev();       Prior_QR = GEV_SettingsMatrix;
    case 'gp',        w03_marginal_prior_gp();        Prior_QR = GP_Settings_Matrix;
    case 'gamma',     w03_marginal_prior_gamma();     Prior_QR = Gamma_Settings_Matrix;
    case 'lognormal', w03_marginal_prior_lognormal(); Prior_QR = Lognormal_Settings_Matrix;
    case 'weibull',   w03_marginal_prior_weibull();   Prior_QR = Weibull_Settings_Matrix;
    case 'normal',    w03_marginal_prior_normal();    Prior_QR = Normal_Settings_Matrix;
    case 'logistic',  w03_marginal_prior_logistic();  Prior_QR = Logistic_Settings_Matrix;
    case 'ev',        w03_marginal_prior_gumbel();    Prior_QR = Gumbel_Settings_Matrix;
end

% Variable 3
Prior_Var = 'Variable 3';   % shown in the prior window title
switch best_fit_TWL
    case 'gev',       w03_marginal_prior_gev();       Prior_TWL = GEV_SettingsMatrix;
    case 'gp',        w03_marginal_prior_gp();        Prior_TWL = GP_Settings_Matrix;
    case 'gamma',     w03_marginal_prior_gamma();     Prior_TWL = Gamma_Settings_Matrix;
    case 'lognormal', w03_marginal_prior_lognormal(); Prior_TWL = Lognormal_Settings_Matrix;
    case 'weibull',   w03_marginal_prior_weibull();   Prior_TWL = Weibull_Settings_Matrix;
    case 'normal',    w03_marginal_prior_normal();    Prior_TWL = Normal_Settings_Matrix;
    case 'logistic',  w03_marginal_prior_logistic();  Prior_TWL = Logistic_Settings_Matrix;
    case 'ev',        w03_marginal_prior_gumbel();    Prior_TWL = Gumbel_Settings_Matrix;
end



%% Seperating all data

Years=DATA(:,1);
PR=DATA(:,2);
QR=DATA(:,3);
TWL=DATA(:,4);
Covariate=DATA(:,5:end-1);
Range=DATA(:,1);
% Change_point=NaN;
if ~isnan(Change_point), Change_point = find(Years==Change_point); end   % change point from Window II (year -> row)

%% Standardizing the DATA

[o w]=size(DATA);
DATA_Standardized(1:o,1:w)=NaN;
DATA_Standardized(:,[1,end])=DATA(:,[1,end]);

mean_PR=mean(DATA(:,2));
sd_PR=sqrt(var(DATA(:,2)));

mean_QR=mean(DATA(:,3));
sd_QR=sqrt(var(DATA(:,3)));

mean_TWL=mean(DATA(:,4));
sd_TWL=sqrt(var(DATA(:,4)));

DATA_Standardized(:,2)=(DATA(:,2)-mean_PR)./sd_PR;
DATA_Standardized(:,3)=(DATA(:,3)-mean_QR)./sd_QR;
DATA_Standardized(:,4)=(DATA(:,4)-mean_TWL)./sd_TWL;

for i=5:w-1
    avg=mean(DATA(:,i));
    SD=sqrt(var(DATA(:,i)));
     DATA_Standardized(:,i)=(DATA(:,i)-avg)./SD;%
end

%% Seperating all data

Years=DATA_Standardized(:,1);
% PR=DATA_Standardized(:,2);
% QR=DATA_Standardized(:,3);
% TWL=DATA_Standardized(:,4);
Covariate=DATA_Standardized(:,5:end-1);
Range=DATA_Standardized(:,1);

%% Variables parameter series

% found in Window II
% [int1_var,Model_type1,int1_MW_par,Z_PR]=initial_var_Updated(PR,Covariate(:,Best_Covariate_PR),best_fit_PR,20);
% [int2_var,Model_type2,int2_MW_par,Z_QR]=initial_var_Updated(QR,Covariate(:,Best_Covariate_QR),best_fit_QR,20);
% [int3_var,Model_type3,int3_MW_par,Z_TWL]=initial_var_Updated(TWL,Covariate(:,Best_Covariate_TWL),best_fit_TWL,20);

int1_var=Variable_parameters1_Updated(int1_var,Model_type1,Change_point,PR,int1_MW_par,Covariate(:,Best_Covariate_PR),best_fit_PR);
int2_var=Variable_parameters1_Updated(int2_var,Model_type2,Change_point,QR,int2_MW_par,Covariate(:,Best_Covariate_QR),best_fit_QR);
int3_var=Variable_parameters1_Updated(int3_var,Model_type3,Change_point,TWL,int3_MW_par,Covariate(:,Best_Covariate_TWL),best_fit_TWL);

%% Univaraite parameters obtained after 100 evalutions

para_PR=PARA_FINAL_PR1(:,:,Best_Model_PR);
para_QR=PARA_FINAL_QR1(:,:,Best_Model_QR);
para_TWL=PARA_FINAL_TWL1(:,:,Best_Model_TWL);

count_PR= size(int1_var,1)*size(int1_var,2)- sum(isnan(int1_var), 'all');
count_QR= size(int2_var,1)*size(int2_var,2)- sum(isnan(int2_var), 'all');
count_TWL= size(int3_var,1)*size(int3_var,2)- sum(isnan(int3_var), 'all');

para_PR=para_PR(:,1:count_PR);
para_QR=para_QR(:,1:count_QR);
para_TWL=para_TWL(:,1:count_TWL);

%% Univariate Nonstationary Marginals for Flood Characterstics

[PDF_PR, CDF_PR,para_PR,params_PR]=marginal_calculator_Updated(PR,para_PR,Model_type1,int1_var,Covariate(:,Best_Covariate_PR),best_fit_PR);
[PDF_QR, CDF_QR,para_QR,params_QR]=marginal_calculator_Updated(QR,para_QR,Model_type2,int2_var,Covariate(:,Best_Covariate_QR),best_fit_QR);
[PDF_TWL, CDF_TWL,para_TWL,params_TWL]=marginal_calculator_Updated(TWL,para_TWL,Model_type3,int3_var,Covariate(:,Best_Covariate_TWL),best_fit_TWL);


%% Stationary modelling

% cha=5;
% evl=15000;
% bur=10000;
sts=1;

w04_marginal_mcmc();
cha = Run_Settings_Matrix{1,1};
evl = Run_Settings_Matrix{2,1};
bur = Run_Settings_Matrix{3,1};

%% Variables parameter series for stationary condition

[sta_int1_var,sta_Model_type1,sta_int1_MW_par,st_Z_PR]=initial_var_Updated(PR,Covariate(:,1),best_fit_PR,MW);
sta_int1_var(2,:)=NaN;
[sta_int2_var,sta_Model_type2,sta_int2_MW_par,st_Z_QR]=initial_var_Updated(QR,Covariate(:,1),best_fit_QR,MW);
sta_int2_var(2,:)=NaN;
[sta_int3_var,sta_Model_type3,sta_int3_MW_par,st_Z_TWL]=initial_var_Updated(TWL,Covariate(:,1),best_fit_TWL,MW);
sta_int3_var(2,:)=NaN;

sta_Model_type1(:,1)={'Stationary'};
sta_Model_type2(:,1)={'Stationary'};
sta_Model_type3(:,1)={'Stationary'};

sta_int1_var=Variable_parameters1_Updated(sta_int1_var,sta_Model_type1,Change_point,PR,sta_int1_MW_par,Covariate(:,Best_Covariate_PR),best_fit_PR);
sta_int2_var=Variable_parameters1_Updated(sta_int2_var,sta_Model_type2,Change_point,QR,sta_int2_MW_par,Covariate(:,Best_Covariate_QR),best_fit_QR);
sta_int3_var=Variable_parameters1_Updated(sta_int3_var,sta_Model_type3,Change_point,TWL,sta_int3_MW_par,Covariate(:,Best_Covariate_TWL),best_fit_TWL);

[sta_para_PR,sta_Rhat_PR,sta_accrate_PR,sta_mix_PR]= demc_all_Updated(sta_Model_type1,sta_int1_var,PR,evl,bur,sts,cha,Covariate(:,1),NaN,best_fit_PR,Prior_PR) ;
while max(sta_Rhat_PR)>1.1||any(isnan(sta_Rhat_PR))%||accrate_PR<0.3
    [sta_para_PR,sta_Rhat_PR,sta_accrate_PR,sta_mix_PR]= demc_all_Updated(sta_Model_type1,sta_int1_var,PR,evl,bur,sts,cha,Covariate(:,1),NaN,best_fit_PR,Prior_PR) ;
 end

[sta_para_QR,sta_Rhat_QR,sta_accrate_QR,sta_mix_QR]= demc_all_Updated(sta_Model_type2,sta_int2_var,QR,evl,bur,sts,cha,Covariate(:,Best_Covariate_QR),NaN,best_fit_QR,Prior_QR) ;
while max(sta_Rhat_QR)>1.1||any(isnan(sta_Rhat_QR))%||accrate_PR<0.3
[sta_para_QR,sta_Rhat_QR,sta_accrate_QR,sta_mix_QR]= demc_all_Updated(sta_Model_type2,sta_int2_var,QR,evl,bur,sts,cha,Covariate(:,Best_Covariate_QR),NaN,best_fit_QR,Prior_QR) ;
end

[sta_para_TWL,sta_Rhat_TWL,sta_accrate_TWL,sta_mix_TWL]= demc_all_Updated(sta_Model_type3,sta_int3_var,TWL,evl,bur,sts,cha,Covariate(:,Best_Covariate_TWL),NaN,best_fit_TWL,Prior_TWL) ;

while max(sta_Rhat_TWL)>1.1||any(isnan(sta_Rhat_TWL))%||accrate_PR<0.3
[sta_para_TWL,sta_Rhat_TWL,sta_accrate_TWL,sta_mix_TWL]= demc_all_Updated(sta_Model_type3,sta_int3_var,TWL,evl,bur,sts,cha,Covariate(:,Best_Covariate_TWL),NaN,best_fit_TWL,Prior_TWL) ;
end

%% Univariate Marginals for Flood Characterstics FOR STATIONARY CONDITION

[sta_PDF_PR, sta_CDF_PR,~,sta_params_PR]=marginal_calculator_without_log_Updated(PR,sta_para_PR,sta_Model_type1,sta_int1_var,Covariate(:,1),best_fit_PR);
[sta_PDF_QR, sta_CDF_QR,~,sta_params_QR]=marginal_calculator_without_log_Updated(QR,sta_para_QR,sta_Model_type2,sta_int2_var,Covariate(:,1),best_fit_QR);
[sta_PDF_TWL, sta_CDF_TWL,~,sta_params_TWL]=marginal_calculator_without_log_Updated(TWL,sta_para_TWL,sta_Model_type3,sta_int3_var,Covariate(:,1),best_fit_TWL);



%% Beginning of Bivariate Analysis

%% Window V: copula for each pair (copula TSW, Mann-Kendall, best covariates)
w05_copula_selection_tri();

% moved to w05_copula_selection_tri.mlapp (Window V)

% Copula parameter series

% QR_copula_MW_par=copula_Par_series_TSW1([PR QR],20);
% TWL_copula_MW_par=copula_Par_series_TSW1([PR TWL],20);
% DV_copula_MW_par=copula_Par_series_TSW1([TWL QR],20);



% copula_MW_par description
% Row 1: Copula parameters for Peak Flow and Peak Duration
% Row 2: Copula parameters for Peak Flow and Peak Volumne
% Row 3: Copula parameters for Peak Duration and Peak Volumne
% copula_MW_par=[QR_copula_MW_par;TWL_copula_MW_par;DV_copula_MW_par];


% copula_int_var description
% col 1 & col 2: PR and QR copula
% col 3 & col 4: PR and TWL copula
% col 5 & col 6: TWL and QR copula

% copula_Model_type={'-','-';'-','-';'-','-'};

% for i=1:1:3
    % [Z_copula(i,1), Z_copula(i,2), Z_copula(i,3)]=M_K_test(copula_MW_par(i,:));
    % if(Z_copula(i,3)==0)
        % copula_Model_type{i,1}='Stationary';
    % else
        % copula_Model_type{i,1}='Non-Stationary Trend';
    % end
   % col:1=Z value;Col:2=S value;Col:3=Trend(+1=+ve,-1=-ve,0=No trend)
% end
%col:1=Z value;Col:2=S value;Col:3=Trend(+1=+ve,-1=-ve,0=No trend)

if(sum(any(strcmp(copula_Model_type,'Non-Stationary Trend')))>0)
%     [p,q]=size(Covariate(:,Best_Covariate_PR));
    q = 1;
    copula_int_var(1:q+1,1:6)=NaN;  
else
    copula_int_var(1:1:2,1:6)=NaN;
end

% copula_Model_type = {'-','-';'-','-';'-','-'};
% 
% Z_copula = NaN(3,3);
% 
% for i = 1:3
% 
%     % Bootstrapped Mann-Kendall test
%     [~,C,k,Z] = BSMK_PCF(10000,copula_MW_par(i,:));
% 
%     % Store results
%     Z_copula(i,1) = Z;    % MK Z statistic
%     Z_copula(i,2) = C;    % Significance level (0,90,95,99)
%     Z_copula(i,3) = k;    % Optimal block length
% 
%     % Trend classification
%     if C~=0
% 
%         if Z>0
%             copula_Model_type{i,1} = 'Increasing';
%         else
%             copula_Model_type{i,1} = 'Decreasing';
%         end
% 
%     else
% 
%         copula_Model_type{i,1} = 'Stationary';
% 
%     end
% 
% end
% 
% %---------------------------------------------------------
% % Initialize optimization variables
% %---------------------------------------------------------
% 
% if any(~strcmp(copula_Model_type(:,1),'Stationary'))
% 
%     q = 1;          % Number of covariates
%     copula_int_var = NaN(q+1,6);
% 
% else
% 
%     copula_int_var = NaN(2,6);
% 
% end


%% Copula for non-stationary Multivariate marginals

[PR_k, PR_sigma, PR_mu]=coupula_prior_estimator1(Covariate(:,Best_Covariate_PR),PR,Model_type1,para_PR,5,best_fit_PR);
[QR_k, QR_sigma, QR_mu]=coupula_prior_estimator1(Covariate(:,Best_Covariate_QR),QR,Model_type2,para_QR,5,best_fit_QR);
[TWL_k, TWL_sigma, TWL_mu]=coupula_prior_estimator1(Covariate(:,Best_Covariate_TWL),TWL,Model_type3,para_TWL,5,best_fit_TWL);



% moved to w05_copula_selection_tri.mlapp (Window V)
% %% Prepare Covariates and Pairs

% Covariates = DATA_Standardized(:,5:10);
% numCov = size(Covariates,2);

% Pairs = {'PR-QR','PR-TWL','QR-TWL'};
% VarPairs = {[PR, QR], [PR, TWL], [QR, TWL]};
% CopulaType = 'Frank';
% Results = [];

%% Generate all combinations of 1 to 6 covariates

% CovCombos = {};
% for k = 1:numCov
    % combo_k = nchoosek(1:numCov, k);
    % for i = 1:size(combo_k,1)
        % CovCombos{end+1} = combo_k(i,:);
    % end
% end
% numComb = numel(CovCombos);

%% Loop through each variable pair
% for p = 1:3
    % ModelType = copula_Model_type{p,1};
    % fprintf('\n=== Evaluating %s (%s) ===\n', Pairs{p}, ModelType);

    % var1 = VarPairs{p}(:,1);
    % var2 = VarPairs{p}(:,2);

    % for c = 1:numComb
        % covIdx = CovCombos{c};
        % Cov = Covariates(:, covIdx);
        % fprintf('  Covariate combination %s ...\n', mat2str(covIdx));

        % --- 1. Log-likelihood estimation ---
        % [logL, theta] = log_likelihood_copula_CV(var1, var2, Cov, CopulaType, ModelType);

        % --- 2. WAIC ---
        % lppd = sum(log(mean(exp(logL),2)));
        % p_waic = sum(var(logL,[],2));
        % WAIC = -2*(lppd - p_waic);

        % --- 3. PSIS-LOO ---
        % lw = logL - max(logL,[],2);
        % lw = exp(lw);
        % lw = lw ./ sum(lw,2);
        % elpd_loo = sum(log(mean(lw,2)));
        % PSIS_LOO = -2*elpd_loo;

        % --- 4. DIC ---
        % D_bar = -2 * mean(sum(logL,2));        % mean deviance
        % D_hat = -2 * sum(mean(logL,1));        % deviance at mean
        % pD = D_bar - D_hat;                    % effective number of parameters
        % DIC = D_bar + pD;                      % DIC formula

        % --- 5. 5-Fold CV ---
        % K = 5;
        % N = length(var1);
        % cvp = cvpartition(N, 'KFold', K);
        % mseVals = zeros(K,1);

        % for k = 1:K
            % idxTrain = training(cvp,k);
            % idxTest = test(cvp,k);

            % [logL_train, theta_train] = log_likelihood_copula_CV(var1(idxTrain), var2(idxTrain), Cov(idxTrain,:), CopulaType, ModelType);
            % [logL_test, ~] = log_likelihood_copula_CV(var1(idxTest), var2(idxTest), Cov(idxTest,:), CopulaType, ModelType, theta_train);

            % mseVals(k) = mean((logL_test - mean(logL_train)).^2);
        % end
        % CV_MSE = mean(mseVals);

        % --- Store results ---
        % numCovInCombo = length(covIdx);
        % Results = [Results; {Pairs{p}, ModelType, mat2str(covIdx), numCovInCombo, WAIC, DIC}];
    % end
% end


%% Convert results to table
% Results = cell2table(Results, 'VariableNames', ...
    % {'Pair','ModelType','CovariateCombo','NumCov','WAIC','DIC'});

% disp(Results)

%% --- Identify Best Covariates (prefer simpler models) ---
% BestCombos = cell(1,3);
% WAIC_threshold = 1; % tolerance for preferring simpler models

% for p = 1:3
    % idx = strcmp(Results.Pair, Pairs{p});
    % SubResults = Results(idx,:);
    % [~, bestIdx] = min(SubResults.WAIC);
    % bestWAIC = SubResults.WAIC(bestIdx);

    % Sort by model complexity (fewest covariates first)
    % uniqueCovCounts = unique(SubResults.NumCov);
    % selectedCombo = SubResults.CovariateCombo{bestIdx};
    
    % for covCount = 1:max(uniqueCovCounts)
        % currentIdx = find(SubResults.NumCov == covCount);
        % if isempty(currentIdx), continue; end
        % [minWAIC, sIdx] = min(SubResults.WAIC(currentIdx));
        % if minWAIC <= bestWAIC + WAIC_threshold
            % selectedCombo = SubResults.CovariateCombo{currentIdx(sIdx)};
            % break;
        % end
    % end

    % BestCombos{p} = selectedCombo;
    % fprintf('\nBest covariate combo for %s (by WAIC, preferring simpler): %s\n', ...
        % Pairs{p}, BestCombos{p});
% end

%% Save best covariates for modeling
% BestCov_PR_QR  = str2num(BestCombos{1});
% BestCov_PR_TWL = str2num(BestCombos{2});
% BestCov_QR_TWL = str2num(BestCombos{3});

% disp('Selected best covariates:')
% disp([BestCov_PR_QR; BestCov_PR_TWL; BestCov_QR_TWL])



    % [copula_int_var(1:2, 1:2)] = variable_parameters_copula1( ...
    % copula_int_var(1:2, 1:2), ...      
    % copula_Model_type(1,:), ...
    % Change_point, PR, TWL, ...
    % copula_MW_par(1,:), ...
   % DATA_Standardized(:,BestCov_PR_TWL+(4)), ...                 % single covariate
    % CopulaType_PR_QR ...                                              % copula type added (Window V)
% );
% PR-QR and PR-TWL data / covariate swapped back (each slot now uses its own pair)
    [copula_int_var(1:2, 1:2)] = variable_parameters_copula1( ...
    copula_int_var(1:2, 1:2), ...      
    copula_Model_type(1,:), ...
    Change_point, PR, QR, ...
    copula_MW_par(1,:), ...
   DATA_Standardized(:,BestCov_PR_QR+(4)), ...                 % single covariate
    CopulaType_PR_QR ...                                              % copula type added (Window V)
);


% [copula_int_var(1:2, 3:4)] = variable_parameters_copula1( ...
    % copula_int_var(1:2, 3:4), ...       
    % copula_Model_type(2,:), ...
    % Change_point, PR, QR, ...
    % copula_MW_par(2,:), ...
    % DATA_Standardized(:,BestCov_PR_QR+(4)), ...                  % single covariate
    % CopulaType_PR_TWL ...                                              % copula type added (Window V)
% );
% PR-QR and PR-TWL data / covariate swapped back (each slot now uses its own pair)
[copula_int_var(1:2, 3:4)] = variable_parameters_copula1( ...
    copula_int_var(1:2, 3:4), ...       
    copula_Model_type(2,:), ...
    Change_point, PR, TWL, ...
    copula_MW_par(2,:), ...
    DATA_Standardized(:,BestCov_PR_TWL+(4)), ...                  % single covariate
    CopulaType_PR_TWL ...                                              % copula type added (Window V)
);


[copula_int_var(1:2, 5:6)] = variable_parameters_copula1( ...
    copula_int_var(1:2, 5:6), ...       % input int_var slice
    copula_Model_type(3,:), ...
    Change_point, QR, TWL, ...
    copula_MW_par(3,:), ...
    DATA_Standardized(:,BestCov_QR_TWL+(4)), ...                 % single covariate
    CopulaType_QR_TWL ...                                              % copula type added (Window V)
);


%% Window VI: copula priors and copula MCMC settings
w06_copula_prior_mcmc_tri();

% cha=5;
cha = Copula_Run_Settings_Matrix{1,1};
% evl=15000;
evl = Copula_Run_Settings_Matrix{2,1};
% bur=10000;
bur = Copula_Run_Settings_Matrix{3,1};
sts=1;

[copula_para_PR_QR,copula_Rhat_PR_QR,copula_accrate_PR_QR,copula_mix_PR_QR]=copula_demc_final(copula_Model_type{1,1},copula_int_var(1:2,1:2),PDF_PR,PDF_QR,CDF_PR,CDF_QR,cha,evl,sts,bur,DATA_Standardized(:,BestCov_PR_QR+(4)), CopulaType_PR_QR, Copula_Prior_PR_QR{1}, Copula_Prior_PR_QR{2}, Copula_Prior_PR_QR{3});   % copula type (Window V), prior (Window VI) added
[copula_para_PR_TWL,copula_Rhat_PR_TWL,copula_accrate_PR_TWL,copula_mix_PR_TWL]=copula_demc_final(copula_Model_type{2,1},copula_int_var(1:2,3:4),PDF_PR,PDF_TWL,CDF_PR,CDF_TWL,cha,evl,sts,bur, DATA_Standardized(:,BestCov_PR_TWL+(4)), CopulaType_PR_TWL, Copula_Prior_PR_TWL{1}, Copula_Prior_PR_TWL{2}, Copula_Prior_PR_TWL{3});   % copula type (Window V), prior (Window VI) added
[copula_para_TWL_QR,copula_Rhat_TWL_QR,copula_accrate_TWL_QR,copula_mix_TWL_QR]=copula_demc_final(copula_Model_type{3,1},copula_int_var(1:2,5:6),PDF_TWL,PDF_QR,CDF_TWL,CDF_QR,cha,evl,sts,bur, DATA_Standardized(:,BestCov_QR_TWL+(4)), CopulaType_QR_TWL, Copula_Prior_QR_TWL{1}, Copula_Prior_QR_TWL{2}, Copula_Prior_QR_TWL{3});   % copula type (Window V), prior (Window VI) added

% Calculating Time varying copula parameters for all three combinations
teta_PR_QR=copula_parameters_NS(copula_Model_type(1,1),copula_para_PR_QR, DATA_Standardized(:,BestCov_PR_QR+(4)));
teta_PR_TWL=copula_parameters_NS(copula_Model_type(2,1),copula_para_PR_TWL, DATA_Standardized(:,BestCov_PR_TWL+(4)));
teta_TWL_QR=copula_parameters_NS(copula_Model_type(3,1),copula_para_TWL_QR, DATA_Standardized(:,BestCov_QR_TWL+(4)));


%% Copula parameter series

QR_copula_MW_par=copula_Par_series_TSW1([PR QR],MW,CopulaType_PR_QR);   % MW (Window II) and copula type (Window V) added
TWL_copula_MW_par=copula_Par_series_TSW1([PR TWL],MW,CopulaType_PR_TWL);   % MW (Window II) and copula type (Window V) added
DV_copula_MW_par=copula_Par_series_TSW1([TWL QR],MW,CopulaType_QR_TWL);   % MW (Window II) and copula type (Window V) added

% PDV_copula_MW_par=copula_Par_series_TSW('gev',[PR QR TWL],38);

% copula_MW_par description
% Row 1: Copula parameters for Peak Flow and Peak Duration
% Row 2: Copula parameters for Peak Flow and Peak Volumne
% Row 3: Copula parameters for Peak Duration and Peak Volumne
sta_copula_MW_par=[QR_copula_MW_par;TWL_copula_MW_par;DV_copula_MW_par];


% copula_int_var description
% col 1 & col 2: PR and QR copula
% col 3 & col 4: PR and TWL copula
% col 5 & col 6: TWL and QR copula

sta_copula_Model_type={'Stationary','-';'Stationary','-';'Stationary','-'};

% for i=1:1:3
%     [Z_copula(i,1), Z_copula(i,2), Z_copula(i,3)]=M_K_test(copula_MW_par(i,:));
%     if(Z_copula(i,3)==0)
%         copula_Model_type{i,1}='Stationary';
%     else
%         copula_Model_type{i,1}='Non-Stationary Trend';
%     end
%    % col:1=Z value;Col:2=S value;Col:3=Trend(+1=+ve,-1=-ve,0=No trend)
% end
% %col:1=Z value;Col:2=S value;Col:3=Trend(+1=+ve,-1=-ve,0=No trend)

if(sum(any(strcmp(sta_copula_Model_type,'Non-Stationary Trend')))>0)
    [p,q]=size(Covariate(:,Best_Covariate_PR));
    sta_copula_int_var(1:q+1,1:6)=NaN;  
else
    sta_copula_int_var(1:1:2,1:6)=NaN;
end

%% Copula for Stationary Multivariate marginals

[sta_PR_k, sta_PR_sigma, sta_PR_mu]=coupula_prior_estimator1(Covariate(:,Best_Covariate_PR),PR,sta_Model_type1,sta_para_PR,5,best_fit_PR);
[sta_QR_k, sta_QR_sigma, sta_QR_mu]=coupula_prior_estimator1(Covariate(:,Best_Covariate_QR),QR,sta_Model_type2,sta_para_QR,5,best_fit_QR);
[sta_TWL_k, sta_TWL_sigma, sta_TWL_mu]=coupula_prior_estimator1(Covariate(:,Best_Covariate_TWL),TWL,sta_Model_type3,sta_para_TWL,5,best_fit_TWL);


% PR-QR / PR-TWL data swapped back (each slot now uses its own pair)
% [sta_copula_int_var(:,1:2)]=variable_parameters_copula(sta_copula_int_var(:,1:2),sta_copula_Model_type(1,:),Change_point,PR,TWL,sta_copula_MW_par(1,:),Covariate(:,Best_Covariate_PR));
[sta_copula_int_var(:,1:2)]=variable_parameters_copula(sta_copula_int_var(:,1:2),sta_copula_Model_type(1,:),Change_point,PR,QR,sta_copula_MW_par(1,:),Covariate(:,Best_Covariate_PR),CopulaType_PR_QR);   % copula type added (Window V)
% PR-QR / PR-TWL data swapped back (each slot now uses its own pair)
% [sta_copula_int_var(:,3:4)]=variable_parameters_copula(sta_copula_int_var(:,3:4),sta_copula_Model_type(2,:),Change_point,PR,QR,sta_copula_MW_par(2,:),Covariate(:,Best_Covariate_QR));
[sta_copula_int_var(:,3:4)]=variable_parameters_copula(sta_copula_int_var(:,3:4),sta_copula_Model_type(2,:),Change_point,PR,TWL,sta_copula_MW_par(2,:),Covariate(:,Best_Covariate_QR),CopulaType_PR_TWL);   % copula type added (Window V)
[sta_copula_int_var(:,5:6)]=variable_parameters_copula(sta_copula_int_var(:,5:6),sta_copula_Model_type(3,:),Change_point,QR,TWL,sta_copula_MW_par(3,:),Covariate(:,Best_Covariate_TWL),CopulaType_QR_TWL);   % copula type added (Window V)

% cha=5;
cha = Copula_Run_Settings_Matrix{1,1};
% evl=15000;
evl = Copula_Run_Settings_Matrix{2,1};
% bur=10000;
bur = Copula_Run_Settings_Matrix{3,1};
sts=1;

[sta_copula_para_PR_QR,sta_copula_Rhat_PR_QR,sta_copula_accrate_PR_QR,sta_copula_mix_PR_QR]=copula_demc_final(sta_copula_Model_type{1,1},sta_copula_int_var(:,1:2),sta_PDF_PR,sta_PDF_QR,sta_CDF_PR,sta_CDF_QR,cha,evl,sts,bur,Covariate(:,Best_Covariate_PR), CopulaType_PR_QR, Copula_Prior_PR_QR{1}, Copula_Prior_PR_QR{2}, Copula_Prior_PR_QR{3});   % copula type (Window V), prior (Window VI) added
[sta_copula_para_PR_TWL,sta_copula_Rhat_PR_TWL,sta_copula_accrate_PR_TWL,sta_copula_mix_PR_TWL]=copula_demc_final(sta_copula_Model_type{2,1},sta_copula_int_var(:,3:4),sta_PDF_PR,sta_PDF_TWL,sta_CDF_PR,sta_CDF_TWL,cha,evl,sts,bur,Covariate(:,Best_Covariate_QR), CopulaType_PR_TWL, Copula_Prior_PR_TWL{1}, Copula_Prior_PR_TWL{2}, Copula_Prior_PR_TWL{3});   % copula type (Window V), prior (Window VI) added
[sta_copula_para_TWL_QR,sta_copula_Rhat_TWL_QR,sta_copula_accrate_TWL_QR,sta_copula_mix_TWL_QR]=copula_demc_final(sta_copula_Model_type{3,1},sta_copula_int_var(:,5:6),sta_PDF_TWL,sta_PDF_QR,sta_CDF_TWL,sta_CDF_QR,cha,evl,sts,bur,Covariate(:,Best_Covariate_TWL), CopulaType_QR_TWL, Copula_Prior_QR_TWL{1}, Copula_Prior_QR_TWL{2}, Copula_Prior_QR_TWL{3});   % copula type (Window V), prior (Window VI) added

% Calculating stationary copula parameters for all three combinations
sta_teta_PR_QR=copula_parameters_NS(sta_copula_Model_type(1,1),sta_copula_para_PR_QR,Covariate(:,Best_Covariate_PR));
sta_teta_PR_TWL=copula_parameters_NS(sta_copula_Model_type(2,1),sta_copula_para_PR_TWL,Covariate(:,Best_Covariate_QR));
sta_teta_TWL_QR=copula_parameters_NS(sta_copula_Model_type(3,1),sta_copula_para_TWL_QR,Covariate(:,Best_Covariate_TWL));


%% Bivariate CDF 

% Non_stationary_Bivariate PR-QR CDF
for i= 1:size(CDF_PR)
NS_PR_QR_CDF(i,1) = copulacdf(CopulaType_PR_QR,[CDF_PR(i,1) CDF_QR(i,1)],mean(teta_PR_QR(:,i)));   % was "Frank" (copula chosen in Window V)
end

% stationary_Bivariate PR-QR CDF
for i= 1:size(sta_CDF_PR)
S_PR_QR_CDF(i,1) = copulacdf(CopulaType_PR_QR,[sta_CDF_PR(i,1) sta_CDF_QR(i,1)],mean(sta_teta_PR_QR(:,i)));   % was "Frank" (copula chosen in Window V)
end

% Non_stationary_Bivariate PR-TWL CDF
for i= 1:size(CDF_PR)
NS_PR_TWL_CDF(i,1) = copulacdf(CopulaType_PR_TWL,[CDF_PR(i,1) CDF_TWL(i,1)],mean(teta_PR_TWL(:,i)));   % was "Frank" (copula chosen in Window V)
end

% Non_stationary_Bivariate PR-TWL CDF
for i= 1:size(sta_CDF_PR)
S_PR_TWL_CDF(i,1) = copulacdf(CopulaType_PR_TWL,[sta_CDF_PR(i,1) sta_CDF_TWL(i,1)],mean(sta_teta_PR_TWL(:,i)));   % was "Frank" (copula chosen in Window V)
end

% Non_stationary_Bivariate TWL-QR CDF
for i= 1:size(CDF_PR)
NS_TWL_QR_CDF(i,1) = copulacdf(CopulaType_QR_TWL,[CDF_TWL(i,1) CDF_QR(i,1)],mean(teta_TWL_QR(:,i)));   % was "Frank" (copula chosen in Window V)
end

% Non_stationary_Bivariate TWL-QR CDF
for i= 1:size(sta_CDF_PR)
S_TWL_QR_CDF(i,1) = copulacdf(CopulaType_QR_TWL,[sta_CDF_TWL(i,1) sta_CDF_QR(i,1)],mean(sta_teta_TWL_QR(:,i)));   % was "Frank" (copula chosen in Window V)
end


%% Window IX: C-Vine copula (conditional copula of Variable 2 - Variable 3 given Variable 1)
w07_trivariate_copula_cvine();

%% %% Beginning of Trivariate Analysis

A = [1 1 2;
     0 2 1;
     0 0 3];

S_U1 = sta_CDF_QR; S_U2 = sta_CDF_PR; S_U3 = sta_CDF_TWL;

S_theta12 = median(median(sta_teta_PR_QR(:,:)));
S_theta23 = median(median(sta_teta_PR_TWL(:,:)));

% 1) conditional transforms via h-functions from your package
S_U1_given_2 = hfunc(S_U1, S_U2, CopulaType_PR_QR, S_theta12);   % F_{1|2}(U1|U2)   % was 'Frank' (copula chosen in Window V)
S_U3_given_2 = hfunc(S_U3, S_U2, CopulaType_PR_TWL, S_theta23);   % F_{3|2}(U3|U2)   % was 'Frank' (copula chosen in Window V)

% 2) fit c13;2 on these conditional pseudo-obs
% [S_fam132, S_theta132, S_loglik132, S_mcrit132] = copulaselect([S_U1_given_2 S_U3_given_2], 'Frank');
[S_fam132, S_theta132, S_loglik132, S_mcrit132] = copulaselect([S_U1_given_2 S_U3_given_2], CVine_Copula);   % copula chosen in Window IX
% [S_fam132, S_theta132, S_loglik132, S_mcrit132] = copulaselect([S_PR_QR_CDF S_PR_TWL_CDF], 'Frank');

%% Non-Stationary Conditional copula pair

% Inputs:
% u: n x 3 pseudo-observations (columns are 1,2,3)
% fam12, theta12: fitted family/param for c12
% fam23, theta23: fitted family/param for c23
% cand: cell array of candidate families for c13;2, e.g. {'gauss','t','frank','clayton','gumbel'}


NS_U1 = CDF_QR; NS_U2 = CDF_PR; NS_U3 = CDF_TWL;

NS_theta12 = median(teta_PR_QR(:,:));
NS_theta23 = median(teta_PR_TWL(:,:));

NS_theta12 = NS_theta12';
NS_theta23 = NS_theta23';

% 1) conditional transforms via h-functions from your package
for i=1:size(NS_theta12)
NS_U1_given_2(i,1) = hfunc(NS_U1(i,1), NS_U2(i,1), CopulaType_PR_QR, NS_theta12(i,1));   % F_{1|2}(U1|U2)   % was 'Frank' (copula chosen in Window V)
NS_U3_given_2(i,1) = hfunc(NS_U3(i,1), NS_U2(i,1), CopulaType_PR_TWL, NS_theta23(i,1));   % F_{3|2}(U3|U2)   % was 'Frank' (copula chosen in Window V)
end

% 2) fit c13;2 on these conditional pseudo-obs
% [NS_fam132, NS_theta132, NS_loglik132, NS_mcrit132] = copulaselect([NS_U1_given_2 NS_U3_given_2], 'Frank');
[NS_fam132, NS_theta132, NS_loglik132, NS_mcrit132] = copulaselect([NS_U1_given_2 NS_U3_given_2], CVine_Copula);   % copula chosen in Window IX
% NS_theta132 = repmat(NS_theta132, 46, 1);

% window = 20;
window = MW;   % moving window from Window II
n = length(NS_U1_given_2);
NS_theta132 = nan(n,1);

for i = 1:n
    % compute rolling window bounds
    startIdx = max(1, i - window + 1);
    endIdx   = min(n, i);
    
    % data for this window
    data = [NS_U1_given_2(startIdx:endIdx), NS_U3_given_2(startIdx:endIdx)];
    
    % fit copula
    % [~, theta, ~, ~] = copulaselect(data, 'Frank');
    [~, theta, ~, ~] = copulaselect(data, CVine_Copula);   % copula chosen in Window IX
    
    % assign result at position i
    NS_theta132(i) = theta;
end




% for d = 3 the family and theta should be 2x2:
% family = { family12, family23;
%            family13|2,  0      };
% theta  = { theta12, theta23;
%            theta13|2, []   };

% family = {'Frank', 'Frank';
%           'Frank', 0};
family = {CopulaType_PR_QR, CopulaType_PR_TWL;   % pair copulas from Window V
          CVine_Copula, 0};                      % conditional copula from Window IX (was 'Frank')

S_Tetha = { S_theta12,  S_theta23;
            S_theta132, [] };

NS_Tetha = { NS_theta12, NS_theta23;
             NS_theta132, [] };

S_Trivariate_CDF = vinecdf_fixed([S_U1 S_U2 S_U3], A, family, S_Tetha);


for i = 1:length(NS_U1_given_2)
    theta1 = NS_Tetha{1,1}(i);   % i-th value from cell (1,1)
    theta2 = NS_Tetha{1,2}(i);   % i-th value from cell (1,2)
    theta3 = NS_Tetha{2,1}(i);   % i-th value from cell (1,3)

    % put them back into same cell structure for vinecdf_fixed
    theta_now = {theta1, theta2; theta3, []};

    NS_Trivariate_CDF(i,1) = vinecdf_fixed([NS_U1(i,1) NS_U2(i,1) NS_U3(i,1)], ...
                                           A, family, theta_now);
end


%% Window IV: return periods (one set for bivariate and trivariate) and OR / AND scenario
w08_return_periods_tri_cvine();

%% Window XI: plot and save options
w09_plot_save_options_tri();

% best model tables from Window II (written here so they go into the folder chosen in Window XI)
if Save_Excel
writetable(T_PR, fullfile(fileLocation, 'Best_model.xlsx'), 'Sheet', 'PR');
writetable(T_Q, fullfile(fileLocation, 'Best_model.xlsx'), 'Sheet', 'QR');
writetable(T_SL, fullfile(fileLocation, 'Best_model.xlsx'), 'Sheet', 'TWL');
end

%% Bivaraite RP corresponding univariate return level

% Return periods of interest
% T = [2 5 10 25 50 100];   % now from Window IV

%% --- PR & QR ---

[RP_OR_PRQR, RP_AND_PRQR, RP_OR_st_PRQR, RP_AND_st_PRQR, ...
 RL_var1_PR, RL_var2_QR, RL_var1_st_PR, RL_var2_st_QR] = ...
    BivariateJointRP1(PR, QR, teta_PR_QR, sta_teta_PR_QR, ...
    params_PR, params_QR, sta_params_PR, sta_params_QR, ...
    Time, best_fit_PR, best_fit_QR, T, CopulaType_PR_QR);   % copula type added (Window V)

%% --- PR & TWL ---

[RP_OR_PRTWL, RP_AND_PRTWL, RP_OR_st_PRTWL, RP_AND_st_PRTWL, ...
 RL_var1_PR, RL_var3_TWL, RL_var1_st_PR, RL_var3_st_TWL] = ...
    BivariateJointRP1(PR, TWL, teta_PR_TWL, sta_teta_PR_TWL, ...
    params_PR, params_TWL, sta_params_PR, sta_params_TWL, ...
    Time, best_fit_PR, best_fit_TWL, T, CopulaType_PR_TWL);   % copula type added (Window V)

%% --- QR & TWL ---

[RP_OR_QRTWL, RP_AND_QRTWL, RP_OR_st_QRTWL, RP_AND_st_QRTWL, ...
 RL_var2_QR, RL_var3_TWL, RL_var2_st_QR, RL_var3_st_TWL] = ...
    BivariateJointRP1(QR, TWL, teta_TWL_QR, sta_teta_TWL_QR, ...
    params_QR, params_TWL, sta_params_QR, sta_params_TWL, ...
    Time, best_fit_QR, best_fit_TWL, T, CopulaType_QR_TWL);   % copula type added (Window V)

disp('--- Joint Return Periods Computed for All Pairs ---');


%% Trivaraite RP corresponding to univariate return level

[Tri_RP_OR_NS, Tri_RP_AND_NS, Tri_RP_OR_ST, Tri_RP_AND_ST, ...
          Tri_RL_PR_NS, Tri_RL_QR_NS, Tri_RL_TWL_NS, Tri_RL_PR_ST, Tri_RL_QR_ST, Tri_RL_TWL_ST] = ...
           TrivariateJointRP_Yearwise_New(PR, QR, TWL, ...
          params_PR, params_QR, params_TWL, ...
          sta_params_PR, sta_params_QR, sta_params_TWL, ...
          best_fit_PR, best_fit_QR, best_fit_TWL, T,NS_theta12,NS_theta23,NS_theta132,...
          S_theta12,S_theta23,S_theta132,Time,family);   % vine copulas added (Window V)


%% Preparing Excel for Bivariate and Trivariate JRP
 

 filename = "Chennai_JRP_Final_Vine.xlsx";

%  foldername ="E:\Compound_Flooding\Data\New_Result_EEMD\Chennai"; % location of Folder to store the figures 

% foldername = "E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai_Vine";   % save folder from Window XI

if Save_Excel
SaveJointReturnPeriodsToExcel_PerReturnPeriod(foldername, T, ...
    RL_var1_PR, RL_var2_QR, RL_var3_TWL, ...
    RL_var1_st_PR, RL_var2_st_QR, RL_var3_st_TWL, ...
    RP_OR_PRQR, RP_OR_PRTWL, RP_OR_QRTWL, ...
    RP_OR_st_PRQR, RP_OR_st_PRTWL, RP_OR_st_QRTWL, ...
    RP_AND_PRQR, RP_AND_PRTWL, RP_AND_QRTWL, ...
    RP_AND_st_PRQR, RP_AND_st_PRTWL, RP_AND_st_QRTWL, ...
    Tri_RP_OR_NS, Tri_RP_OR_ST, Tri_RP_AND_NS, Tri_RP_AND_ST);


disp(['Results saved to ', filename]);
end





%% Saving all results  

% Ending parallel Pool
delete(gcp('nocreate'));  % Shut down the parallel pool
toc


% Output MAT-file path
% finalsave="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai_Vine\EEMD_FACT_CFPF_Chennai.mat";    % save folder from Window XI


% Create output folder if it does not exist
if Save_Workspace
saveFolder = fileparts(finalsave);

if ~exist(saveFolder, 'dir')
    mkdir(saveFolder);
end

% Save all workspace variables
save(finalsave, '-v7.3');

% Confirmation
fprintf('\nEntire MATLAB workspace saved successfully.\n');
fprintf('File location:\n%s\n', finalsave);
end


%% Plots

%% Figure 1: Time Series of Variables
if Plot_Figures_Tri(1)

% Create figure and store its handle
fig = figure('Name', 'Figure 1: Time Series Plot', ...
             'NumberTitle', 'off');

set(fig, 'Color', 'w', 'Units', 'centimeters', ...
    'Position', [13, 3, 21, 14]);

% Sort data by year
DATA = sortrows(DATA, 1);
DataRange = DATA(:, 1);

% Colors: Var1, Var2, and Var3
colors = [
    0.3, 0.6, 0.1
    0.1, 0.4, 0.8
    0.9, 0.3, 0.3
];

lineWidth = 2;
gridColor = [0.9, 0.9, 0.9];
markerStyle = 'o';
markerSize = 5;

set(groot, 'DefaultAxesFontName', 'Times New Roman');



% Variable 1 

ax1 = subplot(3, 1, 1, 'Parent', fig);

plot(ax1, DataRange, DATA(:, 2), ...
    'Color', colors(1, :), ...
    'LineWidth', lineWidth, ...
    'Marker', markerStyle, ...
    'MarkerFaceColor', colors(1, :), ...
    'MarkerSize', markerSize);

xlim(ax1, [min(DataRange)-0.5, max(DataRange)+0.5]);
xlabel(ax1, 'Years', 'FontWeight', 'bold', 'FontSize', 12);
ylabel(ax1, AMS1{1,2}, ...
    'FontWeight', 'bold', 'FontSize', 12);
grid(ax1, 'on');
set(ax1, 'GridColor', gridColor, 'FontSize', 10);

% Variable 2
ax2 = subplot(3, 1, 2, 'Parent', fig);

plot(ax2, DataRange, DATA(:, 3), ...
    'Color', colors(2, :), ...
    'LineWidth', lineWidth, ...
    'Marker', markerStyle, ...
    'MarkerFaceColor', colors(2, :), ...
    'MarkerSize', markerSize);

xlim(ax2, [min(DataRange)-0.5, max(DataRange)+0.5]);
xlabel(ax2, 'Years', 'FontWeight', 'bold', 'FontSize', 12);
label_Q = strrep(AMS1{1,3}, 'm3/sec', 'm^3/s');
ylabel(ax2, label_Q, ...
    'Interpreter', 'tex', ...
    'FontWeight', 'bold', 'FontSize', 12);
grid(ax2, 'on');
set(ax2, 'GridColor', gridColor, 'FontSize', 10);


% % Variable 3
ax3 = subplot(3, 1, 3, 'Parent', fig);
plot(ax3,DataRange, DATA(:, 4), 'Color', colors(3, :), 'LineWidth', lineWidth, ...
    'Marker', markerStyle, 'MarkerFaceColor', colors(3, :), 'MarkerSize', markerSize);
xlim(ax3, [min(DataRange)-0.5, max(DataRange)+0.5]);
xlabel(ax3, 'Years', 'FontWeight', 'bold', 'FontSize', 12);
ylabel(ax3, AMS1{1,4}, ...
    'FontWeight', 'bold', 'FontSize', 12);
grid(ax3, 'on');
set(ax3, 'GridColor', gridColor, 'FontSize', 10);


% Create folder if it does not exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end


%Save the figure in the specified folder
print(fullfile(folderPath, 'Figure_1_Time Series Plot'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_1_Time Series Plot'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Figure_1_Time Series Plot'));
% hgexport(gcf, fullfile(folderPath, 'Figure_1_Time Series Plot.eps'));



end
%% Figure 2: Scatter plot between pairs of variable 
if Plot_Figures_Tri(2)


DATA = sortrows(DATA, 1);

%% 2. Output folder
% Change this path if required
% folderPath = ...
    % 'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai';
% (save folder from Window XI)

if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end

%% 3. Define variable labels
label_PR = AMS1{1,2};

label_QR = AMS1{1,3};
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

label_TWL = AMS1{1,4};

%% 4. Extract variables
PR  = DATA(:,2);
QR  = DATA(:,3);
TWL = DATA(:,4);

%% 5. Define all three variable pairs
PairData = {
    PR,  QR,  label_PR, label_QR,  'PR_QR';
    PR,  TWL, label_PR, label_TWL, 'PR_TWL';
    QR,  TWL, label_QR, label_TWL, 'QR_TWL'
};

%% 6. Define different colors for each plot
plotColors = [
    0.20, 0.60, 0.80;   % Blue: PR-QR
    0.85, 0.33, 0.10;   % Orange: PR-TWL
    0.47, 0.67, 0.19    % Green: QR-TWL
];

%% 7. Plot settings
nBins = 20;
markerSize = 25;

% Font settings
set(groot, 'DefaultAxesFontName', 'Times New Roman');
set(groot, 'DefaultTextFontName', 'Times New Roman');

%% 8. Generate and save all three scatter-histogram plots
for k = 1:size(PairData,1)

    % Extract pair information
    xData = PairData{k,1};
    yData = PairData{k,2};

    xLabelText = PairData{k,3};
    yLabelText = PairData{k,4};
    pairName = PairData{k,5};

    % Remove invalid observations
    valid = isfinite(xData) & isfinite(yData);

    x = xData(valid);
    y = yData(valid);

    % Create figure
    fig = figure( ...
        'Name', ['Scatter-Histogram: ' pairName], ...
        'NumberTitle', 'off');

    set(fig, ...
        'Color', 'w', ...
        'Units', 'centimeters', ...
        'Position', [13, 5, 14.81, 11.11]);

    % Scatter-histogram plot
    scatterhist(x, y, ...
        'NBins', nBins, ...
        'Marker', '.', ...
        'MarkerSize', markerSize, ...
        'Color', plotColors(k,:));

    % Axis labels
    xlabel(xLabelText, ...
        'Interpreter', 'tex', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'FontWeight', 'bold');

    ylabel(yLabelText, ...
        'Interpreter', 'tex', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'FontWeight', 'bold');

    % Format axes
    ax = findall(fig, 'Type', 'axes');

    set(ax, ...
        'FontName', 'Times New Roman', ...
        'FontSize', 10, ...
        'Box', 'on', ...
        'LineWidth', 1);

    % Output filename
    baseFile = fullfile(folderPath, ...
        ['Figure_ScatterHist_' pairName]);

    % Save PNG at 600 DPI
    print(fig, [baseFile '.png'], '-dpng', '-r600');

    % Save TIFF at 600 DPI
    print(fig, [baseFile '.tiff'], '-dtiff', '-r600');

    % Save editable MATLAB figure
    savefig(fig, [baseFile '.fig']);

    % Save EPS
    % hgexport(fig, [baseFile '.eps']);

    fprintf('Saved: Figure_ScatterHist_%s\n', pairName);

end



end
%% Figure 5: Marginal Parameter Trends 
if Plot_Figures_Tri(5)


int_MW_par(1:size(int3_MW_par,1),1:size(int3_MW_par,2),3)=NaN;
int_MW_par(1:size(int1_MW_par,1),:,1)=int1_MW_par;
int_MW_par(1:size(int2_MW_par,1),:,2)=int2_MW_par;
int_MW_par(1:size(int3_MW_par,1),:,3)=int3_MW_par;
% Z(:,:,1)=Z_PR;
% Z(:,:,2)=Z_TWL;
% Z(:,:,3)=Z_QR;

figure('Name','Figure 5: Trend_in_Marginal_Parameter','NumberTitle','off');

Marginal_Parameter_Trend_Plot_Trivariate(int_MW_par,{best_fit_PR,best_fit_QR,best_fit_TWL},Years,MW,5,AMS1)   % MW from Window II

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure_5_Trend_in_Marginal_Parameter', 5)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta');  


end
%% Figure 6:Copula Parameter Trend for all 3 pairs
if Plot_Figures_Tri(6)


figure('Name','Figure 6: Trend_in_Copula_Parameter','NumberTitle','off');

Copula_Parameter_Trend_Plot_Bivariate_Pair([QR_copula_MW_par;TWL_copula_MW_par;DV_copula_MW_par],Years,MW,6,AMS1)   % MW from Window II

% Create folder if it does not exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end


%Save the figure in the specified folder
print(fullfile(folderPath, 'Figure_6_Trend_in_Copula_Parameter'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_6_Trend_in_Copula_Parameter'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Figure_6_Trend_in_Copula_Parameter'));
% hgexport(gcf, fullfile(folderPath, 'Figure_6_Trend_in_Copula_Parameter.eps'));



end
%% Figure 7-12: Univariate Stationary & Non-Stationary Return Period Vs Return Level Plots
if Plot_Figures_Tri(7)

% Stationary Univariate RL Variable 1 

figure('Name', sprintf('Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,2}))), ...
    'Visible', 'off');

Stationary_Univariate_Variable_1_RP_RL_plot( ...
    sta_params_PR, best_fit_PR, Time, ...
    sprintf('Return Level [%s]', char(string(AMS1{1,2}))), 7);

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 7_S_RP_RL_plot_univariate',7)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end
if Plot_Figures_Tri(8)

 % Non-Stationary Univariate RL Variable 1 

figure('Name', sprintf('Non-stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,2}))), ...
    'Visible', 'off');

 Non_Stationary_Univariate_Variable_1_RP_RL_plot( ...
    params_PR,best_fit_PR,Time, ...
    sprintf('Return Level [%s]', char(string(AMS1{1,2}))), 8);


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 6_NS_RP_RL_plot_univariate',8)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta');  
end
if Plot_Figures_Tri(9)


% Stationary Univariate RL Variable 2 

% label with superscript 3

label_QR = char(string(AMS1{1,3}));
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

figure('Name', sprintf('Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,3}))), ...
    'Visible', 'off');

Stationary_Univariate_Variable_2_RP_RL_plot( ...
    sta_params_QR, best_fit_QR, Time, ...
    sprintf('Return Level [%s]', label_QR), 9);

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 9_S_RP_RL_plot_univariate',9)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end
if Plot_Figures_Tri(10)


% Non-Stationary Univariate RL Variable 2 

label_QR = char(string(AMS1{1,3}));
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

figure('Name', sprintf('Non-Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,3}))), ...
    'Visible', 'off');

Non_Stationary_Univariate_Variable_2_RP_RL_plot( ...
    params_QR,best_fit_QR,Time, ...
    sprintf('Return Level [%s]', label_QR), 10);


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 10_NS_RP_RL_plot_univariate',10)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta');  
end
if Plot_Figures_Tri(11)

 


% Stationary Univariate RL Variable 3 

figure('Name', sprintf('Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,4}))), ...
    'Visible', 'off');

Stationary_Univariate_Variable_3_RP_RL_plot( ...
    sta_params_TWL, best_fit_TWL, Time, ...
    sprintf('Return Level [%s]', char(string(AMS1{1,4}))), 11);

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 11_S_RP_RL_plot_univariate',11)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end
if Plot_Figures_Tri(12)

 % Non-Stationary Univariate RL Variable 1 

figure('Name', sprintf('Non-stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,4}))), ...
    'Visible', 'off');

 Non_Stationary_Univariate_Variable_3_RP_RL_plot( ...
    params_TWL,best_fit_TWL,Time, ...
    sprintf('Return Level [%s]', char(string(AMS1{1,4}))), 12);


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 12_NS_RP_RL_plot_univariate',12)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta');  
end





%% Figure 13:  Time Varying Effective Return Level Plot Univariate
if Plot_Figures_Tri(13)


figure('Name','Figure 13: Time Varying Effective Return Level','NumberTitle','off');
gca=figure(13);
set(gcf, 'Units', 'centimeters', 'Position', [2 2 30 18]);

t= tiledlayout(2,3,"TileSpacing","compact","Padding","compact");


%% Variable labels
label_PR = char(string(AMS1{1,2}));
label_QR = char(string(AMS1{1,3}));
label_TWL = char(string(AMS1{1,4}));

% Format discharge and water-level units
label_PR  = strrep(label_PR, 'm3/sec', 'm^3/s');
label_PR  = strrep(label_PR, 'm3/s', 'm^3/s');

label_QR  = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR  = strrep(label_QR, 'm3/s', 'm^3/s');

label_TWL = strrep(label_TWL, 'm3/sec', 'm^3/s');
label_TWL = strrep(label_TWL, 'm3/s', 'm^3/s');

%% =========================================================
% ROW 1: STATIONARY RETURN LEVELS
% Tiles 1, 2, 3
% ==========================================================

% Tile 1: Precipitation (PR) - Stationary
[RL_PR_S, RL1_PR_S, RL2_PR_S, RL3_PR_S, RL4_PR_S, RL5_PR_S] = ...
    Return_level_plot_Trivariate( ...
    sta_params_PR, PR, Years, best_fit_PR, ...
    label_PR, 0, 1, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

% Tile 2: Discharge (QR) - Stationary
[RL_QR_S, RL1_QR_S, RL2_QR_S, RL3_QR_S, RL4_QR_S, RL5_QR_S] = ...
    Return_level_plot_Trivariate( ...
    sta_params_QR, QR, Years, best_fit_QR, ...
    label_QR, 0, 2, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

% Tile 3: Total Water Level (TWL) - Stationary
[RL_TWL_S, RL1_TWL_S, RL2_TWL_S, RL3_TWL_S, RL4_TWL_S, RL5_TWL_S] = ...
    Return_level_plot_Trivariate( ...
    sta_params_TWL, TWL, Years, best_fit_TWL, ...
    label_TWL, 0, 3, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

%% =========================================================
% ROW 2: NON-STATIONARY RETURN LEVELS
% Tiles 4, 5, 6
% ==========================================================

% Tile 4: Precipitation (PR) - Non-Stationary
[RL_PR_NS, RL1_PR_NS, RL2_PR_NS, RL3_PR_NS, RL4_PR_NS, RL5_PR_NS] = ...
    Return_level_plot_Trivariate( ...
    params_PR, PR, Years, best_fit_PR, ...
    label_PR, 1, 4, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

% Tile 5: Discharge (QR) - Non-Stationary
[RL_QR_NS, RL1_QR_NS, RL2_QR_NS, RL3_QR_NS, RL4_QR_NS, RL5_QR_NS] = ...
    Return_level_plot_Trivariate( ...
    params_QR, QR, Years, best_fit_QR, ...
    label_QR, 1, 5, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

% Tile 6: Total Water Level (TWL) - Non-Stationary
[RL_TWL_NS, RL1_TWL_NS, RL2_TWL_NS, RL3_TWL_NS, RL4_TWL_NS, RL5_TWL_NS] = ...
    Return_level_plot_Trivariate( ...
    params_TWL, TWL, Years, best_fit_TWL, ...
    label_TWL, 1, 6, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)


%% Common legend for return periods
RP_COLORS = [...
    0.95 0.60 0.00;
    0.55 0.00 0.90;
    0.00 0.75 0.75;
    0.80 0.20 0.60;
    0.60 0.40 0.00;
    0.50 0.00 0.13];

hold on;

p_precip = plot(nan, nan, '-', ...
    'Color', [0.3, 0.6, 0.1], 'LineWidth', 1.5);

p_discharge = plot(nan, nan, '-', ...
    'Color', [0.2, 0.5, 0.9], 'LineWidth', 1.5);

p_sealevel = plot(nan, nan, '-', ...
    'Color', [0.9, 0.3, 0.3], 'LineWidth', 1.5);

% p_RP = gobjects(1,6);
% 
% for i = 1:6
%     p_RP(i) = plot(nan, nan, '-.', ...
%         'Color', RP_COLORS(i,:), ...
%         'LineWidth', 1.4);
% end
RP_ALL = [2 5 10 25 50 100];   % same order as RP_COLORS
p_RP = gobjects(1, numel(T_Uni));
RP_Legend = cell(1, numel(T_Uni));
for i = 1:numel(T_Uni)
    p_RP(i) = plot(nan, nan, '-.', ...
        'Color', RP_COLORS(RP_ALL == T_Uni(i),:), ...
        'LineWidth', 1.4);
    RP_Legend{i} = sprintf('%d-Year RP', T_Uni(i));
end

hold off;

%% Shared legend at the bottom
lgd = legend([p_RP, p_precip, p_discharge, p_sealevel], ...
    [RP_Legend, {label_PR, label_QR, label_TWL}], ...   % was {'2-Year RP', ..., '100-Year RP', label_PR, label_QR, label_TWL}
    'Orientation', 'horizontal', ...
    'NumColumns', 6, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10, ...
    'Box', 'off', ...
    'Interpreter', 'tex');

lgd.Layout.Tile = 'south';



fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 13_Effective_Time_Varying_RL',13)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 



end
%% Figure 14: Bivariate Joint Return Period Surface Plot
if Plot_Figures_Tri(14) || Plot_Figures_Tri(15)   % Figure 15 needs the outputs of Figure 14


figure('Name','Figure 14: Bivariate JRP Surface Plot','NumberTitle','off');

set(gcf,'Color','w','Units','centimeters', ...
    'Position',[14, 2,22,24]);

label_PR = char(string(AMS1{1,2}));
label_QR = char(string(AMS1{1,3}));
label_TWL = char(string(AMS1{1,4}));

label_PR = strrep(label_PR, 'm3/sec', 'm^3/s');
label_PR = strrep(label_PR, 'm3/s',   'm^3/s');

label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s',   'm^3/s');

label_TWL = strrep(label_TWL, 'm3/sec', 'm^3/s');
label_TWL = strrep(label_TWL, 'm3/s',   'm^3/s');


% tiledlayout(3,2)
tiledlayout(3, any(strcmp(JRP_Scenario,'OR')) + any(strcmp(JRP_Scenario,'AND')))   % one column per scenario

[RP_OR_PRQR,RP_AND_PRQR,F1_PRQR,F2_PRQR,st_RP_OR_PRQR,st_RP_AND_PRQR,st_F1_PRQR,st_F2_PRQR]=P_OR_AND_Trivariate(PR,QR,teta_PR_QR,sta_teta_PR_QR,params_PR,params_QR,sta_params_PR,sta_params_QR,Time,label_PR, label_QR,'(Years)', '(Years)',best_fit_PR,best_fit_QR,2,2,JRP_Scenario,CopulaType_PR_QR);   % JRP_Scenario (Window IV), copula type (Window V) added
[RP_OR_PRTWL,RP_AND_PRTWL,F1_PRTWL,F2_PRTWL,st_RP_OR_PRTWL,st_RP_AND_PRTWL,st_F1_PRTWL,st_F2_PRTWL]=P_OR_AND_Trivariate(PR,TWL,teta_PR_TWL,sta_teta_PR_TWL,params_PR,params_TWL,sta_params_PR,sta_params_TWL,Time,label_PR, label_TWL,'(Years)', '(Years)',best_fit_PR,best_fit_TWL,3,3,JRP_Scenario,CopulaType_PR_TWL);   % JRP_Scenario (Window IV), copula type (Window V) added
[RP_OR_QRTWL,RP_AND_QRTWL,F1_QRTWL,F2_QRTWL,st_RP_OR_QRTWL,st_RP_AND_QRTWL,st_F1_QRTWL,st_F2_QRTWL]=P_OR_AND_Trivariate(QR,TWL,teta_TWL_QR,sta_teta_TWL_QR,params_QR,params_TWL,sta_params_QR,sta_params_TWL,Time,label_QR, label_TWL,'(Years)', '(Years)',best_fit_QR,best_fit_TWL,1,1,JRP_Scenario,CopulaType_QR_TWL);   % JRP_Scenario (Window IV), copula type (Window V) added


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure_14_Bivariate JRP Surface Plot',14)); 
if Plot_Figures_Tri(14)
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
else
    close(gcf);
end

end
%% Figure 15: Bivariate Joint Return Period Contour Plot
if Plot_Figures_Tri(15)



figure('Name','Figure 15: Bivariate JRP Contour Plot','NumberTitle','off');

gca=figure(15);

% T = [2 5 10 25 50 100];   % now from Window IV

plot_bivariate_time_varying_RL_Trivariate( ...
    AMS1, PR, QR, TWL, T, ...
    st_RP_OR_PRTWL, RP_OR_PRTWL, ...
    st_RP_AND_PRTWL, RP_AND_PRTWL, ...
    st_F1_PRTWL, st_F2_PRTWL, F1_PRTWL, F2_PRTWL, ...
    st_RP_OR_PRQR, RP_OR_PRQR, ...
    st_RP_AND_PRQR, RP_AND_PRQR, ...
    st_F1_PRQR, st_F2_PRQR, F1_PRQR, F2_PRQR, ...
    st_RP_OR_QRTWL, RP_OR_QRTWL, ...
    st_RP_AND_QRTWL, RP_AND_QRTWL, ...
    st_F1_QRTWL, st_F2_QRTWL, F1_QRTWL, F2_QRTWL);


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure_15_Bivariate JRP Contour Plot',15)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
    % hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end
