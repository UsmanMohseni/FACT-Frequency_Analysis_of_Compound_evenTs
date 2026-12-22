
% clc   % FACTRun.m clears the workspace before Window I
% clear
% close all


%% Enter the location of data files (xlsx format pre-cleaned data)

% tic
% File_Path_AMS= "E:\Compound_Flooding\Data\Locations_all_data_series\1. Chennai_P_Q_SS.xlsx";
% File_path_Covariates="E:\Compound_Flooding\Data\Covariates";% folder path containing all covariate files
% fileLocation="E:\Compound_Flooding\Data\New_Result\Chennai"; % location of Folder to store the figures 
% finalsave="E:\Compound_Flooding\Data\New_Result\Chennai\NSMCFFA_CCF_Chennai_Final.mat"; % Location of folder to store the workspace
% Total_simulations= 2; % Total number of times DIC should be calculated for each model

% For EEMD_Covariate
tic
% File_Path_AMS= "E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_3_CDHE\Data\Banda\CDHE_Intensity_Duration_Banda.xlsx";
% File_path_Covariates="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_3_CDHE\Data\Banda\Covariates";% folder path containing all covariate files
fileLocation="D:\GUI_IIT ROORKEE project\v4\Application_1_CFPF\Results_GUI_Test"; % location of Folder to store the figures
finalsave="D:\GUI_IIT ROORKEE project\v4\Application_1_CFPF\Results_GUI_Test\EEMD_FACT_CFPF_Narmadapuram_GUI_Test.mat"; % Location of folder to store the workspace
folderPath = 'D:\GUI_IIT ROORKEE project\v4\Application_1_CFPF\Results_GUI_Test';
% Total_simulations= 20; % Total number of times DIC should be calculated for each model

% w01_data_input();   % Window I now opens from FACTRun.m (main.mlapp)

%% Loading all the data and constructing a master matrix

list_Covariates=dir(fullfile(File_path_Covariates,'*.xlsx'));
[~, ~, AMS1] = xlsread(File_Path_AMS);
AMS=cell2mat(AMS1(2:end,[1,2]));
PR=cell2mat(AMS1(2:end,[1,2]));
QR=cell2mat(AMS1(2:end,[1,3]));
% TWL=cell2mat(AMS1(2:end,[1,4]));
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
% common_data{3} = TWL(ismember(TWL(:, 1), common_years), 2); % Store AMS data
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

w02_marginal_analysis();
% %% Seperating all data
% Years=DATA(:,1);
% AMS=DATA(:,2);
% PR=DATA(:,2);
% QR=DATA(:,3);
% % TWL=DATA(:,4);
% Covariate = zscore(DATA(:,4:end-1)); % Standardizing the covariates
% Covariate1=(Covariate);
% 
% %% Initializing variables to store data of all the possible models
% % This section calculates the total possible models
% 
% % Get the number of variables
% numVariables = size(Covariate, 2);
% 
% % Initialize a cell array to store combinations
% allCombinations = cell(1, numVariables);
% 
% % Loop through each variable
% com=1;
% for variableIndex = 1:numVariables
%     % Generate all combinations for the current variable
%     combinations = nchoosek(1:numVariables, variableIndex);
% 
%     % Store the combinations in the cell array
%     allCombinations{variableIndex} = combinations;
% end
% 
% 
% 
% 
% PARA_FINAL_PR1(1:25005,1:15,1:63) = 0;
% 
% 
% PARA_FINAL_QR1(1:25005,1:15,1:63) = 0;
% 
% 
% % PARA_FINAL_TWL1(1:25005,1:15,1:63)= 0;
% 
% 
% %% Finding Best Distribution fit
% 
% % fit_PR=fitmethis2_Updated(PR);
% % best_fit_PR=fit_PR(1).name;
% % fit_QR=fitmethis2_Updated(QR);
% % best_fit_QR=fit_QR(1).name;
% % fit_TWL=fitmethis2_Updated(TWL);
% % best_fit_TWL=fit_TWL(1).name;
% 
% % PR
% fit_PR = fitmethis2_Updated_2_New1(PR);
% fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gamma')); % Exclude 
% % fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gp'));% Exclude
% % fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'lognormal'));% Exclude
% %  fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'weibull'));% Exclude
%  %fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gev'));% Exclude
% [~, idx_PR] = min([fit_PR.aic]);  
% best_fit_PR = fit_PR(idx_PR).name;
% 
% % QR
% fit_QR = fitmethis2_Updated_2_New1(QR);
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gamma')); % Exclude
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gp'));% Exclude
% % fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'lognormal'));% Exclude
%  fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'weibull'));% Exclude
% % fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gev'));% Exclude
% [~, idx_QR] = min([fit_QR.aic]);
% best_fit_QR = fit_QR(idx_QR).name;
% 
% 
% 
% 
% %% Simulations for DIC evaluation
% c = parcluster('local');
% parpool(c, c.NumWorkers);% For parallel computing. 
% disp('Simulations are running....')
% 
% parfor simulation=1:Total_simulations
% 
%         [DIC_PR1(:,simulation),~,PARA_FINAL_PR]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,PR,best_fit_PR);
%         PARA_FINAL_PR1=PARA_FINAL_PR1+PARA_FINAL_PR;
% 
% 
%         [DIC_QR1(:,simulation),~,PARA_FINAL_QR]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,QR,best_fit_QR);
%         PARA_FINAL_QR1=PARA_FINAL_QR1+PARA_FINAL_QR;
% 
%         Display=sprintf('Simulation %d done',simulation);
%         disp(Display)
%         disp('Simulations are running....')
% 
% end
% 
% 
% 
% % [~,DIC_PR2,~]= model_evaluator2(numVariables,allCombinations,Covariate1,AMS,best_fit_PR);
% 
% 
% PARA_FINAL_PR1=PARA_FINAL_PR1./Total_simulations;
% PARA_FINAL_QR1=PARA_FINAL_QR1./Total_simulations;
% 
% 
% 
% disp('Task Completed')
% 
% DIC_PR1_average=mean(DIC_PR1,2);
% DIC_QR1_average=mean(DIC_QR1,2);
% % Ending parallel Pool
% delete(gcp('nocreate'));  % Shut down the parallel pool
% 
% 
% %%
% 
% n = size(Covariate1,2)
% 
% combinations = {};  % Initialize empty cell array
% index = 1;
% 
% for k = 1:n
%     combs = nchoosek(1:n, k); % Get all combinations of k elements
%     for i = 1:size(combs, 1)
%         combinations{index} = combs(i, :); % Store each combination in a cell
%         index = index + 1;
%     end
% end
% 
% 
% 
% 
% %% Best Covariates 
% 
% % [BM_PR_DIC, BM_PR_index]=(min(DIC_PR1_average));
% % 
% % 
% % [BM_QR_DIC, BM_QR_index]=(min(DIC_QR1_average));
% % 
% % [BM_TWL_DIC, BM_TWL_index]=(min(DIC_TWL1_average));
% % 
% % 
% % Best_Covariate_PR=cell2mat(combinations(BM_PR_index));
% % Best_Model_PR=BM_PR_index;
% % 
% % Best_Covariate_QR=cell2mat(combinations(BM_QR_index));
% % Best_Model_QR = BM_QR_index;
% % 
% % Best_Covariate_TWL = cell2mat(combinations(BM_TWL_index));
% % Best_Model_TWL=BM_TWL_index;
% 
% % Best Model for Precipitation 
% 
% DIC_PR = DIC_PR1_average(:);
% n = numel(DIC_PR);
% Model = (1:n)';
% 
% % Automatically compute number of covariates
% NumCov = cellfun(@length, combinations(:));
% 
% T_PR = table(Model, DIC_PR, NumCov, ...
%     'VariableNames', {'Model', 'DIC_PR','NumCov'});
% 
% if n == 1
%     T_PR.Diff = 0;
% else
%     % Compute ΔDIC
%     minDIC = min(T_PR.DIC_PR);
%     T_PR.Diff = T_PR.DIC_PR - minDIC;
% 
%     % Acceptable models
%     T_PR = T_PR(T_PR.Diff <= 2, :);
% 
%     % --- TRUE PARSIMONY RULE ---
% 
%     % Step 1: minimum number of covariates
%     min_cov = min(T_PR.NumCov);
% 
%     % Step 2: simplest models
%     simple_models = T_PR(T_PR.NumCov == min_cov, :);
% 
%     % Step 3: minimum DIC among simplest
%     [~, idx] = min(simple_models.DIC_PR);
%     Best_Model_PR = simple_models.Model(idx);
% 
%     % Optional sorting
%     T_PR = sortrows(T_PR, {'NumCov','Diff'});
% end
% 
% fprintf('Best parsimonious model (PR) = %d\n', Best_Model_PR);
% 
writetable(T_PR, 'Chennai_Best_model.xlsx', 'Sheet', 'PR');
% 
% Best_Covariate_PR = combinations{Best_Model_PR};
% 
% 
% % Best Model for River Discharge
% 
% DIC_Q = DIC_QR1_average(:);
% 
% n = numel(DIC_Q);
% Model = (1:n)';
% 
% % Automatically compute number of covariates
% NumCov = cellfun(@length, combinations(:));
% 
% T_Q = table(Model, DIC_Q, NumCov, ...
%     'VariableNames', {'Model', 'DIC_Q','NumCov'});
% 
% if n == 1
%     T_Q.Diff = 0;
% 
% else
%     % Compute ΔDIC
%     minDIC = min(T_Q.DIC_Q);
%     T_Q.Diff = T_Q.DIC_Q - minDIC;
% 
%     % Acceptable models
%     T_Q = T_Q(T_Q.Diff <= 2, :);
% 
%     % --- TRUE PARSIMONY RULE ---
% 
%     % Step 1: find minimum number of covariates among acceptable models
%     min_cov = min(T_Q.NumCov);
% 
%     % Step 2: select only those simplest models
%     simple_models = T_Q(T_Q.NumCov == min_cov, :);
% 
%     % Step 3: among them → choose minimum DIC
%     [~, idx] = min(simple_models.DIC_Q);
%     Best_Model_QR = simple_models.Model(idx);
% 
%     % Optional sorting for display
%     T_Q = sortrows(T_Q, {'NumCov','Diff'});
% end
% 
% fprintf('Best parsimonious model (QR) = %d\n', Best_Model_QR);
% 
writetable(T_Q, 'Chennai_Best_model.xlsx', 'Sheet', 'QR');
% 
% Best_Covariate_QR = combinations{Best_Model_QR};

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




%% Seperating all data

Years=DATA(:,1);
PR=DATA(:,2);
QR=DATA(:,3);
Covariate=DATA(:,4:end-1);
Range=DATA(:,1);
if ~isnan(Change_point), Change_point = find(Years==Change_point); end

%% Standardizing the DATA

[o w]=size(DATA);
DATA_Standardized(1:o,1:w)=NaN;
DATA_Standardized(:,[1,end])=DATA(:,[1,end]);

mean_PR=mean(DATA(:,2));
sd_PR=sqrt(var(DATA(:,2)));

mean_QR=mean(DATA(:,3));
sd_QR=sqrt(var(DATA(:,3)));

DATA_Standardized(:,2)=(DATA(:,2)-mean_PR)./sd_PR;
DATA_Standardized(:,3)=(DATA(:,3)-mean_QR)./sd_QR;


for i=4:w-1
    avg=mean(DATA(:,i));
    SD=sqrt(var(DATA(:,i)));
     DATA_Standardized(:,i)=(DATA(:,i)-avg)./SD;%
end

%% Seperating all data

Years=DATA_Standardized(:,1);
% PR=DATA_Standardized(:,2);
% QR=DATA_Standardized(:,3);
Covariate=DATA_Standardized(:,4:end-1);
Range=DATA_Standardized(:,1);

%% Variables parameter series

% [int1_var,Model_type1,int1_MW_par,Z_PR]=initial_var_Updated(PR,Covariate(:,Best_Covariate_PR),best_fit_PR,MW);
% [int2_var,Model_type2,int2_MW_par,Z_QR]=initial_var_Updated(QR,Covariate(:,Best_Covariate_QR),best_fit_QR,MW);


int1_var=Variable_parameters1_Updated(int1_var,Model_type1,Change_point,PR,int1_MW_par,Covariate(:,Best_Covariate_PR),best_fit_PR);
int2_var=Variable_parameters1_Updated(int2_var,Model_type2,Change_point,QR,int2_MW_par,Covariate(:,Best_Covariate_QR),best_fit_QR);

%% Univaraite parameters obtained after 100 evalutions

para_PR=PARA_FINAL_PR1(:,:,Best_Model_PR);
para_QR=PARA_FINAL_QR1(:,:,Best_Model_QR);


count_PR= size(int1_var,1)*size(int1_var,2)- sum(isnan(int1_var), 'all');
count_QR= size(int2_var,1)*size(int2_var,2)- sum(isnan(int2_var), 'all');


para_PR=para_PR(:,1:count_PR);
para_QR=para_QR(:,1:count_QR);


%% Univariate Nonstationary Marginals for Flood Characterstics

[PDF_PR, CDF_PR,para_PR,params_PR]=marginal_calculator_Updated(PR,para_PR,Model_type1,int1_var,Covariate(:,Best_Covariate_PR),best_fit_PR);
[PDF_QR, CDF_QR,para_QR,params_QR]=marginal_calculator_Updated(QR,para_QR,Model_type2,int2_var,Covariate(:,Best_Covariate_QR),best_fit_QR);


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


sta_Model_type1(:,1)={'Stationary'};
sta_Model_type2(:,1)={'Stationary'};


sta_int1_var=Variable_parameters1_Updated(sta_int1_var,sta_Model_type1,Change_point,PR,sta_int1_MW_par,Covariate(:,Best_Covariate_PR),best_fit_PR);
sta_int2_var=Variable_parameters1_Updated(sta_int2_var,sta_Model_type2,Change_point,QR,sta_int2_MW_par,Covariate(:,Best_Covariate_QR),best_fit_QR);
% sta_int3_var=Variable_parameters1_Updated(sta_int3_var,sta_Model_type3,Change_point,TWL,sta_int3_MW_par,Covariate(:,Best_Covariate_TWL),best_fit_TWL);

[sta_para_PR,sta_Rhat_PR,sta_accrate_PR,sta_mix_PR]= demc_all_Updated(sta_Model_type1,sta_int1_var,PR,evl,bur,sts,cha,Covariate(:,1),NaN,best_fit_PR,Prior_PR) ;
while max(sta_Rhat_PR)>1.1||any(isnan(sta_Rhat_PR))%||accrate_PR<0.3
    [sta_para_PR,sta_Rhat_PR,sta_accrate_PR,sta_mix_PR]= demc_all_Updated(sta_Model_type1,sta_int1_var,PR,evl,bur,sts,cha,Covariate(:,1),NaN,best_fit_PR,Prior_PR) ;
 end

[sta_para_QR,sta_Rhat_QR,sta_accrate_QR,sta_mix_QR]= demc_all_Updated(sta_Model_type2,sta_int2_var,QR,evl,bur,sts,cha,Covariate(:,Best_Covariate_QR),NaN,best_fit_QR,Prior_QR) ;
while max(sta_Rhat_QR)>1.1||any(isnan(sta_Rhat_QR))%||accrate_PR<0.3
[sta_para_QR,sta_Rhat_QR,sta_accrate_QR,sta_mix_QR]= demc_all_Updated(sta_Model_type2,sta_int2_var,QR,evl,bur,sts,cha,Covariate(:,Best_Covariate_QR),NaN,best_fit_QR,Prior_QR) ;
end



%% Univariate Marginals for Flood Characterstics FOR STATIONARY CONDITION

[sta_PDF_PR, sta_CDF_PR,~,sta_params_PR]=marginal_calculator_without_log_Updated(PR,sta_para_PR,sta_Model_type1,sta_int1_var,Covariate(:,1),best_fit_PR);
[sta_PDF_QR, sta_CDF_QR,~,sta_params_QR]=marginal_calculator_without_log_Updated(QR,sta_para_QR,sta_Model_type2,sta_int2_var,Covariate(:,1),best_fit_QR);



%% Beginning of Bivariate P-Q Analysis

%% Window V: copula selection (copula TSW, Mann-Kendall, best covariate)
w05_copula_selection();

% moved to w05_copula_selection.mlapp (Window V)
% % Copula parameter series
% QR_copula_MW_par = copula_Par_series_TSW1([PR QR],MW);
% 
% copula_MW_par = QR_copula_MW_par;
% 
% % Test for trend in the copula parameter
% [Z_copula(1,1), Z_copula(1,2), Z_copula(1,3)] = ...
%     M_K_test(copula_MW_par);
% 
% if Z_copula(1,3) == 0
%     copula_Model_type = {'Stationary','-'};
% else
%     copula_Model_type = {'Non-Stationary Trend','-'};
% end

% Initialize copula parameters
if strcmp(copula_Model_type{1,1},'Non-Stationary Trend')
    q = 1;
    copula_int_var = NaN(q+1,2);
else
    copula_int_var = NaN(2,2);
end

% %% P-Q pair and covariate combinations
% 
% Covariates = DATA_Standardized(:,4:end-1);
% numCov = size(Covariates,2);
% 
% Pairs = {'PR-QR'};
% VarPairs = {[PR, QR]};
% CopulaType = 'Frank';
% 
% Results = [];
% 
% CovCombos = {};
% for k = 1:numCov
%     combo_k = nchoosek(1:numCov,k);
%     for i = 1:size(combo_k,1)
%         CovCombos{end+1} = combo_k(i,:);
%     end
% end
% 
% numComb = numel(CovCombos);
% 
% %% Evaluate P-Q models
% 
% for p = 1
%     ModelType = copula_Model_type{1,1};
% 
%     var1 = VarPairs{p}(:,1);
%     var2 = VarPairs{p}(:,2);
% 
%     for c = 1:numComb
%         covIdx = CovCombos{c};
%         Cov = Covariates(:,covIdx);
% 
%         [logL, theta] = log_likelihood_copula_CV( ...
%             var1,var2,Cov,CopulaType,ModelType);
% 
%         lppd = sum(log(mean(exp(logL),2)));
%         p_waic = sum(var(logL,[],2));
%         WAIC = -2*(lppd-p_waic);
% 
%         D_bar = -2*mean(sum(logL,2));
%         D_hat = -2*sum(mean(logL,1));
%         pD = D_bar-D_hat;
%         DIC = D_bar+pD;
% 
%         numCovInCombo = length(covIdx);
% 
%         Results = [Results; ...
%             {Pairs{p},ModelType,mat2str(covIdx), ...
%             numCovInCombo,WAIC,DIC}];
%     end
% end
% 
% %% Results table
% 
% Results = cell2table(Results,'VariableNames', ...
%     {'Pair','ModelType','CovariateCombo','NumCov','WAIC','DIC'});
% 
% disp(Results);
% 
% %% Select best covariate combination
% 
% [~,bestIdx] = min(Results.WAIC);
% bestWAIC = Results.WAIC(bestIdx);
% 
% selectedCombo = Results.CovariateCombo{bestIdx};
% 
% for covCount = 1:max(Results.NumCov)
%     idx = find(Results.NumCov == covCount);
% 
%     if isempty(idx)
%         continue;
%     end
% 
%     [minWAIC,sIdx] = min(Results.WAIC(idx));
% 
%     if minWAIC <= bestWAIC+1
%         selectedCombo = Results.CovariateCombo{idx(sIdx)};
%         break;
%     end
% end
% 
% BestCov_PR_QR = str2num(selectedCombo);
% 
% fprintf('Best P-Q covariates: %s\n',selectedCombo);


 [copula_int_var(1:2, 1:2)] = variable_parameters_copula1( ...
    copula_int_var(1:2, 1:2), ...      
    copula_Model_type(1,:), ...
    Change_point, PR, QR, ...
    copula_MW_par(1,:), ...
   DATA_Standardized(:,BestCov_PR_QR+(4)), ...                 % single covariate
   CopulaType ...                                              % CopulaType added (Window V)
);


%% Window VI: copula priors and copula MCMC settings
w06_copula_prior_mcmc();

% cha=5;
% evl=15000;
% bur=10000;
% cha = Run_Settings_Matrix{4,1};
cha = Copula_Run_Settings_Matrix{1,1};
% evl = Run_Settings_Matrix{5,1};
evl = Copula_Run_Settings_Matrix{2,1};
% bur = Run_Settings_Matrix{6,1};
bur = Copula_Run_Settings_Matrix{3,1};
sts=1;

[copula_para_PR_QR,copula_Rhat_PR_QR,copula_accrate_PR_QR,copula_mix_PR_QR]=copula_demc_final(copula_Model_type{1,1},copula_int_var(1:2,1:2),PDF_PR,PDF_QR,CDF_PR,CDF_QR,cha,evl,sts,bur,DATA_Standardized(:,BestCov_PR_QR+(4)), CopulaType, Copula_Prior_Matrix{1}, Copula_Prior_Matrix{2}, Copula_Prior_Matrix{3});   % CopulaType (Window V), prior (Window VI) added
teta_PR_QR=copula_parameters_NS(copula_Model_type(1,1),copula_para_PR_QR, DATA_Standardized(:,BestCov_PR_QR+(4)));


%% Copula Parameter Series: PR-QR Only

QR_copula_MW_par = copula_Par_series_TSW1([PR QR], MW, CopulaType);   % CopulaType added (Window V)

% Stationary copula model for PR-QR
sta_copula_MW_par = QR_copula_MW_par;

sta_copula_Model_type = {'Stationary','-'};

% Initialize copula parameters (2 parameters for PR-QR)
sta_copula_int_var = NaN(2,2);


%% Copula for Stationary Marginals

% Estimate prior parameters for precipitation and discharge
[sta_PR_k, sta_PR_sigma, sta_PR_mu] = ...
    coupula_prior_estimator1( ...
    Covariate(:,Best_Covariate_PR), PR, ...
    sta_Model_type1, sta_para_PR, 5, best_fit_PR);

[sta_QR_k, sta_QR_sigma, sta_QR_mu] = ...
    coupula_prior_estimator1( ...
    Covariate(:,Best_Covariate_QR), QR, ...
    sta_Model_type2, sta_para_QR, 5, best_fit_QR);


% Initialize stationary copula parameters for PR-QR
sta_copula_int_var(:,1:2) = variable_parameters_copula( ...
    sta_copula_int_var(:,1:2), ...
    sta_copula_Model_type(1,:), ...
    Change_point, PR, QR, ...
    sta_copula_MW_par(1,:), ...
    Covariate(:,Best_Covariate_PR), CopulaType);   % CopulaType added (Window V)


%% MCMC Settings

% cha = 5;
% evl = 15000;
% bur = 10000;
% cha = Run_Settings_Matrix{4,1};
cha = Copula_Run_Settings_Matrix{1,1};
% evl = Run_Settings_Matrix{5,1};
evl = Copula_Run_Settings_Matrix{2,1};
% bur = Run_Settings_Matrix{6,1};
bur = Copula_Run_Settings_Matrix{3,1};
sts = 1;


%% Stationary PR-QR Copula Estimation

[sta_copula_para_PR_QR, ...
 sta_copula_Rhat_PR_QR, ...
 sta_copula_accrate_PR_QR, ...
 sta_copula_mix_PR_QR] = copula_demc_final( ...
    sta_copula_Model_type{1,1}, ...
    sta_copula_int_var(:,1:2), ...
    sta_PDF_PR, sta_PDF_QR, ...
    sta_CDF_PR, sta_CDF_QR, ...
    cha, evl, sts, bur, ...
    Covariate(:,Best_Covariate_PR), ...
    CopulaType, Copula_Prior_Matrix{1}, Copula_Prior_Matrix{2}, Copula_Prior_Matrix{3});   % CopulaType (Window V), prior (Window VI) added


%% Stationary PR-QR Copula Parameters

sta_teta_PR_QR = copula_parameters_NS( ...
    sta_copula_Model_type(1,1), ...
    sta_copula_para_PR_QR, ...
    Covariate(:,Best_Covariate_PR));



%% Nonstationary P-Q CDF

for i = 1:size(CDF_PR,1)
    NS_PR_QR_CDF(i,1) = copulacdf( ...
        CopulaType, ...   % was 'Frank' (copula chosen in Window V)
        [CDF_PR(i,1), CDF_QR(i,1)], ...
        median(teta_PR_QR(:,i)));
end

%% Stationary P-Q CDF

for i = 1:size(sta_CDF_PR,1)
    S_PR_QR_CDF(i,1) = copulacdf( ...
        CopulaType, ...   % was 'Frank' (copula chosen in Window V)
        [sta_CDF_PR(i,1), sta_CDF_QR(i,1)], ...
        median(sta_teta_PR_QR(:,i)));
end



%% Preparing Excel for Bivariate PR-QR JRP

% Return periods of interest
% T = [2 5 10 25 50 100];

%% Window IV: return periods (univariate and bivariate) and OR / AND scenario
w07_return_periods();



[RP_OR_PRQR, RP_AND_PRQR, RP_OR_st_PRQR, RP_AND_st_PRQR, ...
 RL_var1_PR, RL_var2_QR, RL_var1_st_PR, RL_var2_st_QR] = ...
    BivariateJointRP1(PR, QR, teta_PR_QR, sta_teta_PR_QR, ...
    params_PR, params_QR, sta_params_PR, sta_params_QR, ...
    Time, best_fit_PR, best_fit_QR, T, CopulaType);   % CopulaType added (Window V)


% filename = "Banda_JRP_Final.xlsx";
filename = "Handia_JRP_Final.xlsx";

% foldername = "E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_3_CDHE\Results";

%% Window XI: plot and save options
w08_plot_save_options();

%% Bivaraite RP corresponding univariate return level


if Save_Excel
SaveJointReturnPeriodsToExcel_PerReturnPeriod_Bivariate( ...
    foldername, filename, T, ...
    RL_var1_PR, RL_var2_QR, ...
    RL_var1_st_PR, RL_var2_st_QR, ...
    RP_OR_PRQR, RP_OR_st_PRQR, ...
    RP_AND_PRQR, RP_AND_st_PRQR, JRP_Scenario);   % JRP_Scenario added (OR / AND from Window IV)

disp(['Results saved to ', fullfile(foldername, filename)]);
end

%% Saving all results  

% Ending parallel Pool
delete(gcp('nocreate'));  % Shut down the parallel pool
toc

% Output MAT-file path
% finalsave = "E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_3_CDHE\Results\EEMD_FACT_CDHE_Banda.mat";

% Create output folder if it does not exist
if Save_Workspace
saveFolder = fileparts(finalsave);
if ~exist(saveFolder, 'dir')
    mkdir(saveFolder);
end

% Save all workspace variables
save(finalsave, '-v7.3');

fprintf('Workspace successfully saved to:\n%s\n', finalsave);
end

%% Beginning of Plotting for Bivariate 

%% Figure 1: Time Series of Precipitation and Discharge
if Plot_Figures(1)

% Create figure and store its handle
% fig = figure('Name', 'Time Series Plot', ...
fig = figure('Name', 'Figure 1: Time Series Plot', ...
             'NumberTitle', 'off');

set(fig, 'Color', 'w', 'Units', 'centimeters', ...
    'Position', [13, 3, 18.75, 12]);

% Sort data by year
DATA = sortrows(DATA, 1);
DataRange = DATA(:, 1);

% Colors: Precipitation and River Discharge
colors = [
    0.3, 0.6, 0.1
    0.1, 0.4, 0.8
];

lineWidth = 2;
gridColor = [0.9, 0.9, 0.9];
markerStyle = 'o';
markerSize = 5;

set(groot, 'DefaultAxesFontName', 'Times New Roman');
set(groot, 'DefaultTextFontName', 'Times New Roman');

% Precipitation
ax1 = subplot(2, 1, 1, 'Parent', fig);

plot(ax1, DataRange, DATA(:, 2), ...
    'Color', colors(1, :), ...
    'LineWidth', lineWidth, ...
    'Marker', markerStyle, ...
    'MarkerFaceColor', colors(1, :), ...
    'MarkerSize', markerSize);

xlim(ax1, [min(DataRange), max(DataRange)]);
xlabel(ax1, 'Years', 'FontWeight', 'bold', 'FontSize', 12);
ylabel(ax1, AMS1{1,2}, ...
    'FontWeight', 'bold', 'FontSize', 12);
grid(ax1, 'on');
set(ax1, 'GridColor', gridColor, 'FontSize', 10);

% River discharge
ax2 = subplot(2, 1, 2, 'Parent', fig);

plot(ax2, DataRange, DATA(:, 3), ...
    'Color', colors(2, :), ...
    'LineWidth', lineWidth, ...
    'Marker', markerStyle, ...
    'MarkerFaceColor', colors(2, :), ...
    'MarkerSize', markerSize);

xlim(ax2, [min(DataRange), max(DataRange)]);
xlabel(ax2, 'Years', 'FontWeight', 'bold', 'FontSize', 12);

% River discharge
label_Q = strrep(AMS1{1,3}, 'm3/sec', 'm^3/s');

ylabel(ax2, label_Q, ...
    'Interpreter', 'tex', ...
    'FontWeight', 'bold', 'FontSize', 12);


grid(ax2, 'on');
set(ax2, 'GridColor', gridColor, 'FontSize', 10);

% Create folder if it does not exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end


%Save the figure in the specified folder
% print(fullfile(folderPath, 'Figure_1'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_1_Time Series Plot'), '-dpng', '-r600');
% print(fullfile(folderPath, 'Figure_1'), '-dtiff', '-r600');
print(fullfile(folderPath, 'Figure_1_Time Series Plot'), '-dtiff', '-r600');
% savefig(fullfile(folderPath, 'Figure_1'));
savefig(fullfile(folderPath, 'Figure_1_Time Series Plot'));
% hgexport(gcf, fullfile(folderPath, 'Figure_1_Time Series Plot.eps'));
end



%% Figure 2: Precipitation vs River Discharge

if Plot_Figures(2)

figure('Name','Scatter Plot','NumberTitle','off');
set(gcf,'Color','w','Units','centimeters', ...
    'Position',[13,5,14.81,11.11]);

scatterhist(DATA(:,2),DATA(:,3), ...
    'NBins',20,'Marker','.','MarkerSize',25, ...
    'Color',[0.2,0.6,0.8]);

% Axis labels
label_PR = AMS1{1,2};

label_QR = AMS1{1,3};
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

xlabel(label_PR, ...
    'Interpreter','tex', ...
    'FontSize',12,'FontWeight','bold');

ylabel(label_QR, ...
    'Interpreter','tex', ...
    'FontSize',12,'FontWeight','bold');

grid on;
box on;


%Save the figure in the specified folder
print(fullfile(folderPath, 'Figure_2'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_2'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Figure_2'));
% hgexport(gcf, fullfile(folderPath, 'Figure_2.eps'));
end


%% Figure 3: Marginal Parameter Trends: P and Q

if Plot_Figures(3)

int_MW_par = NaN( ...
    max(size(int1_MW_par,1),size(int2_MW_par,1)), ...
    size(int1_MW_par,2),2);

int_MW_par(1:size(int1_MW_par,1),:,1) = int1_MW_par;
int_MW_par(1:size(int2_MW_par,1),:,2) = int2_MW_par;

% figure('Name','Marginal Parameter Trends', ...
figure('Name','Figure 3: Trend_in_Marginal_Parameter', ...
    'NumberTitle','off');

Marginal_Parameter_Trend_Plot_Bivariate( ...
    AMS1,int_MW_par,{best_fit_PR,best_fit_QR},Years,MW,3);


% Create folder if it does not exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end


%Save the figure in the specified folder
% print(fullfile(folderPath, 'Figure_3'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_3_Trend_in_Marginal_Parameter'), '-dpng', '-r600');
% print(fullfile(folderPath, 'Figure_3'), '-dtiff', '-r600');
print(fullfile(folderPath, 'Figure_3_Trend_in_Marginal_Parameter'), '-dtiff', '-r600');
% savefig(fullfile(folderPath, 'Figure_3'));
savefig(fullfile(folderPath, 'Figure_3_Trend_in_Marginal_Parameter'));
% hgexport(gcf, fullfile(folderPath, 'Figure_3_Trend_in_Marginal_Parameter.eps'));
end



%% Copula Parameter Trend: P-Q

if Plot_Figures(4)

% figure('Name','Copula Parameter Trend', ...
figure('Name','Figure 4: Trend_in_Copula_Parameter', ...
    'NumberTitle','off');

Copula_Parameter_Trend_Plot_Bivariate( ...
    QR_copula_MW_par,Years,MW,4);


% Create folder if it does not exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end


%Save the figure in the specified folder
% print(fullfile(folderPath, 'Figure_4'), '-dpng', '-r600');
print(fullfile(folderPath, 'Figure_4_Trend_in_Copula_Parameter'), '-dpng', '-r600');
% print(fullfile(folderPath, 'Figure_4'), '-dtiff', '-r600');
print(fullfile(folderPath, 'Figure_4_Trend_in_Copula_Parameter'), '-dtiff', '-r600');
% savefig(fullfile(folderPath, 'Figure_4'));
savefig(fullfile(folderPath, 'Figure_4_Trend_in_Copula_Parameter'));
% hgexport(gcf, fullfile(folderPath, 'Figure_4_Trend_in_Copula_Parameter.eps'));
end



%% Figure 5-8: Univariate Stationary & Non-Stationary Return Period Vs Return Level Plots

% Stationary Univariate RL Variable 1 
if Plot_Figures(5)

% figure('Name', sprintf('Figure 5: Stationary_Univariate_RL_%s', ...
figure('Name', sprintf('Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,2}))), ...
    'Visible', 'off');

Stationary_Univariate_Variable_1_RP_RL_plot( ...
    sta_params_PR, best_fit_PR, Time, ...
    sprintf('Return Level [%s]', char(string(AMS1{1,2}))), 5);

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 5_S_RP_RL_plot_univariate',5)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end

 % Non-Stationary Univariate RL Variable 1 
if Plot_Figures(6)

% figure('Name', sprintf('Figure 6: Non-stationary_Univariate_RL_%s', ...
figure('Name', sprintf('Non-stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,2}))), ...
    'Visible', 'off');

 Non_Stationary_Univariate_Variable_1_RP_RL_plot( ...
    params_PR,best_fit_PR,Time, ...
    sprintf('Return Level [%s]', char(string(AMS1{1,2}))), 6);


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 6_NS_RP_RL_plot_univariate',6)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta');  
end


% Stationary Univariate RL Variable 2 
if Plot_Figures(7)

% label with superscript 3

label_QR = char(string(AMS1{1,3}));
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

% figure('Name', sprintf('Figure 7: Stationary_Univariate_RL_%s', ...
figure('Name', sprintf('Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,3}))), ...
    'Visible', 'off');

Stationary_Univariate_Variable_2_RP_RL_plot( ...
    sta_params_QR, best_fit_QR, Time, ...
    sprintf('Return Level [%s]', label_QR), 7);

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 7_S_RP_RL_plot_univariate',7)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end


% Non-Stationary Univariate RL Variable 2 
if Plot_Figures(8)

label_QR = char(string(AMS1{1,3}));
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

% figure('Name', sprintf('Figure 8: Non-Stationary_Univariate_RL_%s', ...
figure('Name', sprintf('Non-Stationary_Univariate_RL_%s', ...
    char(string(AMS1{1,3}))), ...
    'Visible', 'off');

Non_Stationary_Univariate_Variable_2_RP_RL_plot( ...
    params_QR,best_fit_QR,Time, ...
    sprintf('Return Level [%s]', label_QR), 8);


fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 8_NS_RP_RL_plot_univariate',8)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta');  
end

 
% % Sea Level
% 
% figure('Name','Figure 11: Stationary_Univariate_RL_SL','NumberTitle','off');
% 
% Stationary_Univariate_TWL_RP_RL_plot(sta_params_TWL,best_fit_TWL,Time,'Return Level (Sea Level mm)',11)
% 
% fullPath = fullfile(fileLocation, sprintf('%s_%d', 'S_RP_RL_plot_univariate',11)); 
%     % Save in PNG format (high resolution)
%     print(fullPath, '-dpng', '-r600');
%     % Save in TIFF format
%     print(fullPath, '-dtiff', '-r600'); 
%     % Save in FIG format (MATLAB figure)
%     savefig(fullPath); 
%     % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
%     % Save in EMF format (for compatibility with MS Office)
%     print(fullPath, '-dmeta'); 
% 
% 
% figure('Name','Figure 12: Non-Stationary_Univariate_RL_SL','NumberTitle','off');
% 
% Non_Stationary_Univariate_TWL_RP_RL_plot(params_TWL,best_fit_TWL,Time,'Return Level (Sea Level mm)',12)
% 
%  fullPath = fullfile(fileLocation, sprintf('%s_%d', 'NS_RP_RL_plot_univariate',12)); 
%     % Save in PNG format (high resolution)
%     print(fullPath, '-dpng', '-r600');
%     % Save in TIFF format
%     print(fullPath, '-dtiff', '-r600'); 
%     % Save in FIG format (MATLAB figure)
%     savefig(fullPath); 
%     % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
%     % Save in EMF format (for compatibility with MS Office)
%     print(fullPath, '-dmeta');  
%  




%% Figure 9:  Time Varying Effective Return Level Plot Univariate

if Plot_Figures(9)

figure('Name','Figure 9: Time Varying Effective Return Level','NumberTitle','off');

gca=figure(9);
set(gcf, 'Units', 'centimeters', 'Position', [14, 3.5, 20, 16]);

tiledlayout(2,2,"TileSpacing","compact","Padding","compact")

% Prepare precipitation label
label_PR = char(string(AMS1{1,2}));

% Prepare discharge label with superscript 3
label_QR = char(string(AMS1{1,3}));
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

% Precipitation (green)
[sta_PR_RL, sta_PR_RL1, sta_PR_RL2, sta_PR_RL3, sta_PR_RL4, sta_PR_RL5] = ...
    Return_level_plot_Bivariate(sta_params_PR, PR, Years, best_fit_PR, ...
    label_PR, 0, 2, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

[PR_RL, PR_RL1, PR_RL2, PR_RL3, PR_RL4, PR_RL5] = ...
    Return_level_plot_Bivariate(params_PR, PR, Years, best_fit_PR, ...
    label_PR, 1, 1, 0, 0, 1, T_Uni);   % T_Uni added (univariate return periods from Window IV)

% Discharge (blue)
[sta_QR_RL, sta_QR_RL1, sta_QR_RL2, sta_QR_RL3, sta_QR_RL4, sta_QR_RL5] = ...
    Return_level_plot_Bivariate(sta_params_QR, QR, Years, best_fit_QR, ...
    label_QR, 0, 4, 0, 0, 0, T_Uni);   % T_Uni added (univariate return periods from Window IV)

[QR_RL, QR_RL1, QR_RL2, QR_RL3, QR_RL4, QR_RL5] = ...
    Return_level_plot_Bivariate(params_QR, QR, Years, best_fit_QR, ...
    label_QR, 1, 3, 0, 0, 1, T_Uni);   % T_Uni added (univariate return periods from Window IV)


% % Sea Level (red)
% [sta_TWL_RL, sta_TWL_RL1, sta_TWL_RL2,sta_TWL_RL3, sta_TWL_RL4, sta_TWL_RL5] = Return_level_plot_Bivariate(sta_params_TWL, TWL, Years, best_fit_TWL, "Sea Level (mm)", 0, 6, 0, 1, 1);
% [TWL_RL, TWL_RL1, TWL_RL2,TWL_RL3, TWL_RL4, TWL_RL5] = Return_level_plot_Bivariate(params_TWL, TWL, Years, best_fit_TWL, "Sea Level (mm)", 1, 5, 1, 1, 1);


p_precip    = plot(nan, nan, '-', 'Color', [0.3, 0.6, 0.1], 'LineWidth', 1.5);  % Green
p_discharge = plot(nan, nan, '-', 'Color', [0.2, 0.5, 0.9], 'LineWidth', 1.5);  % Blue
% p_sealevel  = plot(nan, nan, '-', 'Color', [0.9, 0.3, 0.3], 'LineWidth', 1.5);  % Red


% RP_COLORS = [...
%     0.93 0.69 0.13;  % Yellow - 2-year
%     0.30 0.60 0.10;  % Green  - 5-year
%     0.10 0.40 0.80;  % Blue   - 10-year
%     0.49 0.18 0.56;  % Purple - 25-year
%     0.30 0.75 0.93;  % Cyan   - 50-year
%     0.90 0.30 0.30]; % Red    - 100-year

RP_COLORS = [...
    0.95 0.60 0.00;  % Orange - 2-year
    0.55 0.00 0.90;  % Purple - 5-year
    0.00 0.75 0.75;  % Teal   - 10-year
    0.80 0.20 0.60;  % Magenta - 25-year
    0.60 0.40 0.00;  % Brown  - 50-year
    0.50 0.00 0.13]; % Black  - 100-year

% for i = 1:6
%     p_RP(i) = plot(nan, nan, '-.', 'Color', RP_COLORS(i,:), 'LineWidth', 1.4);
% end
RP_ALL = [2 5 10 25 50 100];   % same order as RP_COLORS
p_RP = gobjects(1, numel(T_Uni));
RP_Legend = cell(1, numel(T_Uni));
for i = 1:numel(T_Uni)
    p_RP(i) = plot(nan, nan, '-.', 'Color', RP_COLORS(RP_ALL == T_Uni(i),:), 'LineWidth', 1.4);
    RP_Legend{i} = sprintf('%d-Year RP', T_Uni(i));
end

% Format discharge label with superscript 3
label_QR = char(string(AMS1{1,3}));
label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s', 'm^3/s');

label_PR = char(string(AMS1{1,2}));

lgd = legend([p_RP, p_precip, p_discharge], ...
    [RP_Legend, {label_PR, label_QR}], ...   % was {'2-Year RP', ..., '100-Year RP', label_PR, label_QR}
    'Orientation', 'horizontal', ...
    'NumColumns', 4, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10, ...
    'Box', 'off', ...
    'Interpreter', 'tex');

lgd.Layout.Tile = 'south';




fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure 9_Time_Varying_RL',9)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end



%% Figure 10: Bivariate P-Q Return Period
if Plot_Figures(10) || Plot_Figures(11)   % Figure 11 needs the outputs of Figure 10


figure('Name','Figure 10: Bivariate JRP Surface Plot','NumberTitle','off');

set(gcf,'Color','w','Units','centimeters', ...
    'Position',[14, 3.5,16,18.5]);

label_PR = char(string(AMS1{1,2}));
label_QR = char(string(AMS1{1,3}));

label_PR = strrep(label_PR, 'm3/sec', 'm^3/s');
label_PR = strrep(label_PR, 'm3/s',   'm^3/s');

label_QR = strrep(label_QR, 'm3/sec', 'm^3/s');
label_QR = strrep(label_QR, 'm3/s',   'm^3/s');

[RP_OR_PRQR,RP_AND_PRQR,F1_PRQR,F2_PRQR, ...
 st_RP_OR_PRQR,st_RP_AND_PRQR,st_F1_PRQR,st_F2_PRQR]= P_OR_AND_Bivariate(PR, QR, teta_PR_QR, sta_teta_PR_QR, ...
    params_PR, params_QR, sta_params_PR, sta_params_QR, ...
    Time, label_PR, label_QR, ...
    '(Years)', '(Years)', ...
    best_fit_PR, best_fit_QR, 2, JRP_Scenario, CopulaType);   % JRP_Scenario (Window IV), CopulaType (Window V) added

fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure_10_Bivariate JRP Surface Plot',10)); 
if Plot_Figures(10)
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
else
    close(gcf);
end
end

%% Figure 11: P-Q Contour Plot
if Plot_Figures(11)


figure('Name','Figure 11: Bivariate JRP Contour Plot', ...
    'NumberTitle','off');


plot_bivariate_JRP_contour_plot( ...
    AMS1, PR, QR, T, ...
    RP_OR_PRQR, RP_AND_PRQR, ...
    F1_PRQR, F2_PRQR, ...
    st_RP_OR_PRQR, st_RP_AND_PRQR, ...
    st_F1_PRQR, st_F2_PRQR, JRP_Scenario);   % JRP_Scenario added (OR / AND from Window IV)



% fullPath = fullfile(fileLocation, ...
    % 'Figure_11_Bivariate_JRP_Contour_Plot');

% print(figure(11), fullPath, '-dpng', '-r600');
% print(figure(11), fullPath, '-dtiff', '-r600');
% savefig(figure(11), [fullPath '.fig']);
fullPath = fullfile(fileLocation, sprintf('%s_%d', 'Figure_11_Bivariate JRP Contour Plot',11)); 
    % Save in PNG format (high resolution)
    print(fullPath, '-dpng', '-r600');
    % Save in TIFF format
    print(fullPath, '-dtiff', '-r600'); 
    % Save in FIG format (MATLAB figure)
    savefig(fullPath); 
    % Save in EPS format (for vector graphics)
%     hgexport(gcf, fullPath); 
    % Save in EMF format (for compatibility with MS Office)
    print(fullPath, '-dmeta'); 
end


%% Figure 12: P-Q Joint Return Periods

% plot_JRP_Figure_16_Colour( ...
%     {RP_OR_PRQR}, ...
%     {RP_AND_PRQR}, ...
%     common_years, ...
%     {'P-Q'}, ...
%     1,16);
% 
% fullPath = fullfile(fileLocation,'Figure_12');
% print(fullPath,'-dpng','-r600');
% print(fullPath,'-dtiff','-r600');
% savefig(fullPath);
