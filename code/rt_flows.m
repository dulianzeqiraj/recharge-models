function b = rt_flows(t)
% Baseflow index by the five separations of rt_separate for the rivers of one table, from the daily flow.
% t = 1 United States, 3 Brazil, 4 India, 5 Switzerland. One row for each river of the table, in the order of
% results/catchments.mat; NaN where the record is missing. The values are kept in results/index_table<t>.mat.
p = rt_paths();  f = fullfile(p.res, sprintf('index_table%d.mat', t));
if exist(f, 'file'), D = load(f);  b = D.b;  return, end
G = load(p.rivers);  k = find(G.table == t);
switch t
  case 1, [x, id] = rt_table(fullfile(p.camels, 'camels_topo.txt'), ';', {'gauge_lon', 'gauge_lat', 'area_gages2'});
          file = @(s) fullfile(p.camels, 'usgs_streamflow', [s '_streamflow_qc.txt']);
  case 3, [~, id] = rt_table(fullfile(p.camels, 'camels_br_hydrology.txt'), ' ', {'q_mean'});
          [y, i] = rt_table(fullfile(p.camels, 'camels_br_location.txt'), ' ', {'gauge_lon', 'gauge_lat', 'area_gsim'});
          [~, j] = ismember(id, i);  x = y(j, :);
          file = @(s) fullfile(p.camels, '03_CAMELS_BR_streamflow_selected_catchments', [s '_streamflow.txt']);
  case 4, [x, id] = rt_table(fullfile(p.camels, 'camels_ind_topo.csv'), ',', {'cwc_lon', 'cwc_lat', 'cwc_area'});
          fid = fopen(fullfile(p.camels, 'streamflow_observed.csv'));  h = strsplit(strtrim(fgetl(fid)), ',');
          C = textscan(fid, repmat('%f', 1, numel(h)), 'Delimiter', ',', 'EmptyValue', NaN, 'CollectOutput', 1);  fclose(fid);
          C = round(C{1} * 1e6) / 1e6;                     % exactly the printed decimals: equal minima depend on the last digit
          [ok, j] = ismember(id, h');
          if ~all(ok), error('rt_flows: %d rivers of India without flow', sum(~ok)); end
  case 5, [x, id] = rt_table(fullfile(p.camels, 'CAMELS_CH_topographic_attributes.csv'), ',', {'gauge_lon', 'gauge_lat', 'area'});
          file = @(s) fullfile(p.camels, 'observation_based', ['CAMELS_CH_obs_based_' s '.csv']);
  otherwise, error('rt_flows: no table %d', t);
end
if numel(id) ~= numel(k) || max(max(abs(x - [G.lon(k), G.lat(k), G.area(k)]))) > 1e-9, error('rt_flows: the rivers do not match table %d', t); end
b = NaN(numel(k), 5);
for i = 1:numel(k)
  if t == 4, q = series(C(:, 1:3), C(:, j(i)));
  elseif exist(file(id{i}), 'file'), q = daily(file(id{i}), t);
  else, fprintf('no daily flow: %s\n', id{i});  continue
  end
  if any(~isnan(q)), b(i, :) = rt_separate(q); end
end
save(f, 'b', '-v7');
end

function q = daily(f, t)
% Daily flow in the unit of the file; the index has no unit.
s = fileread(f);
switch t
  case 1                                                   % gauge, year, month, day, flow, mark; -999 for a missing day
    s(isletter(s) | s == ':' | s == '<') = ' ';  x = reshape(sscanf(s, '%f'), 5, [])';  q = series(x(:, 2:4), x(:, 5));
  case 3                                                   % year month day m3/s mm mark mark
    x = reshape(sscanf(s(find(s == char(10), 1):end), '%f'), 7, [])';  q = series(x(:, 1:3), x(:, 5));
  case 5                                                   % date, m3/s, mm/day and eight more columns
    s = s(find(s == char(10), 1) + 1:end);  s = regexprep(s, '(\d{4})-(\d\d)-(\d\d),', '$1,$2,$3,');  s(s == ',') = ' ';
    x = reshape(sscanf(s, '%f'), 12, [])';  q = series(x(:, 1:3), x(:, 5));
end
end

function q = series(d, x)
% One value for each day from the first to the last date; negative values are marks for a missing day.
x(x < 0) = NaN;  c = datenum(d(:, 1), d(:, 2), d(:, 3));  q = NaN(c(end) - c(1) + 1, 1);  q(c - c(1) + 1) = x;
end
