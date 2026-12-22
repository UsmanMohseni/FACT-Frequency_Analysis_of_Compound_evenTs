function [var,Model_type,MW_par,Z1]=initial_var_Updated_1(Data,Covariate,best_fit,MW)

%% Number of covariates
[~,q]=size(Covariate);

switch lower(best_fit)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% GEV %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'gev'

    var = NaN(q+1,6);

    MW_par = Par_series_TSW('gev',Data,MW);

    % Ensure positive scale parameter
    MW_par(2,:) = log(MW_par(2,:));

    Model_type = cell(3,2);
    Z1 = NaN(3,3);

    for i = 1:3

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1) = Z;
        Z1(i,2) = C;
        Z1(i,3) = k;

        if C~=0
            if Z>0
                Model_type{i,1}='Non-Stationary Trend';
            else
                Model_type{i,1}='Non-Stationary Trend';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3 5])=0;

    kk=1;

    for i=1:3

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% GP %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'gp'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('gp',Data,MW);

    MW_par(2,:) = log(MW_par(2,:));

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% GAMMA %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'gamma'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('gam',Data,MW);

    MW_par = log(MW_par);

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%% LOGNORMAL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'lognormal'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('logn',Data,MW);

    MW_par(2,:) = log(MW_par(2,:));

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%% WEIBULL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'weibull'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('wbl',Data,MW);

    MW_par = log(MW_par);

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%% NORMAL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'normal'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('norm',Data,MW);

    MW_par(2,:) = log(MW_par(2,:));

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%% EV %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'ev'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('ev',Data,MW);

    MW_par(2,:) = log(MW_par(2,:));

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% LOGISTIC %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

case 'logistic'

    var = NaN(q+1,4);

    MW_par = Par_series_TSW('logistic',Data,MW);

    MW_par(2,:) = log(MW_par(2,:));

    Model_type = cell(2,2);
    Z1 = NaN(2,3);

    for i=1:2

        [~,C,k,Z] = BSMK_PCF(10000,MW_par(i,:));

        Z1(i,1)=Z;
        Z1(i,2)=C;
        Z1(i,3)=k;

        if C~=0
            if Z>0
                Model_type{i,1}='Increasing';
            else
                Model_type{i,1}='Decreasing';
            end
        else
            Model_type{i,1}='Stationary';
        end

    end

    var(1,[1 3])=0;

    kk=1;

    for i=1:2

        if Z1(i,2)~=0
            var(2:end,kk)=0;
        end

        kk=kk+2;

    end

otherwise

    error('Unsupported distribution type.')

end

end





 
