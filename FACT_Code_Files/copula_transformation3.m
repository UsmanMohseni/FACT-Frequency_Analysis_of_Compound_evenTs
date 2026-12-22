function [joint_cdf,var1_pdf1,var2_pdf2]=copula_transformation3(shape1,scale1,mu1,shape2,scale2,mu2,teta,var1,var2)
[m,n]=size(shape1);
parpool(20)
parfor i=1:m
u1=gevcdf(var1,shape1(i,:)',scale1(i,:)',mu1(i,:)');
u2=gevcdf(var2,shape2(i,:)',scale2(i,:)',mu2(i,:)');
for j=1:1:n
joint_cdf(i,j)=copulacdf("frank",[u1(j) u2(j)],teta(i,j)');
end
var1_pdf1(i,:)=gevpdf(var1',shape1(i,:),scale1(i,:),mu1(i,:));
var2_pdf2(i,:)=gevpdf(var2',shape2(i,:),scale2(i,:),mu2(i,:));

end
end