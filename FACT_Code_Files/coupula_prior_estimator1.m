function [x_k, x_sigma, x_mu]=coupula_prior_estimator1(Covariate,Var,Model_type,para,cha,best_fit)
avg_para=median(para);

obs_int=repmat(Var',cha,1);
X=size(Covariate,2);


switch best_fit

    case 'gev'
       
             if(strcmp(Model_type(2,1),'Stationary') && strcmp(Model_type(3,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=repmat(avg_para(1,3),1,length(obs_int));
            elseif(strcmp(Model_type(2,1),'Stationary') && strcmp(Model_type(3,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                k_s=avg_para(1,end-X:end-1);
                k_i= avg_para(1,end);
                x_mu= k_s*Covariate'+k_i;%changed
                
            elseif(strcmp(Model_type(2,1),'Non-Stationary Trend') && strcmp(Model_type(3,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i= avg_para(1,end-1);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=repmat(avg_para(1,end),1,length(obs_int));
            elseif(strcmp(Model_type(2,1),'Non-Stationary Trend') && strcmp(Model_type(3,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i= avg_para(1,X+2);
                x_sigma= k_s*Covariate'+k_i;%changed
                k_s2=avg_para(1,end-X:end-1);
                k_i2= avg_para(1,end);
                x_mu= k_s2*Covariate'+k_i2;%changed
            end
            
    case 'gp'
        if(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i=avg_para(1,end);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=NaN(1,length(obs_int));
               
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Stationary'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                x_sigma=repmat(avg_para(1,end),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                k_s1=avg_para(1,X+2:end-1);
                k_i1= avg_para(1,end);
                x_sigma= k_s1*Covariate'+k_i1;%changed
                x_mu=NaN(1,length(obs_int));
        end

    case 'gamma'
        if(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i=avg_para(1,end);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=NaN(1,length(obs_int));
               
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Stationary'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                x_sigma=repmat(avg_para(1,end),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                k_s1=avg_para(1,X+2:end-1);
                k_i1= avg_para(1,end);
                x_sigma= k_s1*Covariate'+k_i1;%changed
                x_mu=NaN(1,length(obs_int));
        end

    case 'lognormal'
         if(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i=avg_para(1,end);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=NaN(1,length(obs_int));
               
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Stationary'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                x_sigma=repmat(avg_para(1,end),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                k_s1=avg_para(1,X+2:end-1);
                k_i1= avg_para(1,end);
                x_sigma= k_s1*Covariate'+k_i1;%changed
                x_mu=NaN(1,length(obs_int));
         end

         case 'weibull'
        if(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i=avg_para(1,end);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=NaN(1,length(obs_int));
               
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Stationary'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                x_sigma=repmat(avg_para(1,end),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                k_s1=avg_para(1,X+2:end-1);
                k_i1= avg_para(1,end);
                x_sigma= k_s1*Covariate'+k_i1;%changed
                x_mu=NaN(1,length(obs_int));
        end

        case 'normal'
         if(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i=avg_para(1,end);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=NaN(1,length(obs_int));
               
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Stationary'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                x_sigma=repmat(avg_para(1,end),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                k_s1=avg_para(1,X+2:end-1);
                k_i1= avg_para(1,end);
                x_sigma= k_s1*Covariate'+k_i1;%changed
                x_mu=NaN(1,length(obs_int));
         end

    case 'ev'
         if(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Stationary'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                x_sigma=repmat(avg_para(1,2),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Stationary') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                x_k= repmat(avg_para(1,1),1,length(obs_int));
                k_s=avg_para(1,2:X+1);
                k_i=avg_para(1,end);
                x_sigma= k_s*Covariate'+k_i;%changed
                x_mu=NaN(1,length(obs_int));
               
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Stationary'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                x_sigma=repmat(avg_para(1,end),1,length(obs_int));
                x_mu=NaN(1,length(obs_int));
            elseif(strcmp(Model_type(1,1),'Non-Stationary Trend') && strcmp(Model_type(2,1),'Non-Stationary Trend'))
                k_s=avg_para(1,1:X);
                k_i= avg_para(1,X+1);
                x_k= k_s*Covariate'+k_i;%changed
                k_s1=avg_para(1,X+2:end-1);
                k_i1= avg_para(1,end);
                x_sigma= k_s1*Covariate'+k_i1;%changed
                x_mu=NaN(1,length(obs_int));
         end

end
end