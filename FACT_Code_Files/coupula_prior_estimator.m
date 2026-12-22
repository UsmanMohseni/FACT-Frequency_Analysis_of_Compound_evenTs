function [x_k, x_sigma, x_mu]=coupula_prior_estimator(Covariate,Var,Model_type,para,cha)
avg_para=median(para);

obs_int=repmat(Var',cha,1);
X=size(Covariate,2);


                 if(strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary') && strcmp(Model_type{3,1},'Stationary'))
             x_k= repmat(avg_para(1,1),1,length(obs_int));
             x_sigma=repmat(avg_para(1,2),1,length(obs_int));
             x_mu=repmat(avg_para(1,3),1,length(obs_int));
         elseif(strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend') && strcmp(Model_type{3,1},'Stationary'))
             x_k= repmat(avg_para(1,1),1,length(obs_int));
             k_s=avg_para(1,2:X+1);
             k_i= avg_para(1,end-1);
            for it=1:length(obs_int)
                x_sigma(:,it)= k_s*Covariate(it,:)'+k_i;%changed
            end
             x_mu=repmat(avg_para(1,end),1,length(obs_int));
         elseif(strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary') && strcmp(Model_type{3,1},'Non-Stationary Trend'))
             x_k= repmat(avg_para(1,1),1,length(obs_int));
             x_sigma=repmat(avg_para(1,2),1,length(obs_int));
             k_s=avg_para(1,3:end-1);
             k_i= avg_para(1,end);
            for it=1:length(obs_int)
                x_mu(:,it)= k_s*Covariate(it,:)'+k_i;%changed
            end
             elseif(strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend') && strcmp(Model_type{3,1},'Non-Stationary Trend'))
             x_k= repmat(avg_para(1,1),1,length(obs_int));
             k_s=avg_para(1,2:X+1);
             k_i= avg_para(1,X+2);
            for it=1:length(obs_int)
                x_sigma(:,it)= k_s*Covariate(it,:)'+k_i;%changed
            end
             k_s2=avg_para(1,end-X:end-1);
             k_i2= avg_para(1,end);
            for it=1:length(obs_int)
                x_mu(:,it)= k_s2*Covariate(it,:)'+k_i2;%changed
            end
        
                 end
end