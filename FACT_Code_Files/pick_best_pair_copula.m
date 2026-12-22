% helper to pick best family by AIC for a given pair X
function [bestFamily, bestTheta, statsOut] = pick_best_pair_copula(uA, uB, candidateFamilies)
    bestAIC = Inf;
    bestFamily = candidateFamilies{1};
    bestTheta = [];
    statsOut = [];
    for f = 1:numel(candidateFamilies)
        fam = candidateFamilies{f};
        try
            [theta, stats] = copulafit(lower(fam), [uA uB]);
        catch ME
            % fallback: try family name exactly if lower fails
            try
                [theta, stats] = copulafit(fam, [uA uB]);
            catch
                % skip if this family fails
                continue;
            end
        end
        if isfield(stats,'LogLikelihood')
            logL = stats.LogLikelihood;
        elseif isfield(stats,'loglik')
            logL = stats.loglik;
        else
            logL = NaN;
        end
        k = numel(theta); % #params (usually 1)
        if ~isnan(logL)
            AIC = 2*k - 2*logL;
        else
            AIC = Inf;
        end
        if AIC < bestAIC
            bestAIC = AIC;
            bestFamily = fam;
            bestTheta = theta;
            statsOut = stats;
        end
    end
end