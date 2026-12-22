function [bootstat,C,k,Z,hi_99,hi_95,hi_90,lo_99,lo_95,lo_90]=BSMK_PCF(no_sample,x)
if min(x)==max(x)
    bootstat=zeros(1,no_sample);
    C=0;
    k=0;
else
    ser_corr=nanparcorr(x',round(length(x)*0.25));
    
    k = 0;
    for i=1:length(ser_corr)
        if ser_corr(i)<=((-1.96)/sqrt(length(x)))||ser_corr(i)>=(1.96/sqrt(length(x)))
            k = k+1;
        else
            break;
        end
    end
    
    
    [bootstat,bootind]=mvgblkBS(no_sample, @Mann_Kendall_temporal, x, k);
    hi_99=(mean(bootstat)+(2.57*std(bootstat)));
    hi_95=(mean(bootstat)+(1.96*std(bootstat)));
    hi_90=(mean(bootstat)+(1.64*std(bootstat)));
    lo_99=(mean(bootstat)-(2.57*std(bootstat)));
    lo_95=(mean(bootstat)-(1.96*std(bootstat)));
    lo_90=(mean(bootstat)-(1.64*std(bootstat)));
    [Z,~]=Mann_Kendall_temporal(x);
    if Z>=hi_99
        C= sign(Z)*99;
    elseif Z<=lo_99
        C= sign(Z)*99;
    elseif Z>=hi_95
        C= sign(Z)*95;
    elseif Z<=lo_95
        C= sign(Z)*95;
    elseif Z>=hi_90
        C= sign(Z)*90;
    elseif Z<=lo_90
        C= sign(Z)*90;
    else C=0;
    end
end
end
