function [RP_OR,RP_AND,F1111,F2222,st_RP_OR,st_RP_AND,st_F1111,st_F2222]=P_OR_AND_Trivariate(var1,var2,teta,st_teta,params1,params2,st_params1,st_params2,Time,labelvar1,labelvar2,labelvar3,labelvar4,best_fit1,best_fit2,no,no1,Scenario,CopulaType)
if nargin < 18, Scenario = {'OR','AND'}; end   % OR / AND scenario (Window IV)
doOR = any(strcmp(Scenario,'OR'));  doAND = any(strcmp(Scenario,'AND'));
if nargin < 19, CopulaType = 'Frank'; end   % copula chosen in Window V
     X=ceil(prctile(Time,95));
   
     teta=mean(teta(:,X));
     st_teta=mean(st_teta(:,X));
     F1=linspace(0.01,0.99,100);
     F2=linspace(0.01,0.99,100);
VAR1=var1;
VAR2=var2;

% fprintf('\nFirst variable: %s\n', labelvar1);
% fprintf('Observed precipitation range: %.2f – %.2f\n', ...
%     min(var1), max(var1));
% 
% fprintf('99.9th percentile of fitted distribution: %.2f\n', ...
%     max(F111));
% 
% fprintf('Current surface X-axis maximum: %.2f\n', ...
%     max(F1111(:)));

     switch best_fit1
        case 'gev'
            shape1 = params1{1};
            scale_t1 = params1{2};
            mu_t1 = params1{3};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));
            mu_t1 = mean(mu_t1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_mu_t1 = st_params1{3};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));
            st_mu_t1 = mean(st_mu_t1(:, X));

          
            

            f1=gevcdf((var1)',shape1,exp(scale_t1),mu_t1);
           
            st_f1=gevcdf((var1)',st_shape1,exp(st_scale_t1),st_mu_t1);
           
            
            F111=gevinv(F1,shape1,exp(scale_t1),mu_t1);
           

            st_F111=gevinv(F1,st_shape1,exp(st_scale_t1),st_mu_t1);
          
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
          shape1 = params1{1};
            scale_t1 = params1{2};
            scale_t1 = mean(scale_t1(:, X));
            shape1 = mean(shape1(:, X));

            

            st_shape1 = st_params1{1};
            st_scale_t1 = st_params1{2};
            st_scale_t1 =  mean(st_scale_t1(:, X));
            st_shape1 =  mean(st_shape1(:, X));

          
            
            
            f1=logncdf((var1)',shape1,exp(scale_t1));
           

            st_f1=logncdf((var1)',st_shape1,exp(st_scale_t1));
            
            
            F111=logninv(F1,shape1,exp(scale_t1));
            

            st_F111=logninv(F1,st_shape1,exp(st_scale_t1));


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
           

            shape2 = params2{1};
            scale_t2 = params2{2};
            mu_t2 = params2{3};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));
            mu_t2 = mean(mu_t2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_mu_t2 = st_params2{3};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            st_mu_t2 = mean(st_mu_t2(:, X));
            

          
            f2=gevcdf((var2)',shape2,exp(scale_t2),mu_t2);

          
            st_f2=gevcdf((var2)',st_shape2,exp(st_scale_t2),st_mu_t2);
            
         
            F222=gevinv(F2,shape2,exp(scale_t2),mu_t2);

        
            st_F222=gevinv(F2,st_shape2,exp(st_scale_t2),st_mu_t2);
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
       
                shape2 = params2{1};
            scale_t2 = params2{2};
            scale_t2 = mean(scale_t2(:, X));
            shape2 = mean(shape2(:, X));


            st_shape2 = st_params2{1};
            st_scale_t2 = st_params2{2};
            st_scale_t2 =  mean(st_scale_t2(:, X));
            st_shape2 =  mean(st_shape2(:, X));
            
            

          
            f2=logncdf((var2)',shape2,exp(scale_t2));

       
            st_f2=logncdf((var2)',st_shape2,exp(st_scale_t2));
            
           
            F222=logninv(F2,shape2,exp(scale_t2));

         
            st_F222=logninv(F2,st_shape2,exp(st_scale_t2));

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
  
    % joint1=copulacdf('Frank',[f11(:) f22(:)], teta);
    joint1=copulacdf(CopulaType,[f11(:) f22(:)], teta);
    joint1_1=reshape(joint1,length(var1),length(var1));
    P11=1-joint1_1;
    P22=1-f11-f22+joint1_1;

    RP_OR1=1./P11;
    RP_AND1=1./P22;

%% plotting SRL for data
     
    [st_f11, st_f22]=meshgrid(st_f1,st_f2);
      
    % st_joint1=copulacdf('Frank',[st_f11(:) st_f22(:)], st_teta);
    st_joint1=copulacdf(CopulaType,[st_f11(:) st_f22(:)], st_teta);
    st_joint1_1=reshape(st_joint1,length(var1),length(var1));
  
    st_P11=1-st_joint1_1;
    st_P22=1-st_f11-st_f22+st_joint1_1;

    st_RP_OR1=1./st_P11;
    st_RP_AND1=1./st_P22;

%% plotting NSRL mesh
    
     [F11, F22]=meshgrid(sort(F1),sort(F2));
     
    % joint=copulacdf('Frank',[F11(:) F22(:)], teta);
    joint=copulacdf(CopulaType,[F11(:) F22(:)], teta);
    
    [F1111, F2222]=meshgrid(F111,F222);
    joint_1=reshape(joint,length(F1),length(F1));
        P1=1-joint_1;
        P2=1-F11-F22+joint_1;


        RP_OR=1./P1;
        RP_AND=1./P2;
 %% plotting SRL mesh

     % st_joint=copulacdf('Frank',[F11(:) F22(:)], st_teta);
     st_joint=copulacdf(CopulaType,[F11(:) F22(:)], st_teta);
   
    [st_F1111, st_F2222]=meshgrid(st_F111,st_F222);
    st_joint_1=reshape(st_joint,length(F1),length(F1));
        st_P1=1-st_joint_1;
        st_P2=1-F11-F22+st_joint_1;


        st_RP_OR=1./st_P1;
        st_RP_AND=1./st_P2;



%% Plot: NSRL Mesh (Return Period with 'OR')
if doOR

nexttile


surf(F1111, F2222, RP_OR, ...
    'EdgeColor', [0.2, 0.6, 0.8], ...  % Set a custom edge color (blue-green shade)
    'LineWidth', 0.1, ...              % Thicker edges for visibility
    'FaceAlpha', 0.2, ...                % Hollow mesh (transparent face)
    'FaceColor', [0.2, 0.6, 0.8],...
    'EdgeAlpha',0.3);              % No face color

grid on;
xlim([0, max(F1111(:))]);
ylim([0, max(F2222(:))]);

xlabel(labelvar1, 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(labelvar2, 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold');
zlabel({'Joint Return Period';labelvar3}, 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold');
if(no == 2)
    title("'OR' Condition", 'FontName', 'Times New Roman', 'FontSize', 13, 'FontWeight', 'bold');
end

hold on;
plot3(VAR1, VAR2, diag(RP_OR1), 'o', ...
    'MarkerFaceColor', [0.85, 0.1, 0.1], 'MarkerSize', 6, 'MarkerEdgeColor', 'k');
plot3(VAR1, VAR2, diag(st_RP_OR1), 'd', ...
    'MarkerFaceColor', [0.2, 0.2, 0.2], 'MarkerSize', 6, 'MarkerEdgeColor', 'w');
if(no1 == 1)
    legend("", "Non-stationary JRP", "Stationary JRP", ...
        'FontName', 'Times New Roman', 'FontSize', 11, 'Location', 'southoutside', 'Orientation', 'horizontal','box','off');
    box off;
end

end
%% Plot: NSRL Mesh (Return Period with 'AND')
if doAND
nexttile
surf(F1111, F2222, RP_AND, ...
    'EdgeColor', [0.2, 0.6, 0.8], ...  % Custom edge color (reddish shade)
    'LineWidth', 0.1, ...              % Thicker edges for clarity
    'FaceAlpha', 0.2, ...                % Hollow mesh (no face)
    'FaceColor', [0.2, 0.6, 0.8],...
    'EdgeAlpha',0.3);              % No colormap

grid on;
xlim([0, max(F1111(:))]);
ylim([0, max(F2222(:))]);

xlabel(labelvar1, 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(labelvar2, 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold');
zlabel({'Joint Return Period';labelvar4}, 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold');
if(no == 2)
    title("'AND' Condition", 'FontName', 'Times New Roman', 'FontSize', 13, 'FontWeight', 'bold');
end

hold on;
plot3(VAR1, VAR2, diag(RP_AND1), 'o', ...
    'MarkerFaceColor', [0.85, 0.1, 0.1], 'MarkerSize', 6, 'MarkerEdgeColor', 'k');
plot3(VAR1, VAR2, diag(st_RP_AND1), 'd', ...
    'MarkerFaceColor', [0.2, 0.2, 0.2], 'MarkerSize', 6, 'MarkerEdgeColor', 'w');
if(no1 == 1)
    legend("", "Non-stationary JRP", "Stationary JRP", ...
        'FontName', 'Times New Roman', 'FontSize', 11, 'Location', 'southoutside', 'Orientation', 'horizontal','box','off');
    box off;
end


end
end
