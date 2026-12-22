classdef fitlogn
    properties
        DistName
        NumParameters
        Support
        NLogL
        icdf_vals
        ParameterIsFixed
        ParamCov
        Params
        ParamDescription
        ParamNames
        sigma
        mu
        gamma1
        cdf_vals
        invcdf_vals
        paramci
        data
    end

    methods
        % Constructor function
        function obj = fitlogn(data)
            data = load('Peak_Volume.txt');
            if nargin == 0
                error('Data input is required');
            end
            if size(data, 2) < 2
                error('Data must have at least two columns');
            end

            obj.DistName = 'Lognormal';
            obj.NumParameters = 3;
            obj.ParameterIsFixed = 0;
            obj.ParamDescription = { 'scale', 'location'};
            obj.ParamNames = {'sigma', 'mu'};

            % Bayesian fitting to obtain parameters
            [x, theta_MAP,ci95] = bayes_lognormal(data);
            data = load('Peak_Volume.txt');
            disp('Bayesian fitting results:');
            disp('x:'); disp(x);
            disp('theta_MAP:'); disp(theta_MAP);

            % Set parameter covariance matrix
            obj.ParamCov = cov(x(:,:,1));

            % Set distribution parameters
            obj.Params = theta_MAP;
            obj.mu = theta_MAP(2);
            obj.sigma = theta_MAP(1) + (mean(data(:,4))).* theta_MAP(3);
            obj.paramci = ci95;
            obj.Support = [-Inf, Inf];
            obj.data = data;
            disp('obj.data')
            disp(obj.sigma)
            disp(obj.mu)

            disp(obj.data)

            % Calculate negative log-likelihood
            log_data = log(data(:,3));
            lognormpdf_values = lognormpdf(log_data, obj.sigma, obj.mu);
            disp('lognormpdf values:'); disp(lognormpdf_values);
            obj.NLogL = -sum(log(lognormpdf_values));

            % Compute the CDF values
            obj.cdf_vals = obj.lognormcdf(log_data);

            % Debugging statement to check CDF values
            if any(obj.cdf_vals < 0) || any(obj.cdf_vals > 1) || any(isnan(obj.cdf_vals)) || any(~isreal(obj.cdf_vals))
                disp('Invalid CDF values detected');
                disp(obj.cdf_vals);
                error('CDF values must be in the range [0, 1], cannot be NaN, and must be real');
            end

            % Compute the inverse CDF values
            obj.invcdf_vals = obj.cdflognorminv();
        end

        % Define the cdf function
        function Q = lognormcdf(obj, x)
            % This function calculates the CDF of a lognormal distribution
            % x: the value at which to evaluate the CDF
            % mu: the mean of the underlying normal distribution
            % sigma: the standard deviation of the underlying normal distribution
            % disp(nargin)
            % 
            % if nargin < 2
            %     x= obj.data;
            % end

            disp(obj.data)

            % Calculate the CDF
            Q = 0.5 * (1 + erf((log(obj.data(:,3)) - obj.mu) / (obj.sigma * sqrt(2))));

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

        % Define the inverse CDF function
        function Xp = cdflognorminv(obj,x)
            % This function calculates the inverse CDF (quantile function) of a lognormal distribution
            % mu: the mean of the underlying normal distribution
            % sigma: the standard deviation of the underlying normal distribution

            % Calculate the inverse CDF
            p = norminv(obj.cdf_vals, 0, 1);
            %Xp = exp(obj.mu + obj.sigma * sqrt(2) * erfinv(2 * p - 1));
            Xp = exp(obj.mu + obj.sigma *p);
             disp('Computed invCDF values:');
            disp(Xp);
        end
    end
end
