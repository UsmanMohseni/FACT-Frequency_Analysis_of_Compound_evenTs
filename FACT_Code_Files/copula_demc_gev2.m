function [para,Rhat,accrate,mix]=copula_demc_gev2(Model_type,int_var,x_var,y_var,w_var,x_k,x_sigma,x_mu,y_k,y_sigma,y_mu,w_k,w_sigma,w_mu,cha,evl,sts,bur,Covariate)
 %finding the Number of parameters (dim)
[m,n]=size(int_var);
dim=0;
for i=1:1:m
    for j=1:1:n
        if(~isnan(int_var(i,j)))
            dim=dim+1;
        end
    end
end


% DE-MC simulation part
accept= zeros(evl,1);
reject= zeros(evl,1);
mix= zeros(cha,dim+1,evl);
z_z= zeros(cha,dim);
obs_int= repmat(x_var',cha,1);
obs_dur= repmat(y_var',cha,1);
obs_vol= repmat(w_var',cha,1);

x_k1=repmat(x_k,cha,1);
y_k1=repmat(y_k,cha,1);
w_k1=repmat(w_k,cha,1);
x_sigma1=repmat(x_sigma,cha,1);
y_sigma1=repmat(y_sigma,cha,1);
w_sigma1=repmat(w_sigma,cha,1);
x_mu1=repmat(x_mu,cha,1);
y_mu1=repmat(y_mu,cha,1);
w_mu1=repmat(w_mu,cha,1);
non_x=gevcdf(obs_int,x_k1,exp(x_sigma1),x_mu1);
non_y=gevcdf(obs_dur,y_k1,exp(y_sigma1),y_mu1);
non_w=gevcdf(obs_vol,w_k1,exp(w_sigma1),w_mu1);
non_xx=log(gevpdf(obs_int,x_k1,exp(x_sigma1),x_mu1));
non_yy=log(gevpdf(obs_dur,y_k1,exp(y_sigma1),y_mu1));
non_ww=log(gevpdf(obs_vol,w_k1,exp(w_sigma1),w_mu1));

% Preparing Initial Chains for copula

[p_x_teta,mix_teta,x_teta]=Prior_estimator(int_var(:,1:2),0,x_var,Covariate,obs_int,1000,cha,Model_type);

for row=1:cha
    for it=1:length(obs_int)
        non_joint(1,it)=log((copulapdf("Gaussian",[non_x(row,it)' non_y(row,it)' non_w(row,it)'],x_teta(row,it)')));
    end
    likli_joint(row,1)=sum(non_joint(1,:),2)+sum(non_xx(row,:),2)+ sum(non_yy(row,:),2)+ sum(non_ww(row,:),2);
end

p_post=likli_joint + p_x_teta;
mix(1:cha,1:dim,1)=[mix_teta];
mix(1:cha,end,1)=p_post;

JR(:,1)= 2.38./sqrt(2*(1:dim)');

% Monte-Carlo Simulation
for i= 1:evl
    [~,ttt]= sort(rand(cha-1,cha));
    D = rand(cha,dim);
    for jj= 1:cha
        ii= ones(cha,1); ii(jj)= 0; 
        idx= find(ii> 0);
        rr= idx(ttt(1:2,jj));
        [c]= find(D(jj,1:dim)> 0);
        Dim= size(c,2);
        if isempty(c), c= randperm(dim); c= c(1);
        end
        if rand< 0.8
            g= JR(Dim,1);
        else
            g= 1;
        end
        delta(jj,c)= g*((mix(rr(1),1:dim,i)-mix(rr(2),1:dim,i)));
        if (sum(delta(jj,1:dim).^2,2)==0)
            [RR,P]= chol(cov(mix(:,1:dim,i))+1e-5*eye(dim));
            if P==0
                R= (2.38/sqrt(dim))*RR;
                delta(jj,1:dim)= randn(1,dim)*R;
            end
        end
    end
    z_z(:,1:dim)= mix(:,1:dim,i)+delta(:,1:dim);
    p_post= mix(:,end,i);

    [p_z_teta,z_teta]=Prior_Simulation(int_var(:,1:2),0,x_var,Covariate,obs_int,1000,cha,z_z,Model_type);

for row=1:cha
    for it=1:length(obs_int)
        non_zjoint(1,it)=log(copulapdf("Frank",[non_x(row,it)' non_y(row,it)' non_w(row,it)'],z_teta(row,it)));
    end
        p_likli_joint(row,1)=sum(non_zjoint(1,:),2)+sum(non_xx(row,:),2)+sum(non_yy(row,:),2)+ sum(non_ww(row,:),2);
end
    pz_post=p_likli_joint +p_z_teta;



  
    ratio= pz_post-p_post;
    alfa= (min(exp(ratio),1));
    r= rand(cha,1);
    cidx= find(alfa>r);
    mix(cidx,1:dim,i+1)= z_z(cidx,1:dim);
    mix(cidx,end,i+1)= pz_post(cidx);
    ridx= find(alfa<=r);
    mix(ridx,1:dim,i+1)= mix(ridx,1:dim,i);
    mix(ridx,end,i+1)= mix(ridx,end,i);
    accept(i,1)= size(cidx,1);
    reject(i,1)= size(ridx,1);
    disp(i)
end


for i=1:1:dim
    P=mix(:,i,bur:evl);
    P1= reshape(P,1,cha*(evl-bur+1),1);
    para(:,i)=P1(:,sts:end)';
end
sur='nonsta';
Rhat= Rconver(1,evl,bur,cha,mix,sts,sur,dim);
accrate= sum(accept)./sum((accept+reject));
disp(accrate)

end

