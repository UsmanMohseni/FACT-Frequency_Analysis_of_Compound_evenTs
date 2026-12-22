% function [D, PD, data] = LPIIIfitdist(data, sortby, varargin)
%     ALLFITDIST Fit only the Log Pearson Type III distribution to data.
%     Modified to fit only the lPIII distribution.
% 
%     %% Check Inputs
%     if nargin == 0
%         data = 10.^((normrnd(2,10,1e4,1))/10);
%         sortby='BIC';
%         varargin={'CDF'};
%     end
%     if nargin==1
%         sortby='BIC';
%     end
%     sortbyname={'NLogL','BIC','AIC','AICc'};
%     if ~any(ismember(lower(sortby),lower(sortbyname)))
%         oldvar=sortby; %May be 'PDF' or 'CDF' or other commands
%         if isempty(varargin)
%             varargin={oldvar};
%         else
%             varargin=[oldvar varargin];
%         end
%         sortby='BIC';
%     end
%     if nargin < 2, sortby='BIC'; end
%     if ~any(strcmpi(sortby,sortbyname))
%         error('allfitdist:SortBy','Sorting must be either NLogL, BIC, AIC, or AICc');
%     end
%     % Input may be mixed of numeric and strings, find only strings
%     vin=varargin;
%     strs=find(cellfun(@(vs)ischar(vs),vin));
%     vin(strs)=lower(vin(strs));
%     % Next check to see if 'PDF' or 'CDF' is listed
%     numplots=sum(ismember(vin(strs),{'pdf' 'cdf'}));
%     if numplots>=2
%         error('ALLFITDIST:PlotType','Either PDF or CDF must be given');
%     end
%     if numplots==1
%         plotind=true; %plot indicator
%         indxpdf=ismember(vin(strs),'pdf');
%         plotpdf=any(indxpdf);
%         indxcdf=ismember(vin(strs),'cdf');
%         vin(strs(indxpdf|indxcdf))=[]; %Delete 'PDF' and 'CDF' in vin
%     else
%         plotind=false;
%     end
%     % Check to see if discrete
%     strs=find(cellfun(@(vs)ischar(vs),vin));
%     discind=false;
%     strs=find(cellfun(@(vs)ischar(vs),vin));
%     n=numel(data)/4; %Number of data points
%     data = data(:);
%     D=[];
%     % Check for NaN's to delete
%     deldatanan=isnan(data);
%     % Check to see if frequency is given
%     indxf=ismember(vin(strs),'frequency');
%     if any(indxf)
%         freq=vin{1+strs((indxf))}; freq=freq(:);
%         if numel(freq)~=numel(data)
%             error('ALLFITDIST:PlotType','Matrix dimensions must agree');
%         end
%         delfnan=isnan(freq);
%         data(deldatanan|delfnan)=[]; freq(deldatanan|delfnan)=[];
%         % Save back into vin
%         vin{1+strs((indxf))}=freq;
%     else
%         data(deldatanan)=[];
%     end
% 
%     %% Fit Log Pearson Type III Distribution
% warning('off','all'); %Turn off all future warnings
% disp('Attempting to fit Log Pearson Type III distribution...');
% try
% 
%     PD = fitlpiii(data1); % Custom case for lPIII
%     if isempty(PD) || ~isstruct(PD) || ~isfield(PD, 'NLogL')
%         error('fitlpiii did not return a valid distribution structure');
%     end
%     NLL=PD.NLogL; % -Log(L)
%     % If NLL is non-finite number, produce error to ignore distribution
%     if ~isfinite(NLL)
%         error('non-finite NLL');
%     end
%     num=1;
%     PDs(num) = {PD}; %#ok<*AGROW>
%     k=numel(PD.Params); %Number of parameters
%     D(num).DistName=PD.DistName;
%     D(num).NLogL=NLL;
%     D(num).BIC=-2*(-NLL)+k*log(n);
%     D(num).AIC=-2*(-NLL)+2*k;
%     D(num).AICc=(D(num).AIC)+((2*k*(k+1))/(n-k-1));
%     D(num).ParamNames=PD.ParamNames;
%     D(num).ParamDescription=PD.ParamDescription;
%     D(num).Params=PD.Params;
%     D(num).Paramci=PD.paramci;
%     D(num).ParamCov=PD.ParamCov;
%     D(num).Support=PD.Support;
%     D(num).Data= data;
% catch err %#ok<NASGU>
%     disp('Error occurred while fitting the distribution:');
%     disp(err.message);
%     error('ALLFITDIST:NoDist','No distributions were found');
% end
% warning('on','all'); %Turn back on warnings


    %% Sorting is redundant as there's only one distribution, but kept for consistency
    % indx1=1:length(D); %Identity Map
    % sortbyindx=find(strcmpi(sortby,sortbyname));
    % switch sortbyindx
    %     case 1
    %         [~,indx1]=sort([D.NLogL]);
    %     case 2
    %         [~,indx1]=sort([D.BIC]);
    %     case 3
    %         [~,indx1]=sort([D.AIC]);
    %     case 4
    %         [~,indx1]=sort([D.AICc]);
    % end
    % % Sort
    % D=D(indx1); PD = PDs(indx1);
    % 
    % Plot functionality has been commented out for brevity
%end

        function [D, PD] = LPIIIfitdist(data)
       
        PD = fitlpiii(data);
        
        NLL=PD.NLogL; % -Log(L)
        %If NLL is non-finite number, produce error to ignore distribution
        if ~isfinite(NLL)
            error('non-finite NLL');
        end
        
        num=1;
        n = numel(data(:,1));
        PDs(num) = {PD}; %#ok<*AGROW>
        k=numel(PD.Params); %Number of parameters
        D(num).DistName=PD.DistName;
        D(num).NLogL=NLL;
        D(num).BIC=-2*(-NLL)+k*log(n);
        D(num).AIC=-2*(-NLL)+2*k;
        D(num).AICc=(D(num).AIC)+((2*k*(k+1))/(n-k-1));
        D(num).ParamNames=PD.ParamNames;
        D(num).ParamDescription=PD.ParamDescription;
        D(num).Params=PD.Params;
        D(num).Paramci=PD.paramci;
        D(num).ParamCov=PD.ParamCov;
        D(num).Support=PD.Support;
        %D(num).Data= data;
        end
