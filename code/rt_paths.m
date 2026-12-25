function p = rt_paths()
% Folders and files. The data folder is ../data, or the folder named in the environment variable
% RECHARGE_DATA. The files keep the names they have in their repositories (see README.md).
here     = fileparts(mfilename('fullpath'));
p.root   = getenv('RECHARGE_DATA');
if isempty(p.root), p.root = fullfile(here, '..', 'data'); end
p.h2mv   = fullfile(p.root, 'h2mv_simulations_monthly');                 % fold1.nc ... fold10.nc
p.field  = fullfile(p.root, '1_Ground-based-estimates.xlsx');            % field recharge, half-degree cells
p.lists  = fullfile(p.root, '2_List_of_original_Recharge_data.xlsx');    % the original lists, place by place
p.grid   = fullfile(p.root, '3_Updated_grid_mean_GWR_recharge_factors.csv');
p.wtd    = fullfile(p.root, 'MeanWaterTabelDepth_meter-from-land-surface.tif');   % depth to water, m
p.wtdr   = fullfile(p.root, 'WaterTableDepthUncertainty_meter.tif');     % range of the four models, m
p.airaw  = fullfile(p.root, 'ai_v31_yr.tif');                            % P/PET x 10000, 30 arc-seconds
p.flow   = fullfile(p.root, 'TFlow_0.25.tif');                           % map of runoff (Cheng et al., 2025), mm/yr
p.base   = fullfile(p.root, 'BFlow_0.25.tif');                           % map of baseflow (Cheng et al., 2025), mm/yr
p.flow1  = fullfile(p.root, 'cheng2023', 'TFlow_0.25.tif');              % first version of the map (Cheng et al., 2023)
p.base1  = fullfile(p.root, 'cheng2023', 'BFlow_0.25.tif');
p.grun   = fullfile(p.root, 'G-RUN_ENSEMBLE_MMM.nc');                    % monthly runoff, half-degree cells, mm/day
p.camels = fullfile(p.root, 'camels');                                   % tables of measured rivers, five countries
p.grdc   = fullfile(p.root, 'grdc');                                     % daily flow of rivers in other countries (GRDC-Caravan)
p.rivers = fullfile(here, '..', 'results', 'catchments.mat');            % all measured rivers in one table
p.res    = fullfile(here, '..', 'results');
if ~exist(p.res, 'dir'), mkdir(p.res); end
p.isimip = fullfile(p.root, 'isimip');                                   % eight global models, half-degree cells (Gnann et al., 2023)
p.fig    = fullfile(here, '..', 'figs');
p.county = fullfile(here, '..', 'data', 'virginia.csv');                 % counties of Virginia, included
p.ai     = fullfile(p.res, 'aridity.mat');                               % P/PET, half-degree means
end
