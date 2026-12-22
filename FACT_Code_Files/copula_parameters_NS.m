function [teta]=copula_parameters_NS(Model_type,para,covariate)
[m,~]=size(covariate);
    if(strcmp(Model_type(1,1),'Stationary'))
        teta=repmat(para(:,1),1,m);
    elseif(strcmp(Model_type(1,1),'Non-Stationary Trend'))
        teta=para(:,1:end-1)*covariate' + para(:,end);
    end
end