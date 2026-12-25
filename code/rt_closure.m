function S = rt_closure()
% Do the monthly fluxes of the global models cover whole years? Where little water runs off, the rain must leave as
% evaporation. Cells between 45 degrees south and north with more than 200 mm/yr of rain, in which the runoff of the model is
% less than a tenth of the rain.
%   ratio     quartiles of a E/(P - Q), a = 365.25/360 (months of 30 days)
%   expected  1 for whole years; (30 + 1/12)/31 if a single month is counted as a year of its own after 30 whole years
p = rt_paths();  dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', 'matsiro', 'pcr-globwb', 'watergap2'};
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2'};
fid = fopen(fullfile(p.isimip, 'pr.csv'));  C = textscan(fid, '%f %f %f', 'Delimiter', ',', 'HeaderLines', 1);  fclose(fid);
lat = C{1};  lon = C{2};  P = rt_pick(fullfile(p.isimip, 'pr.csv'), lon, lat);  S.expected = [1, (30 + 1 / 12) / 31];
for m = 1:8
  Q = rt_flux(p, dirs{m}, 'qtot', lon, lat);  E = rt_flux(p, dirs{m}, 'evap', lon, lat);
  k = abs(lat) < 45 & P > 200 & Q >= 0 & Q < 0.1 * P & ~isnan(E);  x = 365.25 / 360 * E(k) ./ (P(k) - Q(k));
  S.n(m) = sum(k);  S.ratio(m, :) = rt_quant(x, [0.25 0.5 0.75])';  S.factor(m) = rt_months(dirs{m});
  fprintf('%-11s n %5d  a E/(P - Q): %.4f [%.4f %.4f]  factor in use %.4f\n', S.model{m}, S.n(m), S.ratio(m, [2 1 3]), S.factor(m));
end
fid = fopen(fullfile(p.res, 'closure.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end
