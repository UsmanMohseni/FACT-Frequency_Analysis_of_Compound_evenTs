

function [parFrank, parClayton, parGumbel, parGaussian] = ...
    copula_Par_series_TSW_Best(Original,MW)

years = size(Original,1);

% Preallocate
parFrank    = nan(1, years-(MW-1));
parClayton  = nan(1, years-(MW-1));
parGumbel   = nan(1, years-(MW-1));
parGaussian = nan(1, years-(MW-1));

for i_d = 1:years-(MW-1)

    % Moving window
    var = Original(i_d:i_d+(MW-1),:);

    % Kendall's tau
    tau = corr(var(:,1),var(:,2),"Type","Kendall");

    % Frank
    try
        parFrank(i_d) = copulaparam("Frank",tau);
    catch
        parFrank(i_d) = NaN;
    end

    % Clayton
    try
        parClayton(i_d) = copulaparam("Clayton",tau);
    catch
        parClayton(i_d) = NaN;
    end

    % Gumbel
    try
        parGumbel(i_d) = copulaparam("Gumbel",tau);
    catch
        parGumbel(i_d) = NaN;
    end

    % Gaussian
    try
        parGaussian(i_d) = copulaparam("Gaussian",tau);
    catch
        parGaussian(i_d) = NaN;
    end

end

end
