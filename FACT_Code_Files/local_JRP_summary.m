%% Local function

function S = local_JRP_summary(x)

    x = x(~isnan(x));

    if isempty(x)
        S = NaN(1,4);
        return
    end

    xs = sort(x);
    n = numel(xs);

    % Median and nearest-rank percentiles
    med = median(xs);

    P05 = xs(max(1,ceil(0.05*n)));
    P95 = xs(max(1,ceil(0.95*n)));

    % SD: undefined if posterior contains Inf
    SD = std(xs);

    S = [med,P05,P95,SD];

end
