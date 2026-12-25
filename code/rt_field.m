function T = rt_field()
% Field recharge of Wan et al. (2024), half-degree cells, with depth to water, P/PET and the
% recharge of the published model in the same place. Result: struct of columns, one row per cell.
p = rt_paths();
[~, ~, raw] = xlsread(p.field, 'Sheet1');
head = raw(1, :);
col  = @(name) find(strcmp(head, name), 1);
raw  = raw([true; ~isnan(num(raw, col('lon')))], :);   % without empty rows below the table
n    = size(raw, 1) - 1;
T.lon   = num(raw, col('lon'));   T.lat  = num(raw, col('lat'));
T.slon  = num(raw, col('Map_Longitude'));  T.slat = num(raw, col('Map_Latitude'));
T.Rf    = num(raw, col('Recharge_mmpa'));
T.Rlow  = num(raw, col('Low_rec_mmpa'));   T.Rhigh = num(raw, col('High_rec_mmpa'));
T.Pw    = num(raw, col('prep_cont'));       % W5E5 precipitation, mm/yr
T.Rwg   = num(raw, col('Rg_land'));         % recharge of the tuned WaterGAP, mm/yr
T.Qwg   = num(raw, col('R1_land'));         % runoff of WaterGAP, mm/yr
T.group = txt(raw, col('group'));
T.meth1 = txt(raw, col('Methods_1'));  T.meth2 = txt(raw, col('Methods_2'));
T.set   = txt(raw, col('Data_group')); T.cont  = txt(raw, col('Continent_Name'));
T.ref   = txt(raw, col('Reference'));
T.m     = cell(n, 1);
for i = 1:n, T.m{i} = method_class(T.meth1{i}); end
T.use   = strcmp(T.group, 'nonkarst') & ~(T.Rf > T.Pw);   % more recharge than rain is not possible

% P/PET of the half-degree cell
A  = load(p.ai);
T.ai = NaN(n, 1);
for i = 1:n
  [d1, ii] = min(abs(A.lon - T.lon(i)));  [d2, jj] = min(abs(A.lat - T.lat(i)));
  if d1 < 0.01 && d2 < 0.01, T.ai(i) = A.ai(ii, jj); end
end

% depth to water: at the site and mean over the cell
[W, wx, wy] = rt_tif(p.wtd);  V = rt_tif(p.wtdr);
T.wtd = NaN(n, 1);  T.wtdc = NaN(n, 1);  T.wrange = NaN(n, 1);
for i = 1:n
  r = floor((wy(1) - T.slat(i)) / wy(2)) + 1;  c = floor((T.slon(i) - wx(1)) / wx(2)) + 1;
  T.wtd(i) = W(r, c);  T.wrange(i) = V(r, c);
  r = round((wy(1) - (T.lat(i) + 0.25)) / wy(2)) + (1:6);  c = round((T.lon(i) - 0.25 - wx(1)) / wx(2)) + (1:6);
  b = W(r(r >= 1 & r <= size(W, 1)), c);  b = b(~isnan(b));
  if ~isempty(b), T.wtdc(i) = mean(b); end
end

% model: 1-degree cell that contains the half-degree cell
T.Rm = NaN(n, 10);  T.Bm = NaN(n, 10);  T.Pm = NaN(n, 10);  T.Qm = NaN(n, 10);
for k = 1:10
  M = load(fullfile(p.res, sprintf('model_fold%d.mat', k)));
  PP = M.ET + M.runoff_total + M.dTWS;
  for i = 1:n
    ii = find(abs(M.lon - T.lon(i)) < 0.5, 1);  jj = find(abs(M.lat - T.lat(i)) < 0.5, 1);
    T.Rm(i, k) = M.r_gw(ii, jj);  T.Bm(i, k) = M.baseflow(ii, jj);
    T.Pm(i, k) = PP(ii, jj);      T.Qm(i, k) = M.runoff_total(ii, jj);
  end
end
T.R = mean(T.Rm, 2);
save(fullfile(p.res, 'field_table.mat'), '-struct', 'T', '-v7');
end

function v = num(raw, c)
n = size(raw, 1) - 1;  v = NaN(n, 1);
for i = 1:n, x = raw{i + 1, c}; if isnumeric(x) && ~isempty(x), v(i) = x(1); end, end
end

function v = txt(raw, c)
n = size(raw, 1) - 1;  v = cell(n, 1);
for i = 1:n, x = raw{i + 1, c}; if ischar(x), v{i} = strtrim(x); else, v{i} = ''; end, end
end

function m = method_class(s)
% First method of the estimate, in seven classes.
s = upper(strtrim(s));
if isempty(s), m = 'none'; return, end
if strncmp(s, 'WTF', 3), m = 'WTF';
elseif strncmp(s, 'CMB', 3), m = 'CMB';
elseif strncmp(s, 'ENT', 3), m = 'tracer';
elseif strncmp(s, 'WB', 2), m = 'balance';
elseif strncmp(s, 'SMB', 3), m = 'soil';
elseif strncmp(s, 'GM', 2) || strncmp(s, 'GW', 2), m = 'model';
elseif strncmp(s, 'BF', 2), m = 'baseflow';
else, m = 'other';
end
end
