 
function [shape1_new, scale_t1_new, mu_t1_new, shape2_new, scale_t2_new, mu_t2_new , shape3_new, scale_t3_new, mu_t3_new] = copula_transformation2(shape1, scale_t1, mu_t1, shape2, scale_t2, mu_t2, shape3, scale_t3, mu_t3, copula_para, ~, ~, ~)
% Initialize the output matrices
   shape1_new = NaN(size(shape1));
   shape2_new = NaN(size(shape1));
   shape3_new = NaN(size(shape1));

   scale_t1_new = NaN(size(shape1));
   scale_t2_new = NaN(size(shape1));
   scale_t3_new = NaN(size(shape1));

   mu_t1_new = NaN(size(shape1));
   mu_t2_new = NaN(size(shape1));
   mu_t3_new = NaN(size(shape1));
    [m,n]=size(shape1);
   tic
parpool(20)
   % Use parallel for loop
   parfor j = 1:m
       for i = 1:1:n  
           % Generate samples from the copula
           P = copularnd('Gaussian', copula_para, 1000);
           
           % Transform the samples using the inverse GEV
           var1_temp = gevinv(P(:, 1), shape1(j, i), scale_t1(j, i), mu_t1(j, i));
           var2_temp = gevinv(P(:, 2), shape2(j, i), scale_t2(j, i), mu_t2(j, i));
           var3_temp = gevinv(P(:, 3), shape3(j, i), scale_t3(j, i), mu_t3(j, i));
           % Fit the GEV distribution to the transformed samples
           var1_para = gevfit(var1_temp);
           shape1_new(j, i) = var1_para(1);
           scale_t1_new(j, i) = var1_para(2);
           mu_t1_new(j, i) = var1_para(3);
           
           var2_para = gevfit(var2_temp);
           shape2_new(j, i) = var2_para(1);
           scale_t2_new(j, i) = var2_para(2);
           mu_t2_new(j, i) = var2_para(3);

           var3_para = gevfit(var3_temp);
           shape3_new(j, i) = var3_para(1);
           scale_t3_new(j, i) = var3_para(2);
           mu_t3_new(j, i) = var3_para(3);

       end
       disp(j);
   end
   toc