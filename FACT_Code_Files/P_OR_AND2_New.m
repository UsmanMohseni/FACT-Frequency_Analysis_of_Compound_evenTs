function [Median_RP_OR,Lower_RP_OR,Upper_RP_OR,...
          Median_RP_AND,Lower_RP_AND,Upper_RP_AND,...
          Median_F1111,Median_F2222,...
          Median_st_RP_OR,Median_st_RP_AND,...
          Median_st_F1111,Median_st_F2222,...
          Median_RP_OR1,Median_RP_AND1,...
          Median_st_RP_OR1,Median_st_RP_AND1] = ...
P_OR_AND2_New(var1,var2,teta,st_teta,...
              params1,params2,...
              st_params1,st_params2,...
              Time,labelvar1,labelvar2,...
              labelvar3,labelvar4,...
              best_fit1,best_fit2,no)
X = ceil(prctile(Time,95));

nSamples = size(teta,1);

RP_OR_post     = zeros(100,100,nSamples);
RP_AND_post    = zeros(100,100,nSamples);

st_RP_OR_post  = zeros(100,100,nSamples);
st_RP_AND_post = zeros(100,100,nSamples);

%% Return level grids

F1111_post = zeros(100,100,nSamples);
F2222_post = zeros(100,100,nSamples);

st_F1111_post = zeros(100,100,nSamples);
st_F2222_post = zeros(100,100,nSamples);

%% Data return periods

RP_OR1_post = zeros(length(var1),length(var1),nSamples);
RP_AND1_post = zeros(length(var1),length(var1),nSamples);

st_RP_OR1_post = zeros(length(var1),length(var1),nSamples);
st_RP_AND1_post = zeros(length(var1),length(var1),nSamples);

for j = 1:nSamples

    theta    = teta(j,X);
    st_theta = st_teta(j,X);

    F1 = linspace(0.01,0.99,100);
    F2 = linspace(0.01,0.99,100);

    VAR1 = var1;
    VAR2 = var2;



     switch best_fit1
         case 'gev'

    %% Nonstationary parameters

    shape1 = params1{1}(j,X);
    scale1 = exp(params1{2}(j,X));
    mu1    = params1{3}(j,X);

    %% Stationary parameters

    st_shape1 = st_params1{1}(j,X);
    st_scale1 = exp(st_params1{2}(j,X));
    st_mu1    = st_params1{3}(j,X);

    %% Data CDF

    f1 = gevcdf(var1',shape1,scale1,mu1);

    st_f1 = gevcdf(var1',st_shape1,st_scale1,st_mu1);

    %% Return Level Grid

    F111 = gevinv(F1,shape1,scale1,mu1);

    st_F111 = gevinv(F1,st_shape1,st_scale1,st_mu1);
          
        case 'gp'
            shape1 = params1{1};
            scale_t1 = params1{2};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));

           


            

            f1=gpcdf((var1)',shape1,exp(scale_t1));
            
            st_f1=gpcdf((var1)',st_shape1,exp(st_scale_t1));
          
            F111=gpinv(F1,shape1,exp(scale_t1));
            

            st_F111=gpinv(F1,st_shape1,exp(st_scale_t1));
           
         case 'lognormal'

    %% Nonstationary parameters

    mu1    = params1{1}(j,X);
    sigma1 = exp(params1{2}(j,X));

    %% Stationary parameters

    st_mu1    = st_params1{1}(j,X);
    st_sigma1 = exp(st_params1{2}(j,X));

    %% Data CDF

    f1 = logncdf(var1',mu1,sigma1);

    st_f1 = logncdf(var1',st_mu1,st_sigma1);

    %% Return Level Grid

    F111 = logninv(F1,mu1,sigma1);

    st_F111 = logninv(F1,st_mu1,st_sigma1);

         case 'ev'
          shape1 = params1{1};
            scale_t1 = params1{2};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));

          
            
            
            f1=evcdf((var1)',shape1,exp(scale_t1));
           

            st_f1=evcdf((var1)',st_shape1,exp(st_scale_t1));
            
            
            F111=evinv(F1,shape1,exp(scale_t1));
            

            st_F111=evinv(F1,st_shape1,exp(st_scale_t1));

        case 'normal'
          shape1 = params1{1};
            scale_t1 = params1{2};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));

          
            
            
            f1=normcdf((var1)',shape1,exp(scale_t1));
           

            st_f1=normcdf((var1)',st_shape1,exp(st_scale_t1));
            
            
            F111=norminv(F1,shape1,exp(scale_t1));
            

            st_F111=norminv(F1,st_shape1,exp(st_scale_t1));
         
        case 'gamma'
            shape1 = params1{1};
            scale_t1 = params1{2};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));
           

            
            

            f1=gamcdf((var1)',exp(shape1),exp(scale_t1));
           
            st_f1=gamcdf((var1)',exp(st_shape1),exp(st_scale_t1));

            F111=gaminv(F1,exp(shape1),exp(scale_t1));
           
            st_F111=gaminv(F1,exp(st_shape1),exp(st_scale_t1));

         case 'weibull'
            shape1 = params1{1};
            scale_t1 = params1{2};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));
           

            
            

            f1=wblcdf((var1)',exp(shape1),exp(scale_t1));
           
            st_f1=wblcdf((var1)',exp(st_shape1),exp(st_scale_t1));

            F111=wblinv(F1,exp(shape1),exp(scale_t1));
           
            st_F111=wblinv(F1,exp(st_shape1),exp(st_scale_t1));
          
     end


      switch best_fit2
          case 'gev'

    shape2 = params2{1}(j,X);
    scale2 = exp(params2{2}(j,X));
    mu2    = params2{3}(j,X);

    st_shape2 = st_params2{1}(j,X);
    st_scale2 = exp(st_params2{2}(j,X));
    st_mu2    = st_params2{3}(j,X);

    f2 = gevcdf(var2',shape2,scale2,mu2);

    st_f2 = gevcdf(var2',st_shape2,st_scale2,st_mu2);

    F222 = gevinv(F2,shape2,scale2,mu2);

    st_F222 = gevinv(F2,st_shape2,st_scale2,st_mu2);

        case 'gp'
       

            shape2 = params2{1};
            scale_t2 = params2{2};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            
            

          
            f2=gpcdf((var2)',shape2,exp(scale_t2));

         
            st_f2=gpcdf((var2)',st_shape2,exp(st_scale_t2));
            
            F222=gpinv(F2,shape2,exp(scale_t2));

          
            st_F222=gpinv(F2,st_shape2,exp(st_scale_t2));

          case 'lognormal'

    mu2    = params2{1}(j,X);
    sigma2 = exp(params2{2}(j,X));

    st_mu2    = st_params2{1}(j,X);
    st_sigma2 = exp(st_params2{2}(j,X));

    f2 = logncdf(var2',mu2,sigma2);

    st_f2 = logncdf(var2',st_mu2,st_sigma2);

    F222 = logninv(F2,mu2,sigma2);

    st_F222 = logninv(F2,st_mu2,st_sigma2);
             case 'normal'
       
            shape2 = params2{1};
            scale_t2 = params2{2};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            
            

          
            f2=normcdf((var2)',shape2,exp(scale_t2));

       
            st_f2=normcdf((var2)',st_shape2,exp(st_scale_t2));
            
           
            F222=norminv(F2,shape2,exp(scale_t2));

         
            st_F222=norminv(F2,st_shape2,exp(st_scale_t2));

            
          case 'ev'
       
            shape2 = params2{1};
            scale_t2 = params2{2};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            
            

          
            f2=evcdf((var2)',shape2,exp(scale_t2));

       
            st_f2=evcdf((var2)',st_shape2,exp(st_scale_t2));
            
           
            F222=evinv(F2,shape2,exp(scale_t2));

         
            st_F222=evinv(F2,st_shape2,exp(st_scale_t2));

        case 'gamma'
           

                 shape2 = params2{1};
            scale_t2 = params2{2};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            
            
            

           
            f2=gamcdf((var2)',exp(shape2),exp(scale_t2));

          
            st_f2=gamcdf((var2)',exp(st_shape2),exp(st_scale_t2));
            
            
            F222=gaminv(F2,exp(shape2),exp(scale_t2));

          
            st_F222=gaminv(F2,exp(st_shape2),exp(st_scale_t2));


          case 'weibull'
           

            shape2 = params2{1};
            scale_t2 = params2{2};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            
            
            

           
            f2=wblcdf((var2)',exp(shape2),exp(scale_t2));

          
            st_f2=wblcdf((var2)',exp(st_shape2),exp(st_scale_t2));
            
            
            F222=wblinv(F2,exp(shape2),exp(scale_t2));

          
            st_F222=wblinv(F2,exp(st_shape2),exp(st_scale_t2));
     end




    %% plotting NSRL for data
    f1(f1==1)=0.99;
    f2(f2==1)=0.99; 
    [f11, f22]=meshgrid(f1,f2);
  
    joint1=copulacdf('Frank',[f11(:) f22(:)], theta);
    joint1_1=reshape(joint1,length(var1),length(var1));
    P11=1-joint1_1;
    P22=1-f11-f22+joint1_1;

    RP_OR1=1./P11;
    RP_AND1=1./P22;

    RP_OR1_post(:,:,j) = RP_OR1;
    RP_AND1_post(:,:,j) = RP_AND1;



%% plotting SRL for data
     
    [st_f11, st_f22]=meshgrid(st_f1,st_f2);
      
    st_joint1=copulacdf('Frank',[st_f11(:) st_f22(:)], st_theta);
    st_joint1_1=reshape(st_joint1,length(var1),length(var1));
  
    st_P11=1-st_joint1_1;
    st_P22=1-st_f11-st_f22+st_joint1_1;

    st_RP_OR1=1./st_P11;
    st_RP_AND1=1./st_P22;

    st_RP_OR1_post(:,:,j) = st_RP_OR1;
    st_RP_AND1_post(:,:,j) = st_RP_AND1;

%% plotting NSRL mesh
    
     [F11, F22]=meshgrid(sort(F1),sort(F2));
     
    joint=copulacdf('Frank',[F11(:) F22(:)], theta);
    
    [F1111, F2222]=meshgrid(F111,F222);
    F1111_post(:,:,j) = F1111;
    F2222_post(:,:,j) = F2222;

    joint_1=reshape(joint,length(F1),length(F1));
        P1=1-joint_1;
        P2=1-F11-F22+joint_1;


        RP_OR=1./P1;
        RP_AND=1./P2;

        RP_OR_post(:,:,j)    = RP_OR;
        RP_AND_post(:,:,j)   = RP_AND;

 %% plotting SRL mesh

     st_joint=copulacdf('Frank',[F11(:) F22(:)], st_theta);
   
    [st_F1111, st_F2222]=meshgrid(st_F111,st_F222);
    st_F1111_post(:,:,j) = st_F1111;
    st_F2222_post(:,:,j) = st_F2222;
    st_joint_1=reshape(st_joint,length(F1),length(F1));
        st_P1=1-st_joint_1;
        st_P2=1-F11-F22+st_joint_1;


        st_RP_OR=1./st_P1;
        st_RP_AND=1./st_P2;

        st_RP_OR_post(:,:,j) = st_RP_OR;
        st_RP_AND_post(:,:,j)= st_RP_AND;

end

Median_RP_OR    = median(RP_OR_post,3);
Lower_RP_OR     = prctile(RP_OR_post,5,3);
Upper_RP_OR     = prctile(RP_OR_post,95,3);

Median_RP_AND   = median(RP_AND_post,3);
Lower_RP_AND    = prctile(RP_AND_post,5,3);
Upper_RP_AND    = prctile(RP_AND_post,95,3);

Median_st_RP_OR  = median(st_RP_OR_post,3);
Median_st_RP_AND = median(st_RP_AND_post,3);

%% Bayesian median return-level grids

Median_F1111 = median(F1111_post,3);
Median_F2222 = median(F2222_post,3);

Median_st_F1111 = median(st_F1111_post,3);
Median_st_F2222 = median(st_F2222_post,3);

%% Bayesian median return periods of observations

Median_RP_OR1 = median(RP_OR1_post,3);
Median_RP_AND1 = median(RP_AND1_post,3);

Median_st_RP_OR1 = median(st_RP_OR1_post,3);
Median_st_RP_AND1 = median(st_RP_AND1_post,3);

%% ========================================================================
% Plot: Bayesian Median NSRL Mesh (OR)
%% ========================================================================

% nexttile
% 
% surf(Median_F1111, Median_F2222, Median_RP_OR,...
%     'EdgeColor',[0.2 0.6 0.8],...
%     'LineWidth',0.1,...
%     'FaceAlpha',0.2,...
%     'FaceColor',[0.2 0.6 0.8],...
%     'EdgeAlpha',0.3);
% 
% grid on
% xlim([0 max(Median_F1111(:))]);
% ylim([0 max(Median_F2222(:))]);
% 
% xlabel(labelvar1,...
%     'FontName','Times New Roman',...
%     'FontSize',10,...
%     'FontWeight','bold');
% 
% ylabel(labelvar2,...
%     'FontName','Times New Roman',...
%     'FontSize',10,...
%     'FontWeight','bold');
% 
% zlabel({'Return Period';labelvar3},...
%     'FontName','Times New Roman',...
%     'FontSize',10,...
%     'FontWeight','bold');
% 
% if no==1
%     title("'OR' Condition",...
%         'FontName','Times New Roman',...
%         'FontSize',12,...
%         'FontWeight','bold');
% end
% 
% hold on
% 
% plot3(VAR1,VAR2,diag(Median_RP_OR1),...
%     'o',...
%     'MarkerFaceColor',[0.85 0.10 0.10],...
%     'MarkerEdgeColor','k',...
%     'MarkerSize',6);
% 
% plot3(VAR1,VAR2,diag(Median_st_RP_OR1),...
%     'd',...
%     'MarkerFaceColor',[0.2 0.2 0.2],...
%     'MarkerEdgeColor','w',...
%     'MarkerSize',6);
% 
% if no==3
%     legend("",...
%         "Nonstationary RP (Median)",...
%         "Stationary RP (Median)",...
%         'FontName','Times New Roman',...
%         'FontSize',12,...
%         'Location','southoutside',...
%         'Orientation','horizontal');
% end
% 
% box on
% 
% 
% %% ========================================================================
% % Plot: Bayesian Median NSRL Mesh (AND)
% %% ========================================================================
% 
% nexttile
% 
% surf(Median_F1111, Median_F2222, Median_RP_AND,...
%     'EdgeColor',[0.2 0.6 0.8],...
%     'LineWidth',0.1,...
%     'FaceAlpha',0.2,...
%     'FaceColor',[0.2 0.6 0.8],...
%     'EdgeAlpha',0.3);
% 
% grid on
% xlim([0 max(Median_F1111(:))]);
% ylim([0 max(Median_F2222(:))]);
% 
% xlabel(labelvar1,...
%     'FontName','Times New Roman',...
%     'FontSize',10,...
%     'FontWeight','bold');
% 
% ylabel(labelvar2,...
%     'FontName','Times New Roman',...
%     'FontSize',10,...
%     'FontWeight','bold');
% 
% zlabel({'Return Period';labelvar4},...
%     'FontName','Times New Roman',...
%     'FontSize',10,...
%     'FontWeight','bold');
% 
% if no==1
%     title("'AND' Condition",...
%         'FontName','Times New Roman',...
%         'FontSize',12,...
%         'FontWeight','bold');
% end
% 
% hold on
% 
% plot3(VAR1,VAR2,diag(Median_RP_AND1),...
%     'o',...
%     'MarkerFaceColor',[0.85 0.10 0.10],...
%     'MarkerEdgeColor','k',...
%     'MarkerSize',6);
% 
% plot3(VAR1,VAR2,diag(Median_st_RP_AND1),...
%     'd',...
%     'MarkerFaceColor',[0.2 0.2 0.2],...
%     'MarkerEdgeColor','w',...
%     'MarkerSize',6);
% 
% if no==3
%     legend("",...
%         "Nonstationary RP (Median)",...
%         "Stationary RP (Median)",...
%         'FontName','Times New Roman',...
%         'FontSize',12,...
%         'Location','southoutside',...
%         'Orientation','horizontal');
% end
% 
% box on

end


