function [para,Rhat,accrate,mix]=copula_demc_final(Model_type,int_var,x_var1,y_var1,x_var,y_var,cha,evl,sts,bur,Covariate,CopulaType,pr_dist,hy_p1,hy_p2)
if nargin < 12, CopulaType = 'Frank'; end   % copula chosen in Window V
if nargin < 13, pr_dist = 'norm'; hy_p1 = 0; hy_p2 = 1000; end   % copula prior chosen in Window VI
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
non_x= obs_int;
non_x(non_x==1)=0.99; %%Ensuring pdf does not contain 1;
non_x(non_x==0)=0.001; % ensuring pdf does not contain 0;
non_y= obs_dur;
non_y(non_y==1)=0.99;
non_y(non_y==0)=0.001;
x_var1(x_var1==0)=10^-20; %% ensuring no zero.
y_var1(y_var1==0)=10^-20; 
non_xx= log(repmat(x_var1',cha,1));
non_yy= log(repmat(y_var1',cha,1));
% x_k1=repmat(x_k,cha,1);
% y_k1=repmat(y_k,cha,1);
% x_sigma1=repmat(x_sigma,cha,1);
% y_sigma1=repmat(y_sigma,cha,1);
% x_mu1=repmat(x_mu,cha,1);
% y_mu1=repmat(y_mu,cha,1);
% 
% switch best_fit1
%     case 'gev'
%         non_x=gevcdf(obs_int,x_k1,exp(x_sigma1),x_mu1);
%         non_xx=log(gevpdf(obs_int,x_k1,exp(x_sigma1),x_mu1));
%     case 'gp'
%          non_x=gpcdf(obs_int,x_k1,exp(x_sigma1));
%         non_xx=log(gppdf(obs_int,x_k1,exp(x_sigma1)));
%     case 'gamma'
%          non_x=gamcdf(obs_int,x_k1,exp(x_sigma1));
%         non_xx=log(gampdf(obs_int,x_k1,exp(x_sigma1)));
%     case 'lognormal'
%          non_x=logncdf(obs_int,x_k1,exp(x_sigma1));
%         non_xx=log(lognpdf(obs_int,x_k1,exp(x_sigma1)));
% end
% 
% switch best_fit2
%     case 'gev'
%         non_y=gevcdf(obs_dur,x_k1,exp(x_sigma1),x_mu1);
%         non_yy=log(gevpdf(obs_dur,x_k1,exp(x_sigma1),x_mu1));
%     case 'gp'
%          non_y=gpcdf(obs_dur,x_k1,exp(x_sigma1));
%         non_yy=log(gppdf(obs_dur,x_k1,exp(x_sigma1)));
%     case 'gamma'
%          non_y=gamcdf(obs_dur,x_k1,exp(x_sigma1));
%         non_yy=log(gampdf(obs_dur,x_k1,exp(x_sigma1)));
%     case 'lognormal'
%          non_y=logncdf(obs_dur,x_k1,exp(x_sigma1));
%         non_yy=log(lognpdf(obs_dur,x_k1,exp(x_sigma1)));
% end

% Preparing Initial Chains for copula

% [p_x_teta,mix_teta,x_teta]=Prior_estimator(int_var(:,1:2),0,x_var,Covariate,obs_int,1000,cha,Model_type,'norm',0,1000);
[p_x_teta,mix_teta,x_teta]=Prior_estimator(int_var(:,1:2),0,x_var,Covariate,obs_int,1000,cha,Model_type,pr_dist,hy_p1,hy_p2);

for row=1:cha
    for it=1:length(obs_int)
    %     non_joint(1,it)=log((copulapdf("Frank",[non_x(row,it)' non_y(row,it)'],x_teta(row,it)')));
    
    u=non_x(row,it);
    v=non_y(row,it);
    [u1, v1]=meshgrid(u,v);
    % non_joint(1,it)=log(copulapdf("Frank",[u1(:),v1(:)],x_teta(row,it)));
    non_joint(1,it)=log(copulapdf(CopulaType,[u1(:),v1(:)],x_teta(row,it)));
    end
    likli_joint(row,1)=sum(non_joint(1,:),2)+sum(non_xx(row,:),2)+ sum(non_yy(row,:),2);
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

    % [p_z_teta,z_teta]=Prior_Simulation(int_var(:,1:2),0,x_var,Covariate,obs_int,100,cha,z_z,Model_type,'norm',0,1000);
    [p_z_teta,z_teta]=Prior_Simulation(int_var(:,1:2),0,x_var,Covariate,obs_int,100,cha,z_z,Model_type,pr_dist,hy_p1,hy_p2);

for row=1:cha
    for it=1:length(obs_int)
        % non_zjoint(1,it)=log(copulapdf("Frank",[non_x(row,it)' non_y(row,it)'],z_teta(row,it)));
        non_zjoint(1,it)=log(copulapdf(CopulaType,[non_x(row,it)' non_y(row,it)'],z_teta(row,it)));
    end
        p_likli_joint(row,1)=sum(non_zjoint(1,:),2)+sum(non_xx(row,:),2)+sum(non_yy(row,:),2);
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
    % disp(i)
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

