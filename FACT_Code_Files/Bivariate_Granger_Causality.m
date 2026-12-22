clc;
clear;

%% -------------------------------------------------------
% 1. SETTINGS
% -------------------------------------------------------

dataPath = 'E:\Compound_Flooding\Data\EEMD_Covariates\';


fileList = { ...
    'EEMD_Covariate_1_ONI_ENSO.csv'
    'EEMD_Covariate_2_AOI.csv'
    'EEMD_Covariate_3_IOD.csv'
    'EEMD_Covariate_4_PDO.csv'
    'EEMD_Covariate_5_NAO.csv'
    'EEMD_Covariate_6_AMO.csv'};


varNames = {'ONI','AOI','IOD','PDO','NAO','AMO'};
nvar = numel(fileList);

yr_start = 1951;
yr_end   = 2024;
years_common = (yr_start:yr_end)';

Ny = numel(years_common);
Y_raw = nan(Ny,nvar);

%% -------------------------------------------------------
% 2. READ CSV FILES & ALIGN YEARS
% -------------------------------------------------------

for i = 1:nvar

    T = readtable(fullfile(dataPath,fileList{i}));

    % Column 1 = Year, Column 2 = Variable
    yr  = T{:,1};
    val = T{:,2};

    yr  = yr(:);
    val = val(:);

    % Select 1978–2017
    idx = yr >= yr_start & yr <= yr_end;

    yr_sel  = yr(idx);
    val_sel = val(idx);

    % Map to common year vector
    [~,loc] = ismember(yr_sel, years_common);
    Y_raw(loc,i) = val_sel;

end

% Safety check
if any(isnan(Y_raw(:)))
    error('Missing data detected for some covariates in 1978–2017.');
end

fprintf('All covariates aligned to %d–%d (%d years)\n', ...
        yr_start, yr_end, Ny);


%% -------------------------------------------------------
% 3. SELECT OPTIMAL LAG USING AIC / BIC (COVARIATES)
% -------------------------------------------------------

maxLags = 10;
[aic, bic] = deal(nan(maxLags,1));

for p = 1:maxLags
    Mdl = varm(nvar, p);          % nvar covariates
    try
        EstMdl = estimate(Mdl, Y_raw, 'Display','off');
        [~,~,logL] = summarize(EstMdl);

        k    = numparams(EstMdl);     % number of parameters
        nObs = size(Y_raw,1);         % number of years

        aic(p) = -2*logL + 2*k;
        bic(p) = -2*logL + k*log(nObs);
    catch
        aic(p) = NaN;
        bic(p) = NaN;
    end
end

[~,optLagAIC] = min(aic);
[~,optLagBIC] = min(bic);

fprintf('Optimal lag by AIC = %d, BIC = %d\n', optLagAIC, optLagBIC);

% Choose lag (AIC recommended)
chosenLag = optLagAIC;

%% -------------------------------------------------------
% 4. ESTIMATE VAR MODEL WITH SELECTED LAG
% -------------------------------------------------------

Mdl = varm(nvar, chosenLag);
EstMdl = estimate(Mdl, Y_raw, 'Display','off');


%% -------------------------------------------------------
% 4. BIVARIATE GRANGER CAUSALITY TESTS
% -------------------------------------------------------

fprintf('\n--- Bivariate Granger Causality (lag = %d) ---\n', chosenLag);

GC_pvals = NaN(nvar,nvar);
pearsonCorr  = NaN(nvar,nvar);
spearmanCorr = NaN(nvar,nvar);

for i = 1:nvar
    for j = 1:nvar
        if i ~= j
            % Granger causality: i → j
            try
                [~,GC_pvals(i,j)] = gctest( ...
                    Y_raw(:,i), Y_raw(:,j), ...
                    'NumLags', chosenLag);
            catch
                GC_pvals(i,j) = NaN;
            end
        else
            GC_pvals(i,j) = 0;   % diagonal
        end

        % Correlation (symmetric)
        pearsonCorr(i,j) = corr(Y_raw(:,i), Y_raw(:,j), ...
                                'Type','Pearson','Rows','complete');
        spearmanCorr(i,j) = corr(Y_raw(:,i), Y_raw(:,j), ...
                                 'Type','Spearman','Rows','complete');
    end
end

%% -------------------------------------------------------
% 5. PRINT RESULTS (CLEAN FORMAT)
% -------------------------------------------------------

fprintf('\nGranger causality p-values:\n');
for i = 1:nvar
    for j = 1:nvar
        if i ~= j
            fprintf('%s → %s : p = %.4f\n', ...
                    varNames{i}, varNames{j}, GC_pvals(i,j));
        end
    end
end

fprintf('\nPearson correlation matrix:\n');
disp(array2table(pearsonCorr, ...
     'VariableNames',varNames,'RowNames',varNames));

fprintf('\nSpearman correlation matrix:\n');
disp(array2table(spearmanCorr, ...
     'VariableNames',varNames,'RowNames',varNames));


%% -------------------------------------------------------
% 10. HEATMAP OF GRANGER CAUSALITY STRENGTH (LOWER TRIANGLE)
% -------------------------------------------------------


GC_plot = GC_pvals; % for bivaraiate

% Mask upper triangle
% GC_plot(triu(true(nvar),1)) = NaN;

% Mask diagonal (will be overlaid)
GC_plot(eye(nvar)==1) = NaN;

figure(4);
h = imagesc(GC_plot);
set(h,'AlphaData',~isnan(GC_plot))   % hide upper triangle & diagonal

colormap(jet)
cb = colorbar;
cb.Label.String = 'p-values (FDR)';
caxis([0 max(GC_pvals(:))])

axis square
set(gca,'XTick',1:nvar,'XTickLabel',varNames, ...
        'YTick',1:nvar,'YTickLabel',varNames, ...
        'TickLabelInterpreter','none', ...
        'FontSize',11, ...
        'Color','w')

title('(d)')

%% ---- FORCE DIAGONAL TO DARK BLUE ----
hold on
darkBlue = [0 0 0.5];   % dark blue RGB
for i = 1:nvar
    rectangle('Position',[i-0.5, i-0.5, 1, 1], ...
              'FaceColor', darkBlue, ...
              'EdgeColor','none');
end

%% ---- PRINT LOWER-TRIANGLE VALUES ----
% for i = 1:nvar
%     for j = 1:nvar
%         if i > j && ~isnan(GC_pvals(i,j))
%             text(j,i,sprintf('%.3f',GC_pvals(i,j)), ...
%                 'HorizontalAlignment','center', ...
%                 'FontSize',9, ...
%                 'Color','k');
%         end
%     end
% end

for i = 1:nvar
    for j = 1:nvar
        if i ~= j && ~isnan(GC_pvals(i,j))

            % Check significance
            if GC_pvals(i,j) < 0.05
                fontW = 'bold';
            else
                fontW = 'normal';
            end

            text(j,i,sprintf('%.3f',GC_pvals(i,j)), ...
                'HorizontalAlignment','center', ...
                'FontSize',9, ...
                'FontWeight',fontW, ...
                'Color','k');
        end
    end
end


hold off

% Define the folder path to save the figure

folderPath = 'E:\Private\PhD_Research\0. PhD_Data\PhD_Manuscript\Submitted_Manuscript\6. NSMCFFA_TRUE';  % Replace with your desired folder path

% Create the folder if it doesn't exist
if ~exist(folderPath, 'dir')
    mkdir(folderPath);
end



% Save the figure in the specified folder

print(fullfile(folderPath, 'Bivariate_Causality_Heatmap'), '-dpng', '-r600');
print(fullfile(folderPath, 'Bivariate_Causality_Heatmap'), '-dtiff', '-r600');
savefig(fullfile(folderPath, 'Bivariate_Causality_Heatmap'));
hgexport(gcf, fullfile(folderPath, 'Bivariate_Causality_Heatmap.eps'));
print(gcf, fullfile(folderPath, 'Bivariate_Causality_Heatmap'), '-dmeta');



