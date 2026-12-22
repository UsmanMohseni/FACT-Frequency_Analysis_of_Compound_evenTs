function [par]=copula_Par_series_TSW(dist_name,Data,MW)
years=size(Data,1);
for i_d=1:years-(MW-1)
    input=Data(i_d:i_d+(MW-1),:);
    nn1=input(:,1);
    nn2=input(:,2);
    % nn3=input(:,3);
    
    nn1(isnan(nn1))=[];
    nn2(isnan(nn2))=[];
    % nn3(isnan(nn2))=[];
    % 
    par_int1=eval([dist_name,'fit','(nn1)']);
    par_int2=eval([dist_name,'fit','(nn2)']);
    % par_int3=eval([dist_name,'fit','(nn3)']);
    
    par_cdf1=gevcdf(nn1,par_int1(1,1),par_int1(1,2),par_int1(1,3));
    par_cdf2=gevcdf(nn2,par_int2(1,1),par_int2(1,2),par_int2(1,3));
    % par_cdf3=gevcdf(nn3,par_int3(1,1),par_int3(1,2),par_int3(1,3));
    % par_copula=copulafit("Gaussian",[par_cdf1 par_cdf2 par_cdf3]);
    par_copula=copulafit("Frank",[par_cdf1 par_cdf2]);
    par(:,i_d)=par_copula';
end
end