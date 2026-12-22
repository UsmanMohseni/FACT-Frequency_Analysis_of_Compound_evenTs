
function [H1,H3] = prepare_conditional_H( ...
    U1,U2,U3,Theta12,Theta23)

    [nPost,nObs] = size(Theta12);

    H1 = NaN(nPost,nObs);
    H3 = NaN(nPost,nObs);

    epsCDF = 1e-10;

    for s = 1:nPost

        for i = 1:nObs

            theta12 = Theta12(s,i);
            theta23 = Theta23(s,i);

            if ~isfinite(theta12) || ~isfinite(theta23)
                continue
            end

            % QR conditional on PR
            if abs(theta12)<1e-8
                h1 = U1(i);
            else
                h1 = hfunc(U1(i),U2(i),'Frank',theta12);
            end

            % TWL conditional on PR
            if abs(theta23)<1e-8
                h3 = U3(i);
            else
                h3 = hfunc(U3(i),U2(i),'Frank',theta23);
            end

            if isfinite(h1) && isfinite(h3)

                H1(s,i) = min(max(h1,epsCDF),1-epsCDF);
                H3(s,i) = min(max(h3,epsCDF),1-epsCDF);

            end

        end

    end

end
