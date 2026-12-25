function S = rt_catchments()
% One table of measured rivers, written to results/catchments.mat. One row for each river:
%   lon, lat   centre of the catchment (Australia) or gauge (other countries)
%   area       km2
%   q, index   mean runoff (mm/yr) and baseflow index, the ratio of baseflow to runoff after the daily flow is
%              separated with the filter of Ladson et al. (2013)
%   tabindex   index of the original table; it differs from index in Australia only
%   ai, aitab  P/PET of the half-degree cell and of the original table
%   snow       share of snow in precipitation;  lakes  share of lakes in the area (not in the five tables)
%   country, region, table (1 to 5: the CAMELS tables, 6: GRDC-Caravan)
% Four CAMELS tables publish the index of the standard filter. The Australian table uses another method, so its
% index is computed here from the daily flow, as for the rivers of GRDC-Caravan.
% From GRDC-Caravan come the countries that the five tables do not cover: catchments up to 10,000 km2 with an
% area known within 10%, reservoirs below 10% of the yearly flow, and at least 3650 days with a value.
p = rt_paths();
five = {'United States', 'Australia', 'Brazil', 'India', 'Switzerland'};
[X, own] = camels(p);  n = size(X, 1);
G = struct('table', X(:, 1), 'lon', X(:, 2), 'lat', X(:, 3), 'area', X(:, 4), 'q', X(:, 5), 'index', X(:, 6), ...
  'tabindex', X(:, 6), 'aitab', X(:, 7), 'snow', X(:, 8), 'lakes', NaN(n, 1));
G.index(G.table == 2) = own;  G.country = five(G.table)';
[Y, land, S] = grdc(p);  m = size(Y, 1);
name = {'lon', 'lat', 'area', 'q', 'index', 'tabindex', 'aitab', 'snow', 'lakes'};
for k = 1:numel(name), G.(name{k}) = [G.(name{k}); Y(:, k)]; end
G.table = [G.table; 6 * ones(m, 1)];  G.country = [G.country; land];
G.region = repmat({'Europe'}, n + m, 1);
where = {'Africa', {'South Africa', 'Namibia', 'Liberia'}; 'North America', {'United States', 'Canada', 'Puerto Rico', 'Jamaica'}; ...
         'South America', {'Brazil', 'Argentina'}; 'Australia and New Zealand', {'Australia', 'New Zealand'}; 'Asia', {'India', 'Israel'}};
for k = 1:size(where, 1), G.region(ismember(G.country, where{k, 2})) = where(k, 1); end
A = load(p.ai);  G.ai = NaN(n + m, 1);
for i = 1:n + m
  a = find(abs(A.lon - G.lon(i)) <= 0.25, 1);  b = find(abs(A.lat - G.lat(i)) <= 0.25, 1);
  if ~isempty(a) && ~isempty(b), G.ai(i) = A.ai(a, b); end
end
save(p.rivers, '-struct', 'G', '-v7');
S.country = unique(G.country)';
for k = 1:numel(S.country), S.rivers(k) = sum(strcmp(G.country, S.country{k})); end
end

function [Y, land, S] = grdc(p)
f = @(s) fullfile(p.grdc, 'attributes', 'grdc', ['attributes_' s '_grdc.csv']);
[a, id, s] = rt_table(f('other'), ',', {'gauge_lon', 'gauge_lat', 'area', 'country'});
b = NaN(numel(id), 7);  good = false(numel(id), 1);
[x, i2, s2] = rt_table(f('additional'), ',', {'d_yrs', 'quality'});
[k, j] = ismember(id, i2);  b(k, 1) = x(j(k), 1);  good(k) = ismember(s2(j(k), 2), {'High', 'Medium'});
[x, i2] = rt_table(f('caravan'), ',', {'p_mean', 'pet_mean_FAO_PM', 'frac_snow'});
[k, j] = ismember(id, i2);  b(k, 2:4) = x(j(k), :);
[x, i2] = rt_table(f('hydroatlas'), ',', {'dor_pc_pva', 'lka_pc_sse'});         % per cent x 10
[k, j] = ismember(id, i2);  b(k, 5:6) = x(j(k), :) / 1000;
land = s(:, 4);
new = ~ismember(land, {'United States of America', 'Australia', 'Brazil', 'Switzerland'});
u = new & a(:, 3) <= 10000;       S.new = sum(new);  S.larger = sum(new) - sum(u);
v = u & good & b(:, 1) >= 10;     S.area_or_short = sum(u) - sum(v);
u = v & b(:, 5) < 0.1;            S.reservoirs = sum(v) - sum(u);
u = find(u);  n = numel(u);  day = zeros(n, 1);  q = NaN(n, 1);  bfi = NaN(n, 1);
for i = 1:n
  x = rt_daily(fullfile(p.grdc, 'timeseries', 'csv', 'grdc', [id{u(i)} '.csv']));
  day(i) = sum(~isnan(x));  q(i) = 365.25 * mean(x(~isnan(x)));  bfi(i) = rt_index(x);
end
k = day >= 3650;  S.few_days = sum(~k);  u = u(k);  S.used = numel(u);
Y = [a(u, 1:3), q(k), bfi(k), bfi(k), b(u, 2) ./ b(u, 3), b(u, 4), b(u, 6)];  land = land(u);
fprintf('GRDC-Caravan: %d rivers in other countries, %d used\n', S.new, S.used);
end

function [X, own] = camels(p)
% Columns: table, lon, lat, area, runoff (mm/yr), index, P/PET and share of snow of the table.
Z = cell(5, 1);  f = @(s) fullfile(p.camels, s);
[a, i1] = rt_table(f('camels_topo.txt'), ';', {'gauge_lon', 'gauge_lat', 'area_gages2'});
[b, i2] = rt_table(f('camels_hydro.txt'), ';', {'q_mean', 'baseflow_index'});
[c, i3] = rt_table(f('camels_clim.txt'), ';', {'p_mean', 'pet_mean', 'frac_snow'});
same(i1, i2);  same(i1, i3);  Z{1} = [a, b, c];
[Z{2}, i1] = rt_table(f('CAMELS_AUS_Attributes&Indices_MasterTable.csv'), ',', {'long_centroid', 'lat_centroid', ...
  'catchment_area', 'sig_mag_Q_mean', 'sig_mag_BFI', 'p_mean', 'pet_mean', 'frac_snow'});
fid = fopen(f('streamflow_mmd.csv'));  h = strsplit(strtrim(fgetl(fid)), ',');  fclose(fid);
same(h(4:end)', i1);
q = dlmread(f('streamflow_mmd.csv'), ',', 1, 3);  q(q < 0) = NaN;  own = rt_index(q)';       % mm/day, one column for each river
[a, i1] = rt_table(f('camels_br_location.txt'), ' ', {'gauge_lon', 'gauge_lat', 'area_gsim'});
[b, i2] = rt_table(f('camels_br_hydrology.txt'), ' ', {'q_mean', 'baseflow_index'});
[c, i3] = rt_table(f('camels_br_climate.txt'), ' ', {'p_mean', 'pet_mean', 'frac_snow'});
[~, k] = ismember(i2, i1);  same(i2, i3);  Z{3} = [a(k, :), b, c];
[a, i1] = rt_table(f('camels_ind_topo.csv'), ',', {'cwc_lon', 'cwc_lat', 'cwc_area'});
[b, i2] = rt_table(f('camels_ind_hydro.csv'), ',', {'q_mean', 'bfi'});
[c, i3] = rt_table(f('camels_ind_clim.csv'), ',', {'p_mean', 'pet_mean'});
same(i1, i2);  same(i1, i3);  Z{4} = [a, b, c, zeros(size(c, 1), 1)];                % no snow in peninsular India
[a, i1] = rt_table(f('CAMELS_CH_topographic_attributes.csv'), ',', {'gauge_lon', 'gauge_lat', 'area'});
[b, i2] = rt_table(f('CAMELS_CH_hydrology_attributes_obs.csv'), ',', {'q_mean', 'baseflow_index_landson'});
[c, i3] = rt_table(f('CAMELS_CH_climate_attributes_obs.csv'), ',', {'p_mean', 'pet_mean', 'frac_snow'});
same(i1, i2);  same(i1, i3);  Z{5} = [a, b, c];
t = [];  for k = 1:5, t = [t; k * ones(size(Z{k}, 1), 1)]; end %#ok<AGROW>
x = cat(1, Z{:});
X = [t, x(:, 1:3), 365.25 * x(:, 4), x(:, 5), x(:, 6) ./ x(:, 7), x(:, 8)];
end

function same(a, b)
if ~isequal(a, b), error('rt_catchments: the rivers of two tables are not in the same order'); end
end
