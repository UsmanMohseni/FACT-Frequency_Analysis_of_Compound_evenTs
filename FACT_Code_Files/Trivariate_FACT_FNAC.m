

clc
clear
close all


%% Enter the location of data files (xlsx format pre-cleaned data)

% tic
% File_Path_AMS= "E:\Compound_Flooding\Data\Locations_all_data_series\1. Chennai_P_Q_SS.xlsx";
% File_path_Covariates="E:\Compound_Flooding\Data\Covariates";% folder path containing all covariate files
% fileLocation="E:\Compound_Flooding\Data\New_Result\Chennai"; % location of Folder to store the figures 
% finalsave="E:\Compound_Flooding\Data\New_Result\Chennai\NSMCFFA_CCF_Chennai_Final.mat"; % Location of folder to store the workspace
% Total_simulations= 2; % Total number of times DIC should be calculated for each model

% For EEMD_Covariate
tic
File_Path_AMS= "E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Data\Visakhapatnam\Visakhapatnam_P_Q_SL.xlsx";
File_path_Covariates="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Data\Covariates";% folder path containing all covariate files
fileLocation="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results"; % location of Folder to store the figures 
finalsave="E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results\EEMD_FACT_CFPF_Visakhapatnam.mat"; % Location of folder to store the workspace
Total_simulations= 5; % Total number of times DIC should be calculated for each model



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

%% Seperating all data
Years=DATA(:,1);
AMS=DATA(:,2);
PR=DATA(:,2);
QR=DATA(:,3);
TWL=DATA(:,4);
Covariate = zscore(DATA(:,5:end-1)); % Standardizing the covariates
Covariate1=(Covariate);

%% Initializing variables to store data of all the possible models
% This section calculates the total possible models

% Get the number of variables
numVariables = size(Covariate, 2);

% Initialize a cell array to store combinations
allCombinations = cell(1, numVariables);

% Loop through each variable
com=1;
for variableIndex = 1:numVariables
    % Generate all combinations for the current variable
    combinations = nchoosek(1:numVariables, variableIndex);
    
    % Store the combinations in the cell array
    allCombinations{variableIndex} = combinations;
end




PARA_FINAL_PR1(1:25005,1:15,1:63) = 0;


PARA_FINAL_QR1(1:25005,1:15,1:63) = 0;


PARA_FINAL_TWL1(1:25005,1:15,1:63)= 0;


%% Finding Best Distribution fit

% fit_PR=fitmethis2_Updated(PR);
% best_fit_PR=fit_PR(1).name;
% fit_QR=fitmethis2_Updated(QR);
% best_fit_QR=fit_QR(1).name;
% fit_TWL=fitmethis2_Updated(TWL);
% best_fit_TWL=fit_TWL(1).name;

% PR
fit_PR = fitmethis2_Updated_2_New1(PR);
fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gamma')); % Exclude 
% fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gp'));% Exclude
% fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'lognormal'));% Exclude
%  fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'weibull'));% Exclude
 %fit_PR = fit_PR(~strcmpi({fit_PR.name}, 'gev'));% Exclude
[~, idx_PR] = min([fit_PR.aic]);  
best_fit_PR = fit_PR(idx_PR).name;

% QR
fit_QR = fitmethis2_Updated_2_New1(QR);
fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gamma')); % Exclude
fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gp'));% Exclude
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'lognormal'));% Exclude
 fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'weibull'));% Exclude
% fit_QR = fit_QR(~strcmpi({fit_QR.name}, 'gev'));% Exclude
[~, idx_QR] = min([fit_QR.aic]);
best_fit_QR = fit_QR(idx_QR).name;

% TWL
fit_TWL = fitmethis2_Updated_2_New1(TWL);
fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'gamma')); % Exclude
fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'gp'));% Exclude 
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'gev'));% Exclude
fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'weibull'));% Exclude
fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'logistic'));% Exclude
% fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'lognormal'));% Exclude
 fit_TWL = fit_TWL(~strcmpi({fit_TWL.name}, 'ev'));% Exclude% 
[~, idx_TWL] = min([fit_TWL.aic]);
best_fit_TWL = fit_TWL(idx_TWL).name;



%% Simulations for DIC evaluation
c = parcluster('local');
parpool(c, c.NumWorkers);% For parallel computing. 
disp('Simulations are running....')

parfor simulation=1:Total_simulations

        [DIC_PR1(:,simulation),~,PARA_FINAL_PR]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,PR,best_fit_PR);
        PARA_FINAL_PR1=PARA_FINAL_PR1+PARA_FINAL_PR;
       
        
        [DIC_QR1(:,simulation),~,PARA_FINAL_QR]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,QR,best_fit_QR);
        PARA_FINAL_QR1=PARA_FINAL_QR1+PARA_FINAL_QR;
       
        
        [DIC_TWL1(:,simulation),~,PARA_FINAL_TWL]= model_evaluator2_Updated(numVariables,allCombinations,Covariate1,TWL,best_fit_TWL);
        PARA_FINAL_TWL1=PARA_FINAL_TWL1+PARA_FINAL_TWL;

        Display=sprintf('Simulation %d done',simulation);
        disp(Display)
        disp('Simulations are running....')

end



% [~,DIC_PR2,~]= model_evaluator2(numVariables,allCombinations,Covariate1,AMS,best_fit_PR);


PARA_FINAL_PR1=PARA_FINAL_PR1./Total_simulations;
PARA_FINAL_QR1=PARA_FINAL_QR1./Total_simulations;
PARA_FINAL_TWL1=PARA_FINAL_TWL1./Total_simulations;


disp('Task Completed')

DIC_PR1_average=mean(DIC_PR1,2);
DIC_TWL1_average=mean(DIC_TWL1,2);
DIC_QR1_average=mean(DIC_QR1,2);
% Ending parallel Pool
delete(gcp('nocreate'));  % Shut down the parallel pool


%%

n = size(Covariate1,2)

combinations = {};  % Initialize empty cell array
index = 1;

for k = 1:n
    combs = nchoosek(1:n, k); % Get all combinations of k elements
    for i = 1:size(combs, 1)
        combinations{index} = combs(i, :); % Store each combination in a cell
        index = index + 1;
    end
end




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

DIC_PR = DIC_PR1_average(:);
n = numel(DIC_PR);
Model = (1:n)';

% Automatically compute number of covariates
NumCov = cellfun(@length, combinations(:));

T_PR = table(Model, DIC_PR, NumCov, ...
    'VariableNames', {'Model', 'DIC_PR','NumCov'});

if n == 1
    T_PR.Diff = 0;
else
    % Compute ΔDIC
    minDIC = min(T_PR.DIC_PR);
    T_PR.Diff = T_PR.DIC_PR - minDIC;

    % Acceptable models
    T_PR = T_PR(T_PR.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: minimum number of covariates
    min_cov = min(T_PR.NumCov);

    % Step 2: simplest models
    simple_models = T_PR(T_PR.NumCov == min_cov, :);

    % Step 3: minimum DIC among simplest
    [~, idx] = min(simple_models.DIC_PR);
    Best_Model_PR = simple_models.Model(idx);

    % Optional sorting
    T_PR = sortrows(T_PR, {'NumCov','Diff'});
end

fprintf('Best parsimonious model (PR) = %d\n', Best_Model_PR);

writetable(T_PR, 'Chennai_Best_model.xlsx', 'Sheet', 'PR');

Best_Covariate_PR = combinations{Best_Model_PR};


% Best Model for River Discharge

DIC_Q = DIC_QR1_average(:);

n = numel(DIC_Q);
Model = (1:n)';

% Automatically compute number of covariates
NumCov = cellfun(@length, combinations(:));

T_Q = table(Model, DIC_Q, NumCov, ...
    'VariableNames', {'Model', 'DIC_Q','NumCov'});

if n == 1
    T_Q.Diff = 0;

else
    % Compute ΔDIC
    minDIC = min(T_Q.DIC_Q);
    T_Q.Diff = T_Q.DIC_Q - minDIC;

    % Acceptable models
    T_Q = T_Q(T_Q.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: find minimum number of covariates among acceptable models
    min_cov = min(T_Q.NumCov);

    % Step 2: select only those simplest models
    simple_models = T_Q(T_Q.NumCov == min_cov, :);

    % Step 3: among them → choose minimum DIC
    [~, idx] = min(simple_models.DIC_Q);
    Best_Model_QR = simple_models.Model(idx);

    % Optional sorting for display
    T_Q = sortrows(T_Q, {'NumCov','Diff'});
end

fprintf('Best parsimonious model (QR) = %d\n', Best_Model_QR);

writetable(T_Q, 'Chennai_Best_model.xlsx', 'Sheet', 'QR');

Best_Covariate_QR = combinations{Best_Model_QR};


% Best Model for Sea Level

DIC_SL = DIC_TWL1_average(:);
n = numel(DIC_SL);
Model = (1:n)';

%  Automatically compute number of covariates
NumCov = cellfun(@length, combinations(:));

T_SL = table(Model, DIC_SL, NumCov, ...
    'VariableNames', {'Model', 'DIC_SL','NumCov'});

if n == 1
    T_SL.Diff = 0;
else
    % Compute ΔDIC
    minDIC = min(T_SL.DIC_SL);
    T_SL.Diff = T_SL.DIC_SL - minDIC;

    % Acceptable models
    T_SL = T_SL(T_SL.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: minimum number of covariates
    min_cov = min(T_SL.NumCov);

    % Step 2: simplest models
    simple_models = T_SL(T_SL.NumCov == min_cov, :);

    % Step 3: minimum DIC among simplest
    [~, idx] = min(simple_models.DIC_SL);
    Best_Model_TWL = simple_models.Model(idx);

    % Optional sorting
    T_SL = sortrows(T_SL, {'NumCov','Diff'});
end

fprintf('Best parsimonious model (TWL) = %d\n', Best_Model_TWL);

writetable(T_SL, 'Chennai_Best_model.xlsx', 'Sheet', 'TWL');

Best_Covariate_TWL = combinations{Best_Model_TWL};


%% Seperating all data

Years=DATA(:,1);
PR=DATA(:,2);
QR=DATA(:,3);
TWL=DATA(:,4);
Covariate=DATA(:,5:end-1);
Range=DATA(:,1);
Change_point=NaN;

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

[int1_var,Model_type1,int1_MW_par,Z_PR]=initial_var_Updated(PR,Covariate(:,Best_Covariate_PR),best_fit_PR,20);
[int2_var,Model_type2,int2_MW_par,Z_QR]=initial_var_Updated(QR,Covariate(:,Best_Covariate_QR),best_fit_QR,20);
[int3_var,Model_type3,int3_MW_par,Z_TWL]=initial_var_Updated(TWL,Covariate(:,Best_Covariate_TWL),best_fit_TWL,20);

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

cha=5;
evl=15000;
bur=10000;
sts=1;

%% Variables parameter series for stationary condition

[sta_int1_var,sta_Model_type1,sta_int1_MW_par,st_Z_PR]=initial_var_Updated(PR,Covariate(:,1),best_fit_PR,20);
sta_int1_var(2,:)=NaN;
[sta_int2_var,sta_Model_type2,sta_int2_MW_par,st_Z_QR]=initial_var_Updated(QR,Covariate(:,1),best_fit_QR,20);
sta_int2_var(2,:)=NaN;
[sta_int3_var,sta_Model_type3,sta_int3_MW_par,st_Z_TWL]=initial_var_Updated(TWL,Covariate(:,1),best_fit_TWL,20);
sta_int3_var(2,:)=NaN;

sta_Model_type1(:,1)={'Stationary'};
sta_Model_type2(:,1)={'Stationary'};
sta_Model_type3(:,1)={'Stationary'};

sta_int1_var=Variable_parameters1_Updated(sta_int1_var,sta_Model_type1,Change_point,PR,sta_int1_MW_par,Covariate(:,Best_Covariate_PR),best_fit_PR);
sta_int2_var=Variable_parameters1_Updated(sta_int2_var,sta_Model_type2,Change_point,QR,sta_int2_MW_par,Covariate(:,Best_Covariate_QR),best_fit_QR);
sta_int3_var=Variable_parameters1_Updated(sta_int3_var,sta_Model_type3,Change_point,TWL,sta_int3_MW_par,Covariate(:,Best_Covariate_TWL),best_fit_TWL);

[sta_para_PR,sta_Rhat_PR,sta_accrate_PR,sta_mix_PR]= demc_all_Updated(sta_Model_type1,sta_int1_var,PR,evl,bur,sts,cha,Covariate(:,1),NaN,best_fit_PR) ;
while max(sta_Rhat_PR)>1.1||any(isnan(sta_Rhat_PR))%||accrate_PR<0.3
    [sta_para_PR,sta_Rhat_PR,sta_accrate_PR,sta_mix_PR]= demc_all_Updated(sta_Model_type1,sta_int1_var,PR,evl,bur,sts,cha,Covariate(:,1),NaN,best_fit_PR) ;
 end

[sta_para_QR,sta_Rhat_QR,sta_accrate_QR,sta_mix_QR]= demc_all_Updated(sta_Model_type2,sta_int2_var,QR,evl,bur,sts,cha,Covariate(:,Best_Covariate_QR),NaN,best_fit_QR) ;
while max(sta_Rhat_QR)>1.1||any(isnan(sta_Rhat_QR))%||accrate_PR<0.3
[sta_para_QR,sta_Rhat_QR,sta_accrate_QR,sta_mix_QR]= demc_all_Updated(sta_Model_type2,sta_int2_var,QR,evl,bur,sts,cha,Covariate(:,Best_Covariate_QR),NaN,best_fit_QR) ;
end

[sta_para_TWL,sta_Rhat_TWL,sta_accrate_TWL,sta_mix_TWL]= demc_all_Updated(sta_Model_type3,sta_int3_var,TWL,evl,bur,sts,cha,Covariate(:,Best_Covariate_TWL),NaN,best_fit_TWL) ;

while max(sta_Rhat_TWL)>1.1||any(isnan(sta_Rhat_TWL))%||accrate_PR<0.3
[sta_para_TWL,sta_Rhat_TWL,sta_accrate_TWL,sta_mix_TWL]= demc_all_Updated(sta_Model_type3,sta_int3_var,TWL,evl,bur,sts,cha,Covariate(:,Best_Covariate_TWL),NaN,best_fit_TWL) ;
end

%% Univariate Marginals for Flood Characterstics FOR STATIONARY CONDITION

[sta_PDF_PR, sta_CDF_PR,~,sta_params_PR]=marginal_calculator_without_log_Updated(PR,sta_para_PR,sta_Model_type1,sta_int1_var,Covariate(:,1),best_fit_PR);
[sta_PDF_QR, sta_CDF_QR,~,sta_params_QR]=marginal_calculator_without_log_Updated(QR,sta_para_QR,sta_Model_type2,sta_int2_var,Covariate(:,1),best_fit_QR);
[sta_PDF_TWL, sta_CDF_TWL,~,sta_params_TWL]=marginal_calculator_without_log_Updated(TWL,sta_para_TWL,sta_Model_type3,sta_int3_var,Covariate(:,1),best_fit_TWL);


%% Step 1: Initial Inner and Outer Copula Parameter

% [int_var_nested, theta_inner0, theta_outer0] = ...
%     variable_parameters_nested_copula(CDF_PR, CDF_QR, CDF_TWL);



U = [CDF_PR(:), CDF_QR(:), CDF_TWL(:)];

theta0 = [theta_inner0, theta_outer0];

loglikfun  = @nested_frank_loglik;
logpriorfun = @nested_frank_logprior;

[para, Rhat, accrate, mix] = nested_copula_demc( ...
    U, theta0, loglikfun, logpriorfun, ...
    5, 15000, 10000, 1);



%% Step 2: TRIVARIATE FRANK-FRANK: STATIONARITY SCREENING
% Inner pair: PR-QR
% Outer variable: TWL


% Marginal probability integral transforms
U_PR  = CDF_PR(:);
U_QR  = CDF_QR(:);
U_TWL = CDF_TWL(:);

% Keep only common valid observations
valid = isfinite(U_PR) & isfinite(U_QR) & isfinite(U_TWL) & ...
        U_PR > 0 & U_PR < 1 & ...
        U_QR > 0 & U_QR < 1 & ...
        U_TWL > 0 & U_TWL < 1;

U_PR  = U_PR(valid);
U_QR  = U_QR(valid);
U_TWL = U_TWL(valid);

%% Rolling parameter series for the inner PR-QR copula

theta_inner_series = copula_Par_series_TSW1( ...
    [U_PR U_QR], 20);

theta_inner_series = theta_inner_series(:);

%% Construct the inner copula CDF series

n = min([numel(U_PR), numel(U_QR), ...
         numel(U_TWL), numel(theta_inner_series)]);

U_PR  = U_PR(1:n);
U_QR  = U_QR(1:n);
U_TWL = U_TWL(1:n);
theta_inner_series = theta_inner_series(1:n);

C_inner_series = NaN(n,1);

for i = 1:n
    theta = theta_inner_series(i);

    if isfinite(theta) && abs(theta) > 1e-6
        C_inner_series(i) = copulacdf( ...
            'Frank', [U_PR(i), U_QR(i)], theta);
    end
end

%% Rolling parameter series for the outer copula

% Outer Frank copula parameter series

valid_outer = isfinite(C_inner_series) & ...
              C_inner_series > 0 & C_inner_series < 1;

theta_outer_series = copula_Par_series_TSW1( ...
    [C_inner_series(valid_outer), U_TWL(valid_outer)], 20);

theta_outer_series = theta_outer_series(:);

fprintf('Number of outer parameter estimates: %d\n', ...
    numel(theta_outer_series));

%% Mann-Kendall trend test

[Z_inner(1,1), Z_inner(1,2), Z_inner(1,3)] = ...
    M_K_test(theta_inner_series);


[Z_outer(1,1), Z_outer(1,2), Z_outer(1,3)] = ...
    M_K_test(theta_outer_series(isfinite(theta_outer_series)));

%% Classify the rolling parameter trends

if Z_inner(1,3) == 0
    inner_model_type = 'Stationary';
else
    inner_model_type = 'Non-Stationary Trend';
end

if Z_outer(1,3) == 0
    outer_model_type = 'Stationary';
else
    outer_model_type = 'Non-Stationary Trend';
end

fprintf('Inner PR-QR model: %s\n', inner_model_type);
fprintf('Outer copula model: %s\n', outer_model_type);


%% Step 3: Copula parameter estimation

%% STATIONARY TRIVARIATE FRANK-FRANK COPULA
% Inner pair: PR-QR
% Outer variable: TWL


U_PR  = CDF_PR(:);
U_QR  = CDF_QR(:);
U_TWL = CDF_TWL(:);

% Ensure all variables have the same number of observations
assert(numel(U_PR) == numel(U_QR) && ...
       numel(U_QR) == numel(U_TWL), ...
       'PR, QR and TWL must have equal lengths.');

% Keep common valid observations
valid = isfinite(U_PR) & isfinite(U_QR) & isfinite(U_TWL) & ...
        U_PR > 0 & U_PR < 1 & ...
        U_QR > 0 & U_QR < 1 & ...
        U_TWL > 0 & U_TWL < 1;

U = [U_PR(valid), U_QR(valid), U_TWL(valid)];

fprintf('Valid trivariate observations: %d\n', size(U,1));

%% Initial estimates for the inner and outer Frank parameters

theta_inner0 = copulafit('Frank', U(:,1:2));

C_inner0 = copulacdf('Frank', U(:,1:2), theta_inner0);

theta_outer0 = copulafit('Frank', [C_inner0, U(:,3)]);

theta0 = [theta_inner0; theta_outer0];

disp('Initial parameter estimates:');
disp(table(theta0, ...
    'RowNames', {'Theta_Inner_PR_QR','Theta_Outer_TWL'}));

%% DE-MCMC settings
cha = 5;
evl = 15000;
bur = 10000;
sts = 1;

%% Run stationary nested copula DE-MCMC
% Requires your previously defined:
% nested_copula_demc
% nested_frank_loglik
% nested_frank_logprior

[copula_para_FF, ...
 copula_Rhat_FF, ...
 copula_accrate_FF, ...
 copula_mix_FF] = nested_copula_demc( ...
    U, theta0, ...
    @nested_frank_loglik, ...
    @nested_frank_logprior, ...
    cha, evl, bur, sts);

%% Posterior summaries

theta_inner_post = copula_para_FF(:,1);
theta_outer_post = copula_para_FF(:,2);

PosteriorSummary = table( ...
    ["Inner PR-QR"; "Outer TWL"], ...
    [median(theta_inner_post); median(theta_outer_post)], ...
    [prctile(theta_inner_post,5); ...
     prctile(theta_outer_post,5)], ...
    [prctile(theta_inner_post,95); ...
     prctile(theta_outer_post,95)], ...
    'VariableNames', ...
    {'Parameter','PosteriorMedian', ...
     'Lower95','Upper95'});

disp(PosteriorSummary);





%% NONSTATIONARY TRIVARIATE FRANK-FRANK COPULA

% Inner pair: PR-QR
% Outer variable: TWL
% Both copula parameters vary with covaraites


%% Prepare data

U_PR  = CDF_PR(:);
U_QR  = CDF_QR(:);
U_TWL = CDF_TWL(:);

assert(numel(U_PR) == numel(U_QR) && ...
       numel(U_QR) == numel(U_TWL), ...
       'PR, QR and TWL must have equal lengths.');


Covariates = DATA_Standardized(:,5:end-1);
numCov = size(Covariates,2);


% Generate generic names for the covariates
CovariateNames = arrayfun(@(k) sprintf('Covariate_%d',k), ...
    1:numCov, 'UniformOutput', false);

% Keep common valid observations
valid = isfinite(U_PR) & isfinite(U_QR) & isfinite(U_TWL) & ...
        U_PR > 0 & U_PR < 1 & ...
        U_QR > 0 & U_QR < 1 & ...
        U_TWL > 0 & U_TWL < 1;

U = [U_PR(valid), U_QR(valid), U_TWL(valid)];
X = Covariates(valid,:);

assert(size(X,1) == size(U,1), ...
       'Covariates and marginal CDFs must be aligned.');

%% Generate all non-empty covariate combinations

numCov = size(X,2);
CovCombos = {};

for k = 1:numCov
    combo_k = nchoosek(1:numCov,k);

    for j = 1:size(combo_k,1)
        CovCombos{end+1,1} = combo_k(j,:);
    end
end

numComb = numel(CovCombos);

fprintf('Valid observations: %d\n',size(U,1));
fprintf('Number of covariates: %d\n',numCov);
fprintf('Number of combinations: %d\n',numComb);


% Include all candidate covariates
X_all = X;

% Check dimensions
fprintf('Number of observations: %d\n', size(U,1));
fprintf('Number of covariates: %d\n', size(X_all,2));

% DE-MCMC settings
cha = 5;
evl = 15000;
bur = 10000;
sts = 1;

% Fit full covariate model
covIdx_all = 1:size(X_all,2);

[para_all, Rhat_all, accrate_all, ...
    mix_all, logLik_all] = nested_copula_demc_cov( ...
    U, X_all, covIdx_all, cha, evl, bur, sts);

% Display diagnostics
fprintf('Posterior draws: %d\n', size(para_all,1));
fprintf('Number of coefficients: %d\n', size(para_all,2));

disp('R-hat values:');
disp(Rhat_all);

disp('Acceptance rates by chain:');
disp(accrate_all);

% Check full-model dimensions
fprintf('Number of covariates: %d\n', size(X_all,2));
fprintf('Number of coefficients: %d\n', size(para_all,2));
fprintf('Number of posterior draws: %d\n', size(para_all,1));

% Display convergence diagnostics
Results_Rhat = table((1:numel(Rhat_all))', Rhat_all(:), ...
    'VariableNames', {'Parameter','Rhat'});
disp(Results_Rhat);

% Display chain acceptance rates
disp(table((1:numel(accrate_all))', accrate_all(:), ...
    'VariableNames', {'Chain','AcceptanceRate'}));

% Check pointwise log-likelihood dimensions
fprintf('Log-likelihood matrix: %d x %d\n', ...
    size(logLik_all,1), size(logLik_all,2));

%% Exhaustive covariate selection for nested Frank-Frank model

% Inputs assumed to be available:
% U         : N-by-3 matrix [U_PR, U_QR, U_TWL]
% X         : N-by-6 standardized covariates


p = size(X,2);

if p ~= 6
    error('Expected six candidate covariates.');
end

if size(U,1) ~= size(X,1)
    error('U and X must contain the same observations.');
end

% MCMC settings
cha = 5;
evl = 15000;
bur = 10000;
sts = 1;

% Generate all 63 nonempty combinations

CovCombos = {};

for k = 1:p
    C = nchoosek(1:p,k);

    for r = 1:size(C,1)
        CovCombos{end+1} = C(r,:); %#ok<SAGROW>
    end
end

% nModels = numel(CovCombos); % for all 63 combinations

nModels =size(Covariates,2); % only for single covariate models

fprintf('Total candidate models: %d\n',nModels);

%% Initialize results

Results = table( ...
    zeros(nModels,1), ...
    zeros(nModels,1), ...
    NaN(nModels,1), ...
    NaN(nModels,1), ...
    NaN(nModels,1), ...
    NaN(nModels,1), ...
    NaN(nModels,1), ...
    strings(nModels,1), ...
    strings(nModels,1), ...
    'VariableNames', { ...
    'Model','NumCov','lppd','pWAIC','WAIC', ...
    'MaxRhat','MeanAcceptance','Covariates','Status'});

%% Fit models

for m = 1:nModels

    covIdx = CovCombos{m};
    Xc = X(:,covIdx);

    fprintf('\nModel %d/%d | Covariates: %s\n', ...
        m,nModels,mat2str(covIdx));

    Results.Model(m) = m;
    Results.NumCov(m) = numel(covIdx);
    Results.Covariates(m) = string(mat2str(covIdx));

    try

        % Reuse the previously fitted full model
        if numel(covIdx) == p

            para = para_all;
            Rhat = Rhat_all;
            accrate = accrate_all;
            LL = logLik_all;

        else

            [para,Rhat,accrate,~,LL] = ...
                nested_copula_demc_cov( ...
                U,Xc,covIdx,cha,evl,bur,sts);

        end

        % Validate likelihood matrix
        if size(LL,2) ~= size(U,1) || ...
                any(~isfinite(LL(:)))
            error('Invalid pointwise log-likelihood matrix.');
        end

        % WAIC calculation using stable log-sum-exp
        maxLL = max(LL,[],1);
        lppd_i = maxLL + ...
            log(mean(exp(LL-maxLL),1));

        lppd = sum(lppd_i);
        pWAIC = sum(var(LL,0,1));
        WAIC = -2*(lppd-pWAIC);

        % Save diagnostics
        Results.lppd(m) = lppd;
        Results.pWAIC(m) = pWAIC;
        Results.WAIC(m) = WAIC;
        Results.MaxRhat(m) = max(Rhat);
        Results.MeanAcceptance(m) = mean(accrate);

        if max(Rhat) <= 1.01
            Results.Status(m) = "Converged";
        else
            Results.Status(m) = "Check convergence";
        end

        fprintf('WAIC = %.6f | Max Rhat = %.4f\n', ...
            WAIC,max(Rhat));

    catch ME

        Results.Status(m) = "Failed";
        fprintf('Model failed: %s\n',ME.message);

    end

    % Save progress after every model
    save('NestedFrank_CovariateSelection.mat', ...
        'Results','CovCombos','-v7.3');

end

%% Rank successful models by WAIC


Valid = Results( ...
    isfinite(Results.WAIC) & ...
    Results.Status ~= "Failed", :);

Valid = sortrows(Valid, 'WAIC', 'ascend');

% Display all valid models
disp('All valid models ranked by WAIC:');
disp(Valid);

% Display top 10 models
disp('Top 10 models by WAIC:');
disp(Valid(1:min(nModels,height(Valid)), :));

% Identify the best model
if isempty(Valid)

    warning('No valid models available for WAIC comparison.');

else

    BestModel = Valid(1,:);

    fprintf('\n========================================\n');
    fprintf('BEST MODEL BASED ON WAIC\n');
    fprintf('========================================\n');

    fprintf('Model number       : %d\n', BestModel.Model);
    fprintf('Number of covariates: %d\n', BestModel.NumCov);
    fprintf('Covariate indices  : %s\n', ...
        char(BestModel.Covariates));
    fprintf('lppd               : %.6f\n', BestModel.lppd);
    fprintf('pWAIC              : %.6f\n', BestModel.pWAIC);
    fprintf('Minimum WAIC        : %.6f\n', BestModel.WAIC);
    fprintf('Maximum R-hat       : %.4f\n', BestModel.MaxRhat);
    fprintf('Mean acceptance rate: %.4f\n', ...
        BestModel.MeanAcceptance);
    fprintf('Model status       : %s\n', ...
        char(BestModel.Status));

    fprintf('========================================\n');

end

% Save ranked results
writetable(Valid, 'NestedFrank_CovariateSelection_Ranked.csv');

% Save best-model summary
if ~isempty(Valid)
    writetable(BestModel, 'NestedFrank_BestModel_WAIC.csv');
end

fprintf('\nModel selection completed.\n');


%% Final candidate: non-stationary nested Frank-Frank copula

% Selected covariate
covIdx_NS = BestModel.Model;
X_NS = X(:,covIdx_NS);

% Ensure the same observations and standardized covariate
assert(size(U,1) == size(X_NS,1), ...
    'U and selected covariate must have matching observations.');

% Longer MCMC run
cha = 5;
evl = 15000;
bur = 10000;
sts = 1;

% Estimate non-stationary nested copula
[para_NS, Rhat_NS, accrate_NS, mix_NS, logLik_NS] = ...
    nested_copula_demc_cov( ...
    U, X_NS, covIdx_NS, cha, evl, bur, sts);

%% Diagnostics
fprintf('\nNON-STATIONARY NESTED COPULA\n');
fprintf('Selected covariate: %d\n', covIdx_NS);
fprintf('Number of coefficients: %d\n', size(para_NS,2));
fprintf('Posterior draws: %d\n', size(para_NS,1));
fprintf('Maximum R-hat: %.4f\n', max(Rhat_NS));

disp('R-hat values:');
disp(Rhat_NS);

disp('Acceptance rates:');
disp(accrate_NS);

%% Posterior coefficient estimates
Parameter = ["Inner slope"; "Inner intercept"; ...
             "Ratio slope"; "Ratio intercept"];

PosteriorMedian = median(para_NS,1)';
CI_Lower = prctile(para_NS,2.5,1)';
CI_Upper = prctile(para_NS,97.5,1)';

ParameterSummary = table(Parameter, ...
    PosteriorMedian, CI_Lower, CI_Upper);

disp('Posterior coefficient summary:');
disp(ParameterSummary);

%% WAIC
LL = logLik_NS;

maxLL = max(LL,[],1);
lppd_i = maxLL + log(mean(exp(LL-maxLL),1));
lppd_NS = sum(lppd_i);
pWAIC_NS = sum(var(LL,0,1));
WAIC_NS = -2*(lppd_NS-pWAIC_NS);

fprintf('\nlppd  = %.6f\n',lppd_NS);
fprintf('pWAIC = %.6f\n',pWAIC_NS);
fprintf('WAIC  = %.6f\n',WAIC_NS);

%% Save results
save('Nonstationary_NestedFrank_Covariate4.mat', ...
    'para_NS','Rhat_NS','accrate_NS','mix_NS', ...
    'logLik_NS','ParameterSummary','WAIC_NS', ...
    'lppd_NS','pWAIC_NS','covIdx_NS','X_NS','-v7.3');

writetable(ParameterSummary, ...
    'Nonstationary_NestedFrank_ParameterSummary.csv');




%% Calculate inner and outer copula parameters

% Posterior estimates and 95% credible intervals

% Selected standardized covariate
x = X_NS(:,1);

n = numel(x);
nPost = size(para_NS,1);

% Allocate posterior parameter matrices
thetaInner_post = NaN(nPost,n);
thetaOuter_post = NaN(nPost,n);

% Calculate parameters for every posterior draw
for s = 1:nPost

    b = para_NS(s,:);

    % Inner copula parameter
    thetaInner_post(s,:) = ...
        exp(b(1).*x' + b(2));

    % Outer-to-inner ratio
    etaRatio = b(3).*x' + b(4);
    ratio = 1 ./ (1 + exp(-etaRatio));

    % Outer copula parameter
    thetaOuter_post(s,:) = ...
        thetaInner_post(s,:) .* ratio;
end

%% Inner copula parameter summaries
Inner_PosteriorMedian = median(thetaInner_post,1)';
Inner_CI_Lower = prctile(thetaInner_post,2.5,1)';
Inner_CI_Upper = prctile(thetaInner_post,97.5,1)';

%% Outer copula parameter summaries
Outer_PosteriorMedian = median(thetaOuter_post,1)';
Outer_CI_Lower = prctile(thetaOuter_post,2.5,1)';
Outer_CI_Upper = prctile(thetaOuter_post,97.5,1)';

%% Create results table
Results_Parameters = table( ...
    (1:n)', x, ...
    Inner_PosteriorMedian, Inner_CI_Lower, Inner_CI_Upper, ...
    Outer_PosteriorMedian, Outer_CI_Lower, Outer_CI_Upper, ...
    'VariableNames', { ...
    'Observation','Covariate4', ...
    'Inner_PosteriorMedian','Inner_CI_Lower','Inner_CI_Upper', ...
    'Outer_PosteriorMedian','Outer_CI_Lower','Outer_CI_Upper'});

disp(Results_Parameters);

%% Save results
writetable(Results_Parameters, ...
    'NestedFrank_ParameterEstimates_95CI.csv');

save('NestedFrank_ParameterEstimates_95CI.mat', ...
    'Results_Parameters','thetaInner_post','thetaOuter_post', ...
    'Inner_PosteriorMedian','Inner_CI_Lower','Inner_CI_Upper', ...
    'Outer_PosteriorMedian','Outer_CI_Lower','Outer_CI_Upper');



%% Step 4: Trivariate JRP 
 % Stationary vs non-stationary trivariate joint return periods
% Variables: PR, QR, TWL
% Return periods: 2, 5, 10, 25, 50, 100 years

T_marginal = [2 5 10 25 50 100];

%% A. Stationary parameters
% IMPORTANT:
% Set these two values to the stationary posterior estimates
% from your stationary nested Frank-Frank model.
%
% Example assumes para_stationary contains columns:
% 1 = thetaInner, 2 = thetaOuter
% If the stationary model uses regression coefficients instead,
% extract the stationary dependence parameters accordingly.

thetaInner_stat = median(para(:,1));
thetaOuter_stat = median(para(:,2));

%% B. Non-stationary parameters
% para_NS coefficient order:
% 1 = inner slope
% 2 = inner intercept
% 3 = ratio slope
% 4 = ratio intercept

b = median(para_NS,1);
x = X_NS(:,1);

thetaInner_NS = exp(b(1).*x + b(2));

ratio_NS = 1 ./ (1 + exp(-(b(3).*x + b(4))));
thetaOuter_NS = thetaInner_NS .* ratio_NS;

n = numel(thetaInner_NS);
nT = numel(T_marginal);

%% C. Allocate outputs
P_OR_stat  = NaN(1,nT);
P_AND_stat = NaN(1,nT);

P_OR_NS  = NaN(n,nT);
P_AND_NS = NaN(n,nT);

%% D. Stationary probabilities
for j = 1:nT

    u = 1 - 1/T_marginal(j);
    v = u;
    w = u;

    ti = thetaInner_stat;
    to = thetaOuter_stat;

    C_inner = copulacdf('Frank',[u v],ti);
    C_PR_TWL = copulacdf('Frank',[u w],to);
    C_QR_TWL = copulacdf('Frank',[v w],to);

    C3 = copulacdf('Frank',[C_inner w],to);

    P_OR_stat(j) = 1 - C3;

    P_AND_stat(j) = 1 - u - v - w ...
        + C_inner + C_PR_TWL + C_QR_TWL - C3;
end

%% E. Non-stationary probabilities
for t = 1:n

    ti = thetaInner_NS(t);
    to = thetaOuter_NS(t);

    for j = 1:nT

        u = 1 - 1/T_marginal(j);
        v = u;
        w = u;

        C_inner = copulacdf('Frank',[u v],ti);
        C_PR_TWL = copulacdf('Frank',[u w],to);
        C_QR_TWL = copulacdf('Frank',[v w],to);

        C3 = copulacdf('Frank',[C_inner w],to);

        P_OR_NS(t,j) = 1 - C3;

        P_AND_NS(t,j) = 1 - u - v - w ...
            + C_inner + C_PR_TWL + C_QR_TWL - C3;
    end
end

%% F. Check probabilities
tol = 1e-10;

allProb = [P_OR_stat(:); P_AND_stat(:); ...
           P_OR_NS(:); P_AND_NS(:)];

if any(~isfinite(allProb)) || ...
        any(allProb < -tol | allProb > 1+tol)
    error(['Invalid joint probabilities detected. Verify the ' ...
           'nested copula formulation before computing return periods.']);
end

P_OR_stat = min(max(P_OR_stat,0),1);
P_AND_stat = min(max(P_AND_stat,0),1);
P_OR_NS = min(max(P_OR_NS,0),1);
P_AND_NS = min(max(P_AND_NS,0),1);

%% G. Return-period equivalents
T_OR_stat = 1 ./ P_OR_stat;
T_AND_stat = 1 ./ P_AND_stat;

T_OR_NS = 1 ./ P_OR_NS;
T_AND_NS = 1 ./ P_AND_NS;

%% H. Display stationary results
StationaryResults = table( ...
    T_marginal(:), P_OR_stat(:), T_OR_stat(:), ...
    P_AND_stat(:), T_AND_stat(:), ...
    'VariableNames', {'MarginalReturnPeriod', ...
    'P_OR','T_OR_years','P_AND','T_AND_years'});

disp('STATIONARY MODEL');
disp(StationaryResults);

%% I. Display non-stationary results
% One row for each observation and marginal return period
Observation = repelem((1:n)',nT);
MarginalReturnPeriod = repmat(T_marginal(:),n,1);

NonstationaryResults = table( ...
    Observation, MarginalReturnPeriod, ...
    reshape(P_OR_NS',[],1), ...
    reshape(T_OR_NS',[],1), ...
    reshape(P_AND_NS',[],1), ...
    reshape(T_AND_NS',[],1), ...
    'VariableNames', {'Observation','MarginalReturnPeriod', ...
    'P_OR','T_OR_years','P_AND','T_AND_years'});

disp('NON-STATIONARY MODEL');
disp(NonstationaryResults);

%% J. Save outputs
%% Save stationary results separately

writetable(StationaryResults, ...
    'Stationary_NestedFrank_JRP.csv');

save('Stationary_NestedFrank_JRP.mat', ...
    'StationaryResults', ...
    'T_marginal', ...
    'thetaInner_stat', 'thetaOuter_stat', ...
    'P_OR_stat', 'P_AND_stat', ...
    'T_OR_stat', 'T_AND_stat');


%% Save non-stationary results separately

writetable(NonstationaryResults, ...
    'Nonstationary_NestedFrank_JRP.csv');

save('Nonstationary_NestedFrank_JRP.mat', ...
    'NonstationaryResults', ...
    'T_marginal', ...
    'thetaInner_NS', 'thetaOuter_NS', ...
    'P_OR_NS', 'P_AND_NS', ...
    'T_OR_NS', 'T_AND_NS');


fprintf('Stationary and non-stationary results saved separately.\n');





