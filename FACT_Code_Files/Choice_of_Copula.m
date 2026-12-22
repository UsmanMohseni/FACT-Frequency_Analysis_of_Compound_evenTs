

clc
clear
close all

load ("E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_1_CFPF\Results_Handia\EEMD_FACT_CPFF_Handia.mat")

%% Convert inputs (CDF values) to pseudo-observations

u = sta_CDF_PR(:);   % CDF of precipitation
v = sta_CDF_QR(:);   % CDF of discharge

%% Scatter Plot: PR vs QR

figure(1);

set(gcf,'Color','w','Units','centimeters', ...
    'Position',[5 5 16 14]);

scatter(u,v,25,'filled');

xlabel('u = F_{PR}(PR)');
ylabel('v = F_{QR}(QR)');

title('Pseudo-observation Plot: PR vs QR');

xlim([0 1]);
ylim([0 1]);

set(gca,'FontName','Times New Roman', ...
    'FontSize',12,'LineWidth',1.2, ...
    'Box','on','TickDir','out');

grid on;

% % Save figure
% print(gcf,'PR_vs_QR_1.png','-dpng','-r600');


%% Correlation analysis

%% Calculate Kendall's Tau

[tau, p_value] = corr(PR(:), QR(:), ...
    'Type', 'Kendall', 'Rows', 'complete');

fprintf('Kendall''s Tau = %.4f\n', tau);
fprintf('p-value       = %.4g\n', p_value);

if p_value < 0.05
    fprintf('The dependence is statistically significant (p < 0.05).\n');
else
    fprintf('The dependence is not statistically significant (p >= 0.05).\n');
end




%% Clayton copula
theta_Clayton = 2*tau/(1-tau);

%% Gumbel copula
theta_Gumbel = 1/(1-tau);

%% Frank copula (numerical inversion)
debye2 = @(theta) integral( ...
    @(t) t./(exp(t)-1), 0, theta) ./ theta;

tau_Frank = @(theta) 1 - ...
    4/theta + 4*debye2(theta)/theta;

theta_Frank = fzero( ...
    @(theta) tau_Frank(theta)-tau, [0.01 20]);

%% Display results
fprintf('Kendall Tau = %.4f\n',tau);
fprintf('Clayton theta = %.4f\n',theta_Clayton);
fprintf('Gumbel theta  = %.4f\n',theta_Gumbel);
fprintf('Frank theta   = %.4f\n',theta_Frank);





%% Selecting optimal Archimedean Copula  based on AIC and BIC 


% Input CDF values
U = [sta_CDF_QR(:), sta_CDF_TWL(:)];

% Remove missing observations
U = U(all(isfinite(U),2),:);

% Avoid exact 0 and 1
U = min(max(U,1e-10),1-1e-10);

n = size(U,1);

% Kendall's tau
tau = corr(U(:,1),U(:,2),'Type','Kendall');

% Initial parameter estimates
theta_C = 2*tau/(1-tau);
theta_G = 1/(1-tau);

% Initial estimates
theta_initial = [theta_C; theta_G];

% Copula families
families = {'Clayton','Gumbel','Frank'};

% Results
Results = cell(length(families),6);


for i = 1:length(families)

    family = families{i};

    % Negative log-likelihood
    nll = @(theta) -sum(log(max( ...
        copulapdf(family,U,theta),realmin)));

    % Starting values
    if strcmp(family,'Clayton')
        theta0 = theta_C;
        lb = 1e-6;
        ub = Inf;

    elseif strcmp(family,'Gumbel')
        theta0 = theta_G;
        lb = 1;
        ub = Inf;

    elseif strcmp(family,'Frank')
        theta0 = 2;
        lb = 1e-6;
        ub = Inf;

    end

    % Maximum likelihood estimation
    options = optimset('Display','off');

    objective = @(x) nll(x);

    [theta_hat,fval] = fmincon(objective,theta0,...
        [],[],[],[],lb,ub,[],options);

    % Log likelihood
    logL = -fval;

    % Number of estimated parameters
    k = 1;

    % AIC and BIC
    AIC = -2*logL + 2*k;
    BIC = -2*logL + k*log(n);

    Results(i,:) = {family,theta0,theta_hat,...
                    logL,AIC,BIC};
end

% Display results
T = cell2table(Results,...
    'VariableNames',{'Copula','Initial_Theta',...
    'Estimated_Theta','LogLikelihood','AIC','BIC'});

T = sortrows(T,'AIC');

disp(T);


