function [RP_OR_all,RP_AND_all] = computeJointRP_Bayes(F1_all,F2_all,theta)
%==========================================================================
% Computes Bayesian OR and AND Joint Return Periods
%
% INPUT
% F1_all   : Nsamples × NReturnPeriods
% F2_all   : Nsamples × NReturnPeriods
% theta    : Nsamples × 1
%
% OUTPUT
% RP_OR_all
% RP_AND_all
%
%==========================================================================

Ns = size(F1_all,1);
NT = size(F1_all,2);

RP_OR_all  = zeros(Ns,NT);
RP_AND_all = zeros(Ns,NT);

for i = 1:Ns

    for j = 1:NT

        C = copulacdf(...
            'Frank',...
            [F1_all(i,j) F2_all(i,j)],...
            theta(i));

        RP_OR_all(i,j) = 1/(1-C);

        RP_AND_all(i,j) = 1/(1-F1_all(i,j)-F2_all(i,j)+C);

    end

end

end