function [Z,C]=Mann_Kendall_temporal(X)

    
    alpha=[0.01 0.05 0.1];
    sig_level=[99 95 90];
    l=length(X);
    m=0; n=0; S=0;
    for m=1:l-1
        for n=m+1:l
            S=S+sign(X(n)-X(m));
        end
    end
    X1=unique(X);
    t=histc(X,X1);
    t(t==1)=[];
    g=length(t);
    tied_group=0;
%     for p=1:g
%         tied_group=tied_group+(t(p)*(t(p)-1)*((2*t(p))+5));
%     end
    
    VarS=((l*(l-1)*(2*l+5))/18)-tied_group;
    StdS=sqrt(VarS);
    if S >=0
       Z =((S-1)/StdS)*(S~=0);
    else
       Z =(S+1)/StdS;
    end
%     disp([z(i) S])
    
        p_value=2*(1-normcdf(abs(Z),0,1));
        pz1=norminv(1-(alpha(1,1)/2),0,1);
        pz2=norminv(1-(alpha(1,2)/2),0,1); 
        pz3=norminv(1-(alpha(1,3)/2),0,1); 
        
        if abs(Z) >= pz1
            C= sign(Z)*sig_level(1,1);
        elseif abs(Z) >= pz2
            C= sign(Z)*sig_level(1,2);
        elseif abs(Z) >= pz3
            C= sign(Z)*sig_level(1,3);
        else
            C= 0;
        end
    
end
