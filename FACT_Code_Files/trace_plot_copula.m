function trace_plot_copula(para,Model_type,int_var,No)
[~,n]=size(para);
z=1;
y=1;

figure(No)

if(strcmp(Model_type(1,1),'Stationary'))
    subplot(n,2,z)
    plot(para(:,y));
    axis tight;
    xlabel('Iteration')
    ylabel('\theta')
    hold on
    z=z+1;
    subplot(n,2,z)
    hold on
    pd = fitdist(para(:,y), 'Normal'); 
    x = linspace(min(para(:,y)), max(para(:,y)), 100);
    y_fit = pdf(pd,x);
    histogram(para(:,y),100,'Normalization','pdf','FaceColor','b','EdgeColor','none');
    plot(x, y_fit, 'r', 'LineWidth', 2); % Plot the curve in red
    hold on
    xlabel('\theta')
    ylabel('Frequency')
    z=z+1;
    y=y+1;
end

if(strcmp(Model_type(1,1),'Non-Stationary Trend'))
    subplot(n,2,z)
    plot(para(:,y));
    axis tight;
    xlabel('Iteration')
    ylabel('\theta_t_0')
    hold on
    z=z+1;
    subplot(n,2,z)
    hold on
    pd = fitdist(para(:,y), 'Normal'); 
    x = linspace(min(para(:,y)), max(para(:,y)), 100);
    y_fit = pdf(pd,x);
    histogram(para(:,y),100,'Normalization','pdf','FaceColor','b','EdgeColor','none');
    plot(x, y_fit, 'r', 'LineWidth', 2); % Plot the curve in red
    hold on
    xlabel('\theta_t_0')
    ylabel('Frequency')
    z=z+1;
    y=y+1;
    subplot(n,2,z)
    plot(para(:,y));
    axis tight;
    xlabel('Iteration')
    ylabel('\theta_t_1')
    hold on
    z=z+1;
    subplot(n,2,z)
    hold on
    pd = fitdist(para(:,y), 'Normal'); 
    x = linspace(min(para(:,y)), max(para(:,y)), 100);
    y_fit = pdf(pd,x);
    histogram(para(:,y),100,'Normalization','pdf','FaceColor','b','EdgeColor','none');
    plot(x, y_fit, 'r', 'LineWidth', 2); % Plot the curve in red
    hold on
    xlabel('\theta_t_1')
    ylabel('Frequency')
    z=z+1;
    y=y+1;
end
end
