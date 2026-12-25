function [P, E0] = rt_river_climate(p, G)
% Mean precipitation and potential evaporation of the catchments, mm/yr, in the order of results/catchments.mat.
f = @(s) fullfile(p.camels, s);  P = NaN(numel(G.lon), 1);  E0 = P;
list = {'camels_clim.txt', ';'; 'CAMELS_AUS_Attributes&Indices_MasterTable.csv', ','; 'camels_br_climate.txt', ' '; 'camels_ind_clim.csv', ','; 'CAMELS_CH_climate_attributes_obs.csv', ','};
for t = 1:5, x = rt_table(f(list{t, 1}), list{t, 2}, {'p_mean', 'pet_mean'});  k = G.table == t;  P(k) = 365.25 * x(:, 1);  E0(k) = 365.25 * x(:, 2); end
g = @(s) fullfile(p.grdc, 'attributes', 'grdc', ['attributes_' s '_grdc.csv']);
[x, id] = rt_table(g('other'), ',', {'gauge_lon', 'gauge_lat', 'area'});  [y, i2] = rt_table(g('caravan'), ',', {'p_mean', 'pet_mean_FAO_PM'});
[ok, j] = ismember(id, i2);  z = NaN(numel(id), 2);  z(ok, :) = 365.25 * y(j(ok), :);
for i = find(G.table == 6)'
  k = find(x(:, 1) == G.lon(i) & x(:, 2) == G.lat(i) & x(:, 3) == G.area(i));      % two records of one place have the same climate
  P(i) = mean(z(k, 1));  E0(i) = mean(z(k, 2));
end
d = max(abs(P ./ E0 - G.aitab));  if d > 1e-9, error('rt_river_climate: the climate does not match the table of rivers (%g)', d); end
end
