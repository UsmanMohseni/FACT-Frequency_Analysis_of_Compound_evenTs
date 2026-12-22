% % bayes_lognormal.m
function[x, theta_MAP,ci95] = bayes_lognormal(data)
clc
%clear
% This program estimates the parameters of the Log-Normal distribution using the DREAM_(ZS) algorithm.
% Adapted from original code for Log-Pearson Type III distribution.

% Column 1 = water year, column 2 = annual max Q
data = load('Peak_Volume.txt');      % Please remove zeros from observed Q and ensure no repeating water years in column 1

cf  = 1;                        % Multiplication factor to convert input Q to ft^3/s 
Mj  = 2;                        % 1 for stationary, 2 for non-stationary with linear trend in mu

% Prior distributions (input MATLAB abbreviation of distribution name used in function call)
marg_prior{1,1} = 'unif'; 
marg_prior{1,2} = 'unif'; 
marg_prior{1,3} = 'unif';

% Hyper-parameters of prior distributions (input in order of use with function call)
marg_par(:,1) = [0, 0.9]';      % Lower and upper bound of uniform prior on sigma 
marg_par(:,2) = [9, 11]';     % Lower and upper bound of uniform prior on mu
marg_par(:,3) = [-0.1, 0.1]';  % Lower and upper bound of uniform prior on trend 


% DREAM_(ZS) Variables
if Mj == 1; d = 2; end          % Define number of parameters based on model
if Mj == 2; d = 3; end 
N = 3;                          % Number of Markov chains 
T = 8000;                       % Number of generations

% Create function to initialize from prior
prior_draw = @(r,d)priorln_rnd(r,d,marg_prior,marg_par); 
% Create function to compute prior density 
prior_density = @(params)priorln_pdf(params,d,marg_prior,marg_par);
% Create function to compute unnormalized posterior density 
post_density = @(params)postln_pdf(params,data,cf,Mj,prior_density);

% Call the DREAM_ZS algorithm 
[x,              p_x,          Z] = dream_zs(prior_draw,post_density,N,T,d,marg_prior,marg_par); 
%% Post Processing and Figures

% Options:
% Which mu_t for calculating return level vs. return period?
t = data(:,1) - min(data(:,1));                              % Time (in years from the start of the fitting period)
idx_mu_n = size(t,1);                                        % Calculates and plots RL vs RP for mu_t associated with t(idx_mu_n) 
                                                             % (idx_mu_n = size(t,1) for stationary distribution) 
% Which return level for density plot? 
sRP = 100;                                                   % Plots density of return level estimates for this return period

% Which return periods for output table?                      % Outputs table of return level estimates for these return periods
RP_out =[200; 100; 50; 25; 10; 5; 2]; 
% End options 

% Apply burn in (use only half of each chain) and rearrange chains to one sample 
x1 = x(round(T/2)+1:end,:,:);                                % Burn in    
p_x1 = p_x(round(T/2)+1:end,:,:); 
post_sample = reshape(permute(x1,[1 3 2]),size(x1,1)*N,d,1); % Columns are marginal posterior samples                                                           
sample_density = reshape(p_x1,size(p_x1,1)*N,1);             % Corresponding unnormalized density 

% Find MAP estimate of theta 
idx_theta_MAP = max(find(sample_density == max(sample_density))); 
theta_MAP = post_sample(idx_theta_MAP,:);                    % Most likely parameter estimate 

% Compute mu as a function of time and credible intervals  
if Mj == 1; mu_t = repmat(post_sample(:,2),1,length(t));sigma_t = repmat(post_sample(:,1),1,length(t));end  % Stationary model, mu is constant
%if Mj == 2; mu_t = repmat(post_sample(:,2),1,length(t)) + post_sample(:,3)*t';end % Non-stationary mu = f(t)
if Mj == 2
    mu_t = repmat(post_sample(:,2),1,length(t)); sigma_t = repmat(post_sample(:,1),1,length(t)) + post_sample(:,3)*data(:,4)' ;
end


MAP_mu_t = mu_t(idx_theta_MAP,:);                            % Most likely estimate of the location parameter
low_mu_t = prctile(mu_t,2.5,1);                              % 2.5 percentile of location parameter
high_mu_t = prctile(mu_t,97.5,1);                            % 97.5 percentile of location parameter

MAP_sigma_t = sigma_t(idx_theta_MAP,:);                            % Most likely estimate of the location parameter
low_sigma_t = prctile(sigma_t,2.5,1);                              % 2.5 percentile of location parameter
high_sigma_t = prctile(sigma_t,97.5,1);  

 
    ci95(1,1) = mean(low_sigma_t);
    ci95(1,2) = mean(high_sigma_t);
    ci95(2,1) = mean(low_mu_t);
    ci95(2,2) = mean(high_mu_t);


% Compute quantiles of the Log-Normal distribution 
p = 0.01:0.005:0.995;                                        % 1st - 99.5th quantile (1 - 200 year RP)
a=1;
RLs = nan(size(post_sample,1),size(p,2));
for i = 1:size(post_sample,1)                            % Compute return levels for each posterior sample
    RLs(i,:) = lognorminv(p,mu_t(i,idx_mu_n),post_sample(i,1)); 
    a = a+1;
    if a == round(size(post_sample,1)/10) || i == size(post_sample,1)
    clc
    disp(['Calculating Return Levels ' num2str(round(i/size(post_sample,1)*100)) '% complete'])
    a = 1; 
    end
end

MAP_RL = RLs(idx_theta_MAP,:);                               % Return levels associated with most likely parameter estimate
low_RL = prctile(RLs,2.5,1);                                 % 2.5 percentile of return level estimates
high_RL = prctile(RLs,97.5,1);                               % 97.5 percentile of return level estimates
    
% % Figure 1: Most likely trend in mean and confidence interval vs data
% figure
% plot(data(:,1),data(:,3).*cf,'k-')
% hold on 
% plot(data(:,1),exp(MAP_mu_t),'r-') 
% plot(data(:,1),exp(low_mu_t),'r--')
% plot(data(idx_mu_n,1),exp(MAP_mu_t(1,idx_mu_n)),'kx','linewidth',2)
% plot(data(:,1),exp(high_mu_t),'r--')
% l1 = legend('Annual Max. Q','Most Likely \mu_{\it{t}}','95% Confidence Interval','Most Likely \mu_{\it{n}}'); 
% l1.Location = 'Northwest';
% xlim([min(data(:,1)) max(data(:,1))])
% xlabel('Time (water year)'); ylabel('Q (ft^3/s)')
% grid on 
% 
% % Figure 2: Return level vs Return period plot for mu associated with year data(idx_mu_n,1)
% figure
% plot(1./(1-p),MAP_RL,'k') 
% hold on 
% plot(1./(1-p),low_RL,'k--')  
% plot(1./(1- [1:length(data)]./(length(data)+1)), sort(data(:,3)).*cf,'ro')
% plot(1./(1-p),high_RL,'k--') 
% xlabel('Return Period (years)'); ylabel('Return Level (ft^3/s)'); 
% l2 = legend('Most Likely Estimate','95% Confidence Interval',['Empirical (Assuming Stationarity from ' num2str(data(1,1)) ' - ' num2str(data(end,1)) ')'] );
% l2.Location = 'northwest'; 
% title(['Return Level vs Return Period (Assuming Stationary ' num2str(data(idx_mu_n,1)) ' Distribution)'])
% grid on 
% 
% % Figure 3: Distribution of selected return period 
% % Figure 3: Distribution of selected return period 
% idx_sRP = find(p == 1 - 1/sRP);
% 
% % Ensure min and max values are within reasonable bounds
% min_RL = max(min(RLs(:,idx_sRP)), 0); % Ensure min is not negative
% max_RL = min(max(RLs(:,idx_sRP)), 1e6); % Cap max to a reasonable upper limit
% 
% if min_RL < max_RL
%     x_RL = linspace(min_RL, max_RL, 1000); % Generate points for density estimation
% else
%     x_RL = linspace(0, 1e6, 1000); % Fallback to a default range if min and max are too close
% end
% 
% y_RL = ksdensity(RLs(:,idx_sRP), x_RL);
% 
% figure;
% plot(x_RL, y_RL, 'k');
% hold on;
% plot(low_RL(1, idx_sRP), 0, 'kx', 'linewidth', 2);
% plot(MAP_RL(1, idx_sRP), 0, 'gx', 'linewidth', 2);
% plot(high_RL(1, idx_sRP), 0, 'rx', 'linewidth', 2);
% legend('Density of Return Level Estimates', '2.5 Percentile of Estimates', 'Mode of Estimates (most likely)', '97.5 Percentile of Estimates', 'location', 'northeast');
% xlabel([num2str(sRP) ' Year Return Level in cfs (Assuming Stationary ' num2str(data(idx_mu_n,1)) ' Distribution)']);
% ylabel('Density');
% grid on;
% 
% % Output results to terminal 
% clc
% disp(['Most likely parameter estimate of ' num2str(data(idx_mu_n,1)) ' Log-Normal distribution'])
% if Mj == 1; disp(['sigma = ' num2str(theta_MAP(1,1)) ' mu = '...
%             num2str(theta_MAP(1,2))]); end
% if Mj == 2; disp(['sigma = ' num2str(theta_MAP(1,1)) ', mu = '...
%             num2str(theta_MAP(1,2)) ', trend = ' num2str(theta_MAP(1,3))]); end
% for i = 1:length(RP_out); 
% idx_p= find(p == 1 - 1./RP_out(i)); 
% table(i,1) = 1/RP_out(i);
% table(i,2) = RP_out(i);       table(i,3) = MAP_RL(1,idx_p); 
% table(i,4) = low_RL(1,idx_p); table(i,5) = high_RL(1,idx_p); 
% end
% disp(' ')
% disp(['           Return Level Estimates in cfs (Assuming Stationary ' num2str(data(idx_mu_n,1)) ' Log-Normal Distribution)'])     
% disp([num2str(data(idx_mu_n,1)) ' AEP   |      T(yrs) | Most Likely est. |   2.5 pctl. |   97.5 pctl. '])
% disp(num2str(table))
