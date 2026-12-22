function Non_Stationary_Univariate_Precipitation_RP_RL_plot(params,best_fit,Time,Label,no)

    X = ceil(prctile(Time, 95)); % taking 95th percentile value as design parameters
  RGB = [0.6, 0.8, 0.4;   % Light green
       0.3, 0.6, 0.1;   % Medium green (your specified color)
       0.0, 0.5, 0.0];  % Dark green

           
    switch best_fit
        case 'gev'
            shape = params{1};
            scale_t = params{2};
            mu_t = params{3};
            scale_t = scale_t(:, X);
            shape = shape(:, X);
            mu_t = mu_t(:, X);
            para = [shape exp(scale_t) mu_t];
            z = norminv(1 - 0.05 / 2);
            CI(1:3, 1:2) = NaN;
            for i = 1:1:3
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI(i, 1) = mu(i, 1) - z * sd;
                CI(i, 2) = mu(i, 1) + z * sd;
            end
            z2 = norminv(1 - 0.01 / 2);
            CI2(1:3, 1:2) = NaN;
            for i = 1:1:3
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI2(i, 1) = mu(i, 1) - z2 * sd;
                CI2(i, 2) = mu(i, 1) + z2 * sd;
            end
            for i = 2:1:100
                RL1(i - 1, :) = (gevinv(1 - 1 / i, mu(1, 1), mu(2, 1), mu(3, 1)));
                RL2(i - 1, :) = (gevinv(1 - 1 / i, CI(1, 1), CI(2, 1), CI(3, 1)));
                RL3(i - 1, :) = (gevinv(1 - 1 / i, CI(1, 2), CI(2, 2), CI(3, 2)));
            end
            for i = 2:1:100
                RL4(i - 1, :) = (gevinv(1 - 1 / i, CI2(1, 1), CI2(2, 1), CI2(3, 1)));
                RL5(i - 1, :) = (gevinv(1 - 1 / i, CI2(1, 2), CI2(2, 2), CI2(3, 2)));
            end
        case 'gp'
            shape = params{1};
            scale_t = params{2};
            scale_t = scale_t(:, X);
            shape = shape(:, X);
            para = [exp(shape) scale_t];
            z = norminv(1 - 0.05 / 2);
            CI(1:2, 1:2) = NaN;
            for i = 1:1:2
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI(i, 1) = mu(i, 1) - z * sd;
                CI(i, 2) = mu(i, 1) + z * sd;
            end
            z2 = norminv(1 - 0.01 / 2);
            CI2(1:3, 1:2) = NaN;
            for i = 1:1:2
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI2(i, 1) = mu(i, 1) - z2 * sd;
                CI2(i, 2) = mu(i, 1) + z2 * sd;
            end
            for i = 2:1:100
                RL1(i - 1, :) = (gpinv(1 - 1 / i, mu(1, 1), mu(2, 1)));
                RL2(i - 1, :) = (gpinv(1 - 1 / i, CI(1, 1), CI(2, 1)));
                RL3(i - 1, :) = (gpinv(1 - 1 / i, CI(1, 2), CI(2, 2)));
            end
            for i = 2:1:100
                RL4(i - 1, :) = (gpinv(1 - 1 / i, CI2(1, 1), CI2(2, 1)));
                RL5(i - 1, :) = (gpinv(1 - 1 / i, CI2(1, 2), CI2(2, 2)));
            end
        case 'lognormal'
            shape = params{1};
            scale_t = params{2};
            scale_t = scale_t(:, X);
            shape = shape(:, X);
            para = [(shape) exp(scale_t)];
            z = norminv(1 - 0.05 / 2);
            CI(1:2, 1:2) = NaN;
            for i = 1:1:2
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI(i, 1) = mu(i, 1) - z * sd;
                CI(i, 2) = mu(i, 1) + z * sd;
            end
            z2 = norminv(1 - 0.01 / 2);
            CI2(1:3, 1:2) = NaN;
            for i = 1:1:2
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI2(i, 1) = mu(i, 1) - z2 * sd;
                CI2(i, 2) = mu(i, 1) + z2 * sd;
            end
            for i = 2:1:100
                RL1(i - 1, :) = (logninv(1 - 1 / i, mu(1, 1), mu(2, 1)));
                RL2(i - 1, :) = (logninv(1 - 1 / i, CI(1, 1), CI(2, 1)));
                RL3(i - 1, :) = (logninv(1 - 1 / i, CI(1, 2), CI(2, 2)));
            end
            for i = 2:1:100
                RL4(i - 1, :) = (logninv(1 - 1 / i, CI2(1, 1), CI2(2, 1)));
                RL5(i - 1, :) = (logninv(1 - 1 / i, CI2(1, 2), CI2(2, 2)));
            end
        case 'gamma'
            shape = params{1};
            scale_t = params{2};
            scale_t = scale_t(:, X);
            shape = shape(:, X);
            para = [exp(shape) exp(scale_t)];
            z = norminv(1 - 0.05 / 2);
            CI(1:2, 1:2) = NaN;
            for i = 1:1:2
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI(i, 1) = mu(i, 1) - z * sd;
                CI(i, 2) = mu(i, 1) + z * sd;
            end
            z2 = norminv(1 - 0.01 / 2);
            CI2(1:3, 1:2) = NaN;
            for i = 1:1:2
                mu(i, 1) = mean(para(:, i));
                sd = std(para(:, i));
                CI2(i, 1) = mu(i, 1) - z2 * sd;
                CI2(i, 2) = mu(i, 1) + z2 * sd;
            end
            for i = 2:1:100
                RL1(i - 1, :) = (gaminv(1 - 1 / i, mu(1, 1), mu(2, 1)));
                RL2(i - 1, :) = (gaminv(1 - 1 / i, CI(1, 1), CI(2, 1)));
                RL3(i - 1, :) = (gaminv(1 - 1 / i, CI(1, 2), CI(2, 2)));
            end
            for i = 2:1:100
                RL4(i - 1, :) = (gaminv(1 - 1 / i, CI2(1, 1), CI2(2, 1)));
                RL5(i - 1, :) = (gaminv(1 - 1 / i, CI2(1, 2), CI2(2, 2)));
            end
            case 'normal'
                shape = params{1};
                scale_t = params{2};
                scale_t = scale_t(:, X);
                shape = shape(:, X);
                para = [(shape) exp(scale_t)];
                z = norminv(1 - 0.05 / 2);
                CI(1:2, 1:2) = NaN;
                for i = 1:1:2
                    mu(i, 1) = mean(para(:, i));
                    sd = std(para(:, i));
                    CI(i, 1) = mu(i, 1) - z * sd;
                    CI(i, 2) = mu(i, 1) + z * sd;
                end
                z2 = norminv(1 - 0.01 / 2);
                CI2(1:3, 1:2) = NaN;
                for i = 1:1:2
                    mu(i, 1) = mean(para(:, i));
                    sd = std(para(:, i));
                    CI2(i, 1) = mu(i, 1) - z2 * sd;
                    CI2(i, 2) = mu(i, 1) + z2 * sd;
                end
                for i = 2:1:100
                    RL1(i - 1, :) = (norminv(1 - 1 / i, mu(1, 1), mu(2, 1)));
                    RL2(i - 1, :) = (norminv(1 - 1 / i, CI(1, 1), CI(2, 1)));
                    RL3(i - 1, :) = (norminv(1 - 1 / i, CI(1, 2), CI(2, 2)));
                end
                for i = 2:1:100
                    RL4(i - 1, :) = (norminv(1 - 1 / i, CI2(1, 1), CI2(2, 1)));
                    RL5(i - 1, :) = (norminv(1 - 1 / i, CI2(1, 2), CI2(2, 2)));
                end

        case 'ev'
                shape = params{1};
                scale_t = params{2};
                scale_t = scale_t(:, X);
                shape = shape(:, X);
                para = [(shape) exp(scale_t)];
                z = norminv(1 - 0.05 / 2);
                CI(1:2, 1:2) = NaN;
                for i = 1:1:2
                    mu(i, 1) = mean(para(:, i));
                    sd = std(para(:, i));
                    CI(i, 1) = mu(i, 1) - z * sd;
                    CI(i, 2) = mu(i, 1) + z * sd;
                end
                z2 = norminv(1 - 0.01 / 2);
                CI2(1:3, 1:2) = NaN;
                for i = 1:1:2
                    mu(i, 1) = mean(para(:, i));
                    sd = std(para(:, i));
                    CI2(i, 1) = mu(i, 1) - z2 * sd;
                    CI2(i, 2) = mu(i, 1) + z2 * sd;
                end
                for i = 2:1:100
                    RL1(i - 1, :) = (evinv(1 - 1 / i, mu(1, 1), mu(2, 1)));
                    RL2(i - 1, :) = (evinv(1 - 1 / i, CI(1, 1), CI(2, 1)));
                    RL3(i - 1, :) = (evinv(1 - 1 / i, CI(1, 2), CI(2, 2)));
                end
                for i = 2:1:100
                    RL4(i - 1, :) = (evinv(1 - 1 / i, CI2(1, 1), CI2(2, 1)));
                    RL5(i - 1, :) = (evinv(1 - 1 / i, CI2(1, 2), CI2(2, 2)));
                end

        case 'weibull'
                shape = params{1};
                scale_t = params{2};
                scale_t = scale_t(:, X);
                shape = shape(:, X);
                para = [exp(shape) exp(scale_t)];
                z = norminv(1 - 0.05 / 2);
                CI(1:2, 1:2) = NaN;
                for i = 1:1:2
                    mu(i, 1) = mean(para(:, i));
                    sd = std(para(:, i));
                    CI(i, 1) = mu(i, 1) - z * sd;
                    CI(i, 2) = mu(i, 1) + z * sd;
                end
                z2 = norminv(1 - 0.01 / 2);
                CI2(1:3, 1:2) = NaN;
                for i = 1:1:2
                    mu(i, 1) = mean(para(:, i));
                    sd = std(para(:, i));
                    CI2(i, 1) = mu(i, 1) - z2 * sd;
                    CI2(i, 2) = mu(i, 1) + z2 * sd;
                end
                for i = 2:1:100
                    RL1(i - 1, :) = (wblinv(1 - 1 / i, mu(1, 1), mu(2, 1)));
                    RL2(i - 1, :) = (wblinv(1 - 1 / i, CI(1, 1), CI(2, 1)));
                    RL3(i - 1, :) = (wblinv(1 - 1 / i, CI(1, 2), CI(2, 2)));
                end
                for i = 2:1:100
                    RL4(i - 1, :) = (wblinv(1 - 1 / i, CI2(1, 1), CI2(2, 1)));
                    RL5(i - 1, :) = (wblinv(1 - 1 / i, CI2(1, 2), CI2(2, 2)));
                end

        case 'logistic'

                % Extract posterior samples
                mu_samp    = params{1};
                log_s_samp = params{2};
            
                mu_samp    = mu_samp(:, X);
                log_s_samp = log_s_samp(:, X);
            
                % Final parameter samples: [mu , s]
                para = [mu_samp exp(log_s_samp)];
            
                % --------------------------------------------------
                % 95% Confidence Interval
                % --------------------------------------------------
                z = norminv(1 - 0.05/2);
                CI = NaN(2,2);
            
                for i = 1:2
                    mu(i,1) = mean(para(:,i));
                    sd      = std(para(:,i));
                    CI(i,1) = mu(i,1) - z*sd;
                    CI(i,2) = mu(i,1) + z*sd;
                end
            
                % --------------------------------------------------
                % 99% Confidence Interval
                % --------------------------------------------------
                z2 = norminv(1 - 0.01/2);
                CI2 = NaN(2,2);
            
                for i = 1:2
                    mu(i,1) = mean(para(:,i));
                    sd      = std(para(:,i));
                    CI2(i,1) = mu(i,1) - z2*sd;
                    CI2(i,2) = mu(i,1) + z2*sd;
                end
            
                % --------------------------------------------------
                % Return Levels (Logistic inverse CDF)
                % --------------------------------------------------
                for i = 2:100
                    p = 1 - 1/i;
                    RL1(i-1,:) = mu(1,1) + mu(2,1)*log(p/(1-p));
                    RL2(i-1,:) = CI(1,1) + CI(2,1)*log(p/(1-p));
                    RL3(i-1,:) = CI(1,2) + CI(2,2)*log(p/(1-p));
                end
            
                for i = 2:100
                    p = 1 - 1/i;
                    RL4(i-1,:) = CI2(1,1) + CI2(2,1)*log(p/(1-p));
                    RL5(i-1,:) = CI2(1,2) + CI2(2,2)*log(p/(1-p));
                end
    end

    % Plotting
     figure(no)

  
    X = (2:100)';
    % Fill for the confidence interval
    fill([X; flipud(X)], [RL4; flipud(RL5)], RGB(1,:), 'EdgeColor', 'none') % Soft yellow fill
    hold on
    % Median return level
    plot(X, RL1, 'Color', RGB(2,:), 'LineWidth', 3, 'DisplayName', 'Median') % Muted blue curve
    hold on
    % Confidence intervals
    plot(X, RL2, '-.', 'Color', RGB(3,:), 'LineWidth', 2, 'DisplayName', '95% CI Lower') % Muted red dashed
    hold on
    plot(X, RL3, '-.', 'Color', RGB(3,:), 'LineWidth', 2, 'DisplayName', '95% CI Upper') % Muted red dashed

    % Setting titles and labels
    title('Non-Stationary: Return Period vs Return Level','FontSize', 13,'FontWeight', 'bold', ...
    'FontName', 'Times New Roman','Color', [0.85, 0.1, 0.1]);
    
    xlabel('Return Period (Years)', 'FontSize', 12,'FontWeight', 'bold', 'FontName', 'Times New Roman')
    ylabel(Label, 'FontSize', 12,'FontWeight', 'bold', 'FontName', 'Times New Roman')
    legend('Ensembles', 'Median', '95% CI', '5% CI')
    % Adding legend
    legend('Location', 'northwest', 'FontSize', 10, 'FontName', 'Times New Roman', 'Box', 'off')
    grid on
set(gcf, 'Color', 'w', 'Units', 'centimeters', 'Position', [18.12, 4.25, 17.75,7.6]);
set(gca, 'FontSize', 10, 'FontName', 'Times New Roman') % Adjusting font for axes
end

