function [int_var]=variable_parameters_copula(int_var,Model_type,change_point,var1,var2,par,Covariate,CopulaType)
if nargin < 8, CopulaType = 'Frank'; end   % copula chosen in Window V
Years=size(var1,1);
MW=Years-size(par,2)+1; % moving window, worked out from the TSW parameter series
s=MW/2+1;               % year matching the first window (11 when MW=20)
Covariate1=Covariate(s:s+Years-MW,:);
for i=1:1:1
if(strcmp(Model_type{i,1},'Stationary'))
    u = ksdensity(var1,var1,'function','cdf');
    v = ksdensity(var2,var2,'function','cdf');
    % p=copulafit("Frank",[u v]);
    p=copulafit(CopulaType,[u v]);
    int_var(1,2*i-1)=p(:,i);
    elseif(strcmp(Model_type{i,1},'Non-Stationary Trend'))
   Model=fitlm(Covariate1,par(i,:)');
   coefficients = Model.Coefficients.Estimate;
    B=[coefficients(2:end,1);coefficients(1,1)];
   coefficients=B;
   % int_var(:,2*i-1)=flipud(coefficients);
     int_var(:,2*i-1)=coefficients;
elseif(strcmp(Model_type{i,1},'Step Trend')&&strcmp(Model_type{i,2},'Step Trend'))
    p1=polyfit([s:s-1+change_point],par(i,1:change_point),1);
    int_var(:,2*i-1)=p1;
    p2=polyfit([s:s-1+change_point],par(i,change_point+1:end),1);
    int_var(:,2*i)=p2;
elseif(strcmp(Model_type{i,1},'Step Trend')&&strcmp(Model_type{i,2},'Step No-Trend'))
    p1=polyfit([s:s-1+change_point],par(i,1:change_point),1);
    int_var(:,2*i-1)=p1;
    p2=gevfit(AMS(change_point+1:end,1));
    int_var(1,2*i)=p2(:,i);
elseif(strcmp(Model_type{i,1},'Step No-Trend')&&strcmp(Model_type{i,2},'Step Trend'))
     
    p1=gevfit(AMS(1:change_point,1));
    int_var(1,2*i-1)=p1(:,i);
    p2=polyfit([s:s-1+change_point],par(i,change_point+1:end,1),1);
    int_var(:,2*i)=p2;
elseif(strcmp(Model_type{i,1},'Step No-Trend')&&strcmp(Model_type{i,2},'Step No-Trend'))
    p1=gevfit(AMS(1:change_point,1));
    int_var(1,2*i-1)=p1(:,i);
    p2=gevfit(AMS(change_point+1:end,1));
    int_var(1,2*i)=p2(:,i);
end
end
end