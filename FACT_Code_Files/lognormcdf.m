        % Define the cdf function
        function [Q, mu, sigma] = lognormcdf(x)

        data = load('Peak_Volume.txt');
        [y,theta_MAP,ci95] = bayes_lognormal();
            
            mu = theta_MAP(2);
            sigma = theta_MAP(1) + (mean(data(:,4))).* theta_MAP(3);

           disp(data)
            % Calculate the CDF
            Q = 0.5 * (1 + erf((log(data(:,3)) - mu) / (sigma * sqrt(2))));

            % Ensure Q is real
            if any(~isreal(Q))

                disp('Q contains complex values');
                disp(Q);
                
                error('Q must be real');
            
            end

            % Additional debugging for CDF values
            disp('Computed CDF values:');
            disp(Q);
        end