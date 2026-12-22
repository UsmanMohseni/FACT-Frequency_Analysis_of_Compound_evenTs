function[x, theta_MAP,ci95] = bayes_LPIII(data)
% clc
% clear
%This program estimates the ST and NS log-Pearson Type III
%parameters using the DREAM_(ZS) algorithm and the methods
%presented in "Predicting nonstationary flood frequencies: Evidence
%supports and updated stationarity thesis in the United States"
%Code written by Adam Luke, August 2016: aluke1@uci.edu

%column 1 = water year, column 2 = annual max Q)
data = load('Peak_Volume.txt');  %please remove zeros from observed Q
%no repeating water years in column 1
    cf  = 1;                        %multiplication factor to convert input Q to ft^3/s
    Mj  = 44;                        %1 for ST LPIII, 2...52 for NS LPIII with linear trend in mu and sigma
    y_r = 0;                        %Regional estimate of gamma (skew coefficient)
    SD_yr = 0.55;                   %Standard deviation of the regional estimate

    %Prior distributions (input MATLAB abbreviation of distribution name used in
    %function call, i.e 'norm' for normal distribution as in 'normpdf')
    marg_prior{1,1} = 'norm';
    marg_prior{1,2} = 'unif';
    marg_prior{1,3} = 'unif';
    marg_prior{1,4} = 'unif';
    marg_prior{1,5} = 'unif';
    marg_prior{1,6} = 'unif';
   
    %Hyper-parameters of prior distributions (input in order of use with
    %function call, i.e [mu, sigma] for normpdf(mu,sigma))
    marg_par(:,1) = [y_r, SD_yr]';  %mean and std of informative prior on gamma
    marg_par(:,2) = [0, 3]';        %lower and upper bound of uniform prior on scale
    marg_par(:,3) = [-1, 5]';     %lower and upper bound of uniform prior on location
    marg_par(:,4) = [-0.15, 0.15]'; %lower and upper bound of uniform prior on trend
    marg_par(:,5) = [-0.15, 0.15]'; %lower and upper bound of uniform prior on trend
    marg_par(:,6) = [-0.15, 0.15]'; %lower and upper bound of uniform prior on trend
    
    %DREAM_(ZS) Variables
    if Mj == 1; d = 3; end          %define number of parameters based on model
    if Mj == 44; d = 6; end
    N = 3;                          %number of Markov chains
    T = 8000;                       %number of generations

    %create function to initialize from prior
    prior_draw = @(r,d)prior_rnd(r,d,marg_prior,marg_par);
    %create function to compute prior density
    prior_density = @(params)prior_pdf(params,d,marg_prior,marg_par);
    %create function to compute unnormalized posterior density
    post_density = @(params)post_pdf(params,data,cf,Mj,prior_density);

    %call the DREAM_ZS algorithm
    %Markov chains | post. density | archive of past states
    [x,             p_x,          Z] = dream_zs(prior_draw,post_density,N,T,d,marg_prior,marg_par);




    %% Post Processing and Figures

    %options:
    %Which mu_t for calculating return level vs. return period? (don't change
    %for estimates corresponding ti distribution at end of record, or updated ST distribution)
    t = data(:,1) - min(data(:,1));                              %time (in years from the start of the fitting period)
    idx_mu_n = size(t,1);                                        %calculates and plots RL vs RP for mu_t associated with t(idx_mu_n)
    %(idx_mu_n = size(t,1) for uST distribution)
    %Which return level for denisty plot?
    sRP = 100;                                                   %plots density of return level estimates for this return period

    %Which return periods for output table?                      %outputs table of return level estimates for these return periods
    RP_out =[200; 100; 50; 25; 10; 5; 2];
    %end options

    %apply burn in (use only half of each chain) and rearrange chains to one sample
    x1 = x(round(T/2)+1:end,:,:);                                %burn in
    p_x1 = p_x(round(T/2)+1:end,:,:);
    post_sample = reshape(permute(x1,[1 3 2]),size(x1,1)*N,d,1); %columns are marginal posterior samples
    sample_density = reshape(p_x1,size(p_x1,1)*N,1);             %corresponding unnormalized density

    %find MAP estimate of theta
    idx_theta_MAP = max(find(sample_density == max(sample_density)));
    theta_MAP = post_sample(idx_theta_MAP,:);                    %most likely parameter estimate


    %Compute mu and scale as a function of covariate and credible intervals
    if Mj == 1; mu_t = repmat(post_sample(:,3),1,length(t)); scale_t = repmat(post_sample(:,2),1,length(t)); shape_t = repmat(post_sample(:,1),1,length(t)); end  %ST model, mu and scale is constant

    
    if Mj == 44; mu_t = repmat(post_sample(:,3),1,length(t)) + post_sample(:,4)*data(:,4)'; scale_t = repmat(post_sample(:,2),1,length(t)) + post_sample(:,5)*data(:,4)' ;shape_t = repmat(post_sample(:,1),1,length(t))+ post_sample(:,6)*data(:,4)'; end %NS mu = f(C1) & sigma =f(C1 & C2 & C3 & C4 & C5 & C6)

    
    MAP_mu_t = mu_t(idx_theta_MAP,:);                            %most likely estimate of the location parameter
    low_mu_t = prctile(mu_t,2.5,1);                              %2.5 percentile of location parameter
    high_mu_t = prctile(mu_t,97.5,1);                            %97.5 percentile of location parameter

    MAP_scale_t = scale_t(idx_theta_MAP,:);                            %most likely estimate of the scale parameter
    low_scale_t = prctile(scale_t,2.5,1);                              %2.5 percentile of scale parameter
    high_scale_t = prctile(scale_t,97.5,1);                            %97.5 percentile of scale parameter

    MAP_shape_t = shape_t(idx_theta_MAP,:);                            %most likely estimate of the scale parameter
    low_shape_t = prctile(shape_t,2.5,1);                              %2.5 percentile of scale parameter
    high_shape_t = prctile(shape_t,97.5,1);                            %97.5 percentile of scale parameter
   
    
    ci95(1,1) = mean(low_shape_t);
    ci95(1,2) = mean(high_shape_t);
    ci95(2,1) = mean(low_scale_t);
    ci95(2,2) = mean(high_scale_t);
    ci95(3,1) = mean(low_mu_t);
    ci95(3,2) = mean(high_mu_t);

    %compute quantiles of the LPIII distribution
    p = 0.01:0.005:0.995;                                        %1st - 99.5th quantile (1 - 200 year RP)
    a=1;
    RLs = nan(size(post_sample,1),size(p,2));
    for i = 1:size(post_sample,1);                               %compute return levels for each posterior sample
        RLs(i,:) = lp3inv(p,post_sample(i,1),post_sample(i,2),mu_t(i,idx_mu_n));
        a = a+1;
        if a == round(size(post_sample,1)/10) || i == size(post_sample,1);
            clc
            disp(['Calculating Return Levels ' num2str(round(i/size(post_sample,1)*100)) '% complete'])
            a = 1;
        end
    end

    MAP_RL = RLs(idx_theta_MAP,:);                               %Return levels associated with most likely parameter estimate
    low_RL = prctile(RLs,2.5,1);                                 %2.5 percentile of return level estimates
    high_RL = prctile(RLs,97.5,1);                               %97.5 percentile of return level estimates


   %  %Figure 1:  most likely trend in mean and confidence interval vs data
   %  figure
   %  plot(data(:,1),data(:,2).*cf,'k-')
   %  hold on
   %  plot(data(:,1),10.^MAP_mu_t,'r-')
   %  plot(data(:,1),10.^low_mu_t,'r--')
   %  plot(data(idx_mu_n,1),10.^MAP_mu_t(1,idx_mu_n),'kx','linewidth',2)
   %  plot(data(:,1),10.^high_mu_t,'r--')
   %  l1 = legend('Annual Max. Q','Most Likely \mu_{\it{t}}','95% Confidence Interval','Most Likely \mu_{\it{n}}');
   %  l1.Location = 'north';
   %  xlim([min(data(:,1)) max(data(:,1))])
   %  xlabel('Time (water year)'); ylabel('Q (m^3/s)')
   %  grid on
   % 
   %  %Figure 2: Return level vs Return period plot for mu associated with year data(idx_mu_n,1)
   %  figure
   %  plot(1./(1-p),MAP_RL,'k')
   %  hold on
   %  plot(1./(1-p),low_RL,'k--')
   % % plot(1./(1- [1:length(data)]./(length(data)+1)), sort(data(:,2)).*cf,'ro')
   %  plot(1./(1-p),high_RL,'k--')
   %  xlabel('Return Period (years)'); ylabel('Return Level (m^3/s)');
   %  l2 = legend('Most Likely Estimate','95% Confidence Interval',['Empirical (Assuming Stationarity from ' num2str(data(1,1)) ' - ' num2str(data(end,1)) ')'] );
   %  l2.Location = 'north';
   %  title(['Return Level vs Return Period (Assuming Stationary ' num2str(data(idx_mu_n,1)) ' Distribution)'])
   %  grid on
   % 
   %  %Figure 3: Distribution of selected return period
   %  idx_sRP = find(p == 1 - 1/sRP);
   %  x_RL = min(RLs(:,idx_sRP)):max(RLs(:,idx_sRP));
   %  y_RL = ksdensity(RLs(:,idx_sRP),x_RL);
   %  figure
   %  plot(x_RL,y_RL,'k');
   %  hold on
   %  plot(low_RL(1,idx_sRP),0,'kx','linewidth',2);
   %  plot(MAP_RL(1,idx_sRP),0,'gx','linewidth',2);
   %  plot(high_RL(1,idx_sRP),0,'rx','linewidth',2);
   %  legend('Density of Return Level Estimates','2.5 Percentile of Estimates','Mode of Estimates (most likely)','97.5 Percentile of Estimates','location','north')
   %  xlabel([num2str(sRP) ' Year Return Level in m^3/s (Assuming Stationary ' num2str(data(idx_mu_n,1)) ' Distribution)']); ylabel('Density');
   %  grid on
   % 
   %  %output results to terminal
   %  clc
   %  disp(['Most likely parameter estimate of ' num2str(data(idx_mu_n,1)) ' LPIII distribution'])
   %  if Mj == 1; disp(['skew = ' num2str(theta_MAP(1,1)) ' scale = '...
   %          num2str(theta_MAP(1,2)) ' location = ' num2str(theta_MAP(1,3))]);end
   %  if Mj == 44; disp(['skew = ' num2str(theta_MAP(1,1)) ', scale = '...
   %          num2str(theta_MAP(1,2)) ', location = '     ...
   %          num2str(theta_MAP(1,3)) ', trend_mu = ' ...
   %          num2str(theta_MAP(1,4)) ',trend_sigma = ' ...
   %          num2str(theta_MAP(1,5)) ',trend_skew = ' ...
   %          num2str(theta_MAP(1,6))]);
   % 
   %  end
   %  for i = 1:length(RP_out);
   %      idx_p= find(p == 1 - 1./RP_out(i));
   %      table(i,1) = 1/RP_out(i);
   %      table(i,2) = RP_out(i);       table(i,3) = MAP_RL(1,idx_p);
   %      table(i,4) = low_RL(1,idx_p); table(i,5) = high_RL(1,idx_p);
   %  end
   %  disp(' ')
   %  disp(['           Return Level Estimates in m^3/s (Assuming Stationary ' num2str(data(idx_mu_n,1)) ' LPIII Distribution)'])
   %  disp([num2str(data(idx_mu_n,1)) ' AEP   |      T(yrs) | Most Likely est. |   2.5 pctl. |   97.5 pctl. '])
   %  disp(num2str(table))
   %  % % 
   %  % % model selection
   %  % % log_like = sum(log(lp3pdf(X,gamma,sigma,mu)));
   %  % % Model_Selection_Matrix(i,1) =  log_like;
   %  % % Model_Selection_Matrix(i,2) = -2*(-log_like)+k*log(n);
   %  % % Model_Selection_Matrix(i,3)= -2*(-log_like)+2*k;
   %  % % Model_Selection_Matrix(i,4) = -2*(-log_like)+2*k+((2*k*(k+1))/(n-k-1));

end








