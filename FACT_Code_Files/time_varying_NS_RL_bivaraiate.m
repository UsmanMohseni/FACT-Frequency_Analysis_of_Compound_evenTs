function time_varying_NS_RL_bivaraiate(param1,param2,teta,best_fit1,best_fit2,VAR1,Years,T1)
[~,n]=size(teta);
design=ceil(prctile((1:n),95));
z = norminv(1 - 0.05 / 2);



mean_teta=mean(teta);
sd_teta=std(teta);
CI_L_teta = mean_teta - z .* sd_teta;
CI_U_teta = mean_teta + z .* sd_teta;

T=[10,40,100];
C=1-1./T;

    switch(best_fit2)
        case 'gev'
            shape=param2{1};
            scale=param2{2};
            mu=param2{3};
            
            shape=shape(:,design);
            scale=scale(:,design);
            mu=mu(:,design);
            para2=[shape scale mu];
            mean2=mean(para2);
            sd2=std(para2);
            CI_L2 = mean2 - z .* sd2;
            CI_U2 = mean2 + z .* sd2;
            A_10yr=gevinv(1-1/T1,mean(para2(:,1)),exp(mean(para2(:,2))),mean(para2(:,3)));
            CI_L_10yr=gevinv(1-1/T1,CI_L2(:,1),exp(CI_L2(:,2)),CI_L2(:,3));
            CI_U_10yr=gevinv(1-1/T1,CI_U2(:,1),exp(CI_U2(:,2)),CI_U2(:,3));

            CDF_10yr=gevcdf( A_10yr,mean(para2(:,1)),exp(mean(para2(:,2))),mean(para2(:,3)));
            CDF_CI_L_10yr=gevcdf(CI_L_10yr,CI_L2(:,1),exp(CI_L2(:,2)),CI_L2(:,3));
            CDF_CI_U_10yr=gevcdf(CI_U_10yr,CI_U2(:,1),exp(CI_U2(:,2)),CI_U2(:,3));
        case 'gp'
            shape=param2{1};
            scale=param2{2};
            para1={shape,scale}
            for i=1:2
                temp=para1{i};
                mean2(:,i)=mean(temp);
                sd2(:,i)=std(temp);
                CI_L2(:,i) = mean2(:,i) - z .* sd2(:,i);
                CI_U2(:,i) = mean2(:,i) + z .* sd2(:,i);
            end

            A_10yr=gpinv(1-1/T1,(mean2(:,1)),exp(mean2(:,2)));
            CI_L_10yr=gpinv(1-1/T1,(CI_L2(:,1)),exp(CI_L2(:,2)));
            CI_U_10yr=gpinv(1-1/T1,(CI_U2(:,1)),exp(CI_U2(:,2)));

            CDF_10yr=gpcdf(A_10yr,(mean2(:,1)),exp(mean2(:,2)));
            CDF_CI_L_10yr=gpcdf(CI_L_10yr,(CI_L2(:,1)),exp(CI_L2(:,2)));
            CDF_CI_U_10yr=gpcdf(CI_U_10yr,(CI_U2(:,1)),exp(CI_U2(:,2)));
        case 'gamma'
            shape=param2{1};
            scale=param2{2};
            para1={shape,scale}
            % shape=shape(:,design);
            % scale=scale(:,design);
            % para2=[shape scale];
            for i=1:2
                temp=para1{i};
                mean2(:,i)=mean(temp);
                sd2(:,i)=std(temp);
                CI_L2(:,i) = mean2(:,i) - z .* sd2(:,i);
                CI_U2(:,i) = mean2(:,i) + z .* sd2(:,i);
            end

            A_10yr=gaminv(1-1/T1,exp(mean2(:,1)),exp(mean2(:,2)));
            CI_L_10yr=gaminv(1-1/T1,exp(CI_L2(:,1)),exp(CI_L2(:,2)));
            CI_U_10yr=gaminv(1-1/T1,exp(CI_U2(:,1)),exp(CI_U2(:,2)));

            CDF_10yr=gamcdf(A_10yr,exp(mean2(:,1)),exp(mean2(:,2)));
            CDF_CI_L_10yr=gamcdf(CI_L_10yr,exp(CI_L2(:,1)),exp(CI_L2(:,2)));
            CDF_CI_U_10yr=gamcdf(CI_U_10yr,exp(CI_U2(:,1)),exp(CI_U2(:,2)));
        case 'lognormal'
            shape=param2{1};
            scale=param2{2};
            
            shape=shape(:,design);
            scale=scale(:,design);
            para2=[shape scale];
            mean2=mean(para2);
            sd2=std(para2);
            CI_L2 = mean2 - z .* sd2;
            CI_U2 = mean2 + z .* sd2;

            A_10yr=logninv(1-1/T1,(mean(para2(:,1))),exp(mean(para2(:,2))));
            CI_L_10yr=logninv(1-1/T1,(CI_L2(:,1)),exp(CI_L2(:,2)));
            CI_U_10yr=logninv(1-1/T1,(CI_U2(:,1)),exp(CI_U2(:,2)));

            CDF_10yr=logncdf(A_10yr,mean(para2(:,1)),exp(mean(para2(:,2))));
            CDF_CI_L_10yr=logncdf(CI_L_10yr,CI_L2(:,1),exp(CI_L2(:,2)));
            CDF_CI_U_10yr=logncdf(CI_U_10yr,CI_U2(:,1),exp(CI_U2(:,2)));
    end

% switch(best_fit2)
%         case 'gev'
%             shape=param2{1};
%             scale=param2{2};
%             mu=param2{3};
% 
%             shape=shape(:,design);
%             scale=scale(:,design);
%             mu=mu(:,design);
%             para2=[shape scale mu];
%             mean2=mean(para2);
%             sd2=std(para2);
%             CI_L2 = mean2 - z .* sd2;
%             CI_U2 = mean2 + z .* sd2;
%             A_10yr=gevinv(1,mean(para2(:,1)),exp(mean(para2(:,2))),mean(para2(:,3)));
%             CI_L_10yr=gevinv(1,CI_L2(:,1),exp(CI_L2(:,2)),CI_L2(:,3));
%             CI_U_10yr=gevinv(1,CI_U2(:,1),exp(CI_U2(:,2)),CI_U2(:,3));
% 
%             CDF_10yr=gevcdf( A_10yr,mean(para2(:,1)),exp(mean(para2(:,2))),mean(para2(:,3)));
%             CDF_CI_L_10yr=gevcdf(CI_L_10yr,CI_L2(:,1),exp(CI_L2(:,2)),CI_L2(:,3));
%             CDF_CI_U_10yr=gevcdf(CI_U_10yr,CI_U2(:,1),exp(CI_U2(:,2)),CI_U2(:,3));
%         case 'gp'
%             shape=param2{1};
%             scale=param2{2};
% 
%             shape=shape(:,design);
%             scale=scale(:,design);
%             para2=[shape scale];
%             mean2=mean(para2);
%             sd2=std(para2);
%             CI_L2 = mean2 - z .* sd2;
%             CI_U2 = mean2 + z .* sd2;
%             A_10yr=gpinv(1,mean(para2(:,1)),exp(mean(para2(:,2))));
%             CI_L_10yr=gpinv(1,CI_L2(:,1),exp(CI_L2(:,2)));
%             CI_U_10yr=gpinv(1,CI_U2(:,1),exp(CI_U2(:,2)));
% 
%             CDF_10yr=gpcdf(A_10yr,mean(para2(:,1)),exp(mean(para2(:,2))));
%             CDF_CI_L_10yr=gpcdf(CI_L_10yr,CI_L2(:,1),exp(CI_L2(:,2)));
%             CDF_CI_U_10yr=gpcdf(CI_U_10yr,CI_U2(:,1),exp(CI_U2(:,2)));
%         case 'gamma'
%             shape=param2{1};
%             scale=param2{2};
% 
%             shape=shape(:,design);
%             scale=scale(:,design);
%             para2=[shape scale];
%             mean2=mean(para2);
%             sd2=std(para2);
%             CI_L2 = mean2 - z .* sd2;
%             CI_U2 = mean2 + z .* sd2;
% 
%             A_10yr=gaminv(1,exp(mean(para2(:,1))),exp(mean(para2(:,2))));
%             CI_L_10yr=gaminv(1,exp(CI_L2(:,1)),exp(CI_L2(:,2)));
%             CI_U_10yr=gaminv(1,exp(CI_U2(:,1)),exp(CI_U2(:,2)));
% 
%             CDF_10yr=gamcdf(A_10yr,exp(mean(para2(:,1))),exp(mean(para2(:,2))));
%             CDF_CI_L_10yr=gamcdf(CI_L_10yr,exp(CI_L2(:,1)),exp(CI_L2(:,2)));
%             CDF_CI_U_10yr=gamcdf(CI_U_10yr,exp(CI_U2(:,1)),exp(CI_U2(:,2)));
%         case 'lognormal'
%             shape=param2{1};
%             scale=param2{2};
% 
%             shape=shape(:,design);
%             scale=scale(:,design);
%             para2=[shape scale];
%             mean2=mean(para2);
%             sd2=std(para2);
%             CI_L2 = mean2 - z .* sd2;
%             CI_U2 = mean2 + z .* sd2;
% 
%             A_10yr=gaminv(1,(mean(para2(:,1))),exp(mean(para2(:,2))));
%             CI_L_10yr=gaminv(1,(CI_L2(:,1)),exp(CI_L2(:,2)));
%             CI_U_10yr=gaminv(1,(CI_U2(:,1)),exp(CI_U2(:,2)));
% 
%             CDF_10yr=logncdf(A_10yr,mean(para2(:,1)),exp(mean(para2(:,2))));
%             CDF_CI_L_10yr=logncdf(CI_L_10yr,CI_L2(:,1),exp(CI_L2(:,2)));
%             CDF_CI_U_10yr=logncdf(CI_U_10yr,CI_U2(:,1),exp(CI_U2(:,2)));
%     end
    
    for j=1:1:length(C)
        for i=1:1:n
             fun = @(CDF1) (exp(-mean_teta(i)*CDF1)-1)*exp(-mean_teta(i)*CDF_10yr(i))/((exp(-CDF_10yr(i)*mean_teta(i))-1)*(exp(-mean_teta(i)*CDF1)-1)+(exp(-mean_teta(i))-1))-C(j);  % Define the function
            % fun = @(CDF1) ((exp(-mean_teta(i)*CDF1)-1)*exp(-mean_teta(i)*1))/((exp(-1*mean_teta(i))-1)*(exp(-mean_teta(i)*CDF1)-1)+(exp(-mean_teta(i))-1))-C(j);

            I0 = 0;  % Initial guess for z
            CDF1_mean(j,i) =fzero(fun, I0);
        end
    end

    for j=1:1:length(C)
        for i=1:1:n
            fun = @(CDF1) (exp(-CI_L_teta(i)*CDF1)-1)*exp(-CI_L_teta(i)*CDF_CI_L_10yr(i))/((exp(-CDF_CI_L_10yr(i)*CI_L_teta(i))-1)*(exp(-CI_L_teta(i)*CDF1)-1)+(exp(-CI_L_teta(i))-1))-C(j);  % Define the function
            
            
            I0 = 0;  % Initial guess for z
            CI_L_CDF1(j,i) =fzero(fun, I0);
        end
    end

    for j=1:1:length(C)
        for i=1:1:n
            fun = @(CDF1) (exp(-CI_U_teta(i)*CDF1)-1)*exp(-CI_U_teta(i)*CDF_CI_U_10yr(i))/((exp(-CDF_CI_U_10yr(i)*CI_U_teta(i))-1)*(exp(-CI_U_teta(i)*CDF1)-1)+(exp(-CI_U_teta(i))-1))-C(j);  % Define the function
            I0 = 0;  % Initial guess for z
            CI_U_CDF1(j,i) =fzero(fun, I0);
        end
    end

    switch(best_fit1)
        case 'gev'
            shape1=param1{1};
            scale1=param1{2};
            mu1=param1{3};
            
            para2={shape1 scale1 mu1};
            for i=1:3
                temp=para2{i};
                mean1(:,i)=mean(temp);
                sd1(:,i)=std(temp);
                CI_L1(:,i) = mean1(:,i) - z .* sd1(:,i);
                CI_U1(:,i) = mean1(:,i) + z .* sd1(:,i);
            end
        for i=1:3
            var2(i,:)=gevinv(CDF1_mean(i,:),mean1(:,1)',exp(mean1(:,2))',mean1(:,3)');
            var2(i,:)=gevinv(CI_L_CDF1(i,:),CI_L1(:,1)',exp(CI_L1(:,2))',CI_L1(:,3)');
            var2(i,:)=gevinv(CI_U_CDF1(i,:),CI_U1(:,1)',exp(CI_U1(:,2))',CI_U1(:,3)');
        end
        case 'gp'
            shape1=param1{1};
            scale1=param1{2};
            
            para2={shape1 scale1};
            for i=1:2
                temp=para2{i};
                mean1(:,i)=mean(temp);
                sd1(:,i)=std(temp);
                CI_L1(:,i) = mean1(:,i) - z .* sd1(:,i);
                CI_U1(:,i) = mean1(:,i) + z .* sd1(:,i);
            end

            for i=1:3
                var2(i,:)=gpinv(CDF1_mean(i,:),(mean1(:,1))',exp(mean1(:,2))');
                var2_CI_L(i,:)=gpinv(CI_L_CDF1(i,:),(CI_L1(:,1))',exp(CI_L1(:,2)'));
                var2_CI_U(i,:)=gpinv(CI_U_CDF1(i,:),(CI_U1(:,1))',exp(CI_U1(:,2)'));
            end
        case 'gamma'
            shape1=param1{1};
            scale1=param1{2};
            
            para2={shape1 scale1};
            for i=1:2
                temp=para2{i};
                mean1(:,i)=mean(temp);
                sd1(:,i)=std(temp);
                CI_L1(:,i) = mean1(:,i) - z .* sd1(:,i);
                CI_U1(:,i) = mean1(:,i) + z .* sd1(:,i);
            end
            for i=1:3
                var2(i,:)=gaminv(CDF1_mean(i,:),exp(mean1(:,1))',exp(mean1(:,2))');
                var2_CI_L(i,:)=gaminv(CI_L_CDF1(i,:),exp(CI_L1(:,1))',exp(CI_L1(:,2)'));
                var2_CI_U(i,:)=gaminv(CI_U_CDF1(i,:),exp(CI_U1(:,1))',exp(CI_U1(:,2)'));
            end
        case 'lognormal'
            shape1=param1{1};
            scale1=param1{2};
            
            para2={shape1 scale1};
            for i=1:2
                temp=para2{i};
                mean1(:,i)=mean(temp);
                sd1(:,i)=std(temp);
                CI_L1(:,i) = mean1(:,i) - z .* sd1(:,i);
                CI_U1(:,i) = mean1(:,i) + z .* sd1(:,i);
            end
            for i=1:3
                var2(i,:)=logninv(CDF1_mean(i,:),(mean1(:,1))',exp(mean1(:,2))');
                var2_CI_L(i,:)=logninv(CI_L_CDF1(i,:),(CI_L1(:,1))',exp(CI_L1(:,2)'));
                var2_CI_U(i,:)=logninv(CI_U_CDF1(i,:),(CI_U1(:,1))',exp(CI_U1(:,2)'));
            end
    end
COLORS=[0.5 0 0;0 0.5 0;0.9290 0.6940 0.1250];
band_color=[1 0.7 0.7; 0.7 1 0.7;1 1 0.7];

nexttile;

       

        fill([Years',fliplr(Years')],[var2_CI_L(1,:),fliplr(var2_CI_U(1,:))],band_color(1,:),'edgecolor','none')
             hold on
           
        plot(Years,var2(1,:),'Color',COLORS(1,:),'LineWidth',2)
            hold on


        fill([Years',fliplr(Years')],[var2_CI_L(2,:),fliplr(var2_CI_U(2,:))],band_color(2,:),'edgecolor','none')
             hold on

            plot(Years,var2(2,:),'Color',COLORS(2,:),'LineWidth',2)
            hold on

          
        fill([Years',fliplr(Years')],[var2_CI_L(3,:),fliplr(var2_CI_U(3,:))],band_color(3,:),'edgecolor','none')
             hold on

            plot(Years,var2(3,:),'color',COLORS(3,:),'LineWidth',2)
            hold on

        
            plot(Years,VAR1,'blue','LineWidth',3)
        hold on

end
