function [par]=copula_Par_series_TSW1(Original,MW,CopulaType)
if nargin < 3, CopulaType = 'Frank'; end   % copula chosen in Window V
years=size(Original,1);
for i_d=1:years-(MW-1)
   
    var=Original(i_d:i_d+(MW-1),:);
   
    r=corr(var(:,1),var(:,2),"Type","Kendall");
 
    % par_copula=copulaparam("Frank",r);
    par_copula=copulaparam(CopulaType,r);
   
    par(:,i_d)=par_copula';
end
end