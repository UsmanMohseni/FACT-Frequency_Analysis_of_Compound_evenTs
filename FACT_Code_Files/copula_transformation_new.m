function [shape1_new, scale_t1_new, mu_t1_new, shape2_new, scale_t2_new, mu_t2_new] = copula_transformation_new(shape1, scale_t1, mu_t1, shape2, scale_t2, mu_t2, copula_para, Time, var1, var2)
    % Initialize the output matrices
    shape1_new = NaN(size(copula_para));
    shape2_new = NaN(size(copula_para));
    scale_t1_new = NaN(size(copula_para));
    scale_t2_new = NaN(size(copula_para));
    mu_t1_new = NaN(size(copula_para));
    mu_t2_new = NaN(size(copula_para));

    % Determine the total number of elements
    numElements = numel(copula_para);

    % Use parallel for loop
    parfor idx = 1:numElements
        % Calculate the corresponding indices for the matrices
        [j, i] = ind2sub(size(copula_para), idx);

        % Generate samples from the copula
        P = copularnd('Frank', copula_para(j, i), 1000);

        % Transform the samples using the inverse GEV
        var1_temp = gevinv(P(:, 1), shape1(j, i), scale_t1(j, i), mu_t1(j, i));
        var2_temp = gevinv(P(:, 2), shape2(j, i), scale_t2(j, i), mu_t2(j, i));

        % Fit the GEV distribution to the transformed samples
        var1_para = gevfit(var1_temp);
        shape1_new(j, i) = var1_para(1);
        scale_t1_new(j, i) = var1_para(2);
        mu_t1_new(j, i) = var1_para(3);

        var2_para = gevfit(var2_temp);
        shape2_new(j, i) = var2_para(1);
        scale_t2_new(j, i) = var2_para(2);
        mu_t2_new(j, i) = var2_para(3);
    end
end
