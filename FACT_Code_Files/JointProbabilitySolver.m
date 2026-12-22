function p = JointProbabilitySolver(T, theta, CopulaType, Mode)
%==========================================================================
% Solves for the common marginal non-exceedance probability (p)
% corresponding to a target joint return period.
%
% INPUTS
%   T          : Target joint return period
%   theta      : Copula parameter
%   CopulaType : 'Frank','Gaussian','Clayton','Gumbel'
%   Mode       : 'OR' or 'AND'
%
% OUTPUT
%   p          : Common marginal non-exceedance probability
%==========================================================================

switch lower(CopulaType)

    case 'frank'

        switch upper(Mode)

            case 'OR'
                fun = @(p) ...
                    1-copulacdf('Frank',[p p],theta)-1/T;

            case 'AND'
                fun = @(p) ...
                    1-2*p+copulacdf('Frank',[p p],theta)-1/T;

        end

    case 'clayton'

        theta=max(theta,1e-6);

        switch upper(Mode)

            case 'OR'
                fun=@(p) ...
                    1-copulacdf('Clayton',[p p],theta)-1/T;

            case 'AND'
                fun=@(p) ...
                    1-2*p+copulacdf('Clayton',[p p],theta)-1/T;

        end

    case 'gumbel'

        theta=max(theta,1+1e-6);

        switch upper(Mode)

            case 'OR'
                fun=@(p) ...
                    1-copulacdf('Gumbel',[p p],theta)-1/T;

            case 'AND'
                fun=@(p) ...
                    1-2*p+copulacdf('Gumbel',[p p],theta)-1/T;

        end

    case 'gaussian'

        rho=max(min(theta,0.9999),-0.9999);

        R=[1 rho;
           rho 1];

        switch upper(Mode)

            case 'OR'
                fun=@(p) ...
                    1-copulacdf('Gaussian',[p p],R)-1/T;

            case 'AND'
                fun=@(p) ...
                    1-2*p+copulacdf('Gaussian',[p p],R)-1/T;

        end

    otherwise

        error('Unknown copula.');

end

%% Solve

p = fzero(fun,[0.50 0.999999]);

end