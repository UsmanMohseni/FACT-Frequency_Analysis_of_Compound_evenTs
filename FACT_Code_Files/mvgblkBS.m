function [bootstat,bootind]=mvgblkBS(no_sample, bootfun, x, blocksiz)
T=length(x);
m=blocksiz;
for b=1:no_sample
% ceil(T/m) Uniform random numbers over 1...T-m+1
u = ceil((T-m+1)*rand(ceil(T/m),1));
u = bsxfun(@plus,u,0:m-1)';
% Transform to col vector, and remove excess
u = u(:); u = u(1:T);
bootind(:,b)=u;
% y-star sample simulation
xStar = x(u);
% Mean of y-star
bootstat(b) = bootfun(xStar);
end