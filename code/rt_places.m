function T = rt_places()
% The original lists place by place (Mohan et al., MacDonald et al., Scanlon et al.), as collected
% by Wan et al. (2024). Estimates of the same method at the same coordinates are averaged.
p = rt_paths();
la = []; lo = []; R = []; m = {}; src = {};
[~, ~, a] = xlsread(p.lists, 'Mohan2018_globe');
for i = 3:size(a, 1)
  if ok(a{i, 2}) && ok(a{i, 3}) && ok(a{i, 4})
    la(end + 1, 1) = a{i, 2};  lo(end + 1, 1) = a{i, 3};  R(end + 1, 1) = a{i, 4};
    m{end + 1, 1} = list_method(a{i, 5});  src{end + 1, 1} = 'Mohan';
  end
end
[~, ~, a] = xlsread(p.lists, 'McDonald2021_africa');
for i = 2:size(a, 1)
  if ok(a{i, 4}) && ok(a{i, 5}) && ok(a{i, 6})
    la(end + 1, 1) = a{i, 4};  lo(end + 1, 1) = a{i, 5};  R(end + 1, 1) = a{i, 6};
    m{end + 1, 1} = list_method(a{i, 9});  src{end + 1, 1} = 'MacDonald';
  end
end
[~, ~, a] = xlsread(p.lists, 'Scanlon2006_arid');
for i = 3:size(a, 1)
  if ok(a{i, 2}) && ok(a{i, 3})
    v = [NaN NaN NaN];
    for j = 1:3, if ok(a{i, 11 + j}), v(j) = a{i, 11 + j}; end, end
    if isnan(v(3)), w = v(1:2);  v(3) = mean(w(~isnan(w))); end
    if ~isnan(v(3))
      la(end + 1, 1) = a{i, 2};  lo(end + 1, 1) = a{i, 3};  R(end + 1, 1) = v(3);
      m{end + 1, 1} = list_method(a{i, 6});  src{end + 1, 1} = 'Scanlon';
    end
  end
end
[um, ~, im] = unique(m);
key = [round(la * 10), round(lo * 10), im];
[~, ~, g] = unique(key, 'rows');
n = max(g);
T.lon = NaN(n, 1); T.lat = T.lon; T.slon = T.lon; T.slat = T.lon; T.Rf = T.lon; T.nraw = T.lon; T.m = cell(n, 1); T.cont = repmat({''}, n, 1); T.set = T.cont;
for i = 1:n
  r = find(g == i);
  T.slat(i) = la(r(1));  T.slon(i) = lo(r(1));  T.Rf(i) = mean(R(r));  T.nraw(i) = numel(r);
  T.m{i} = um{im(r(1))};  T.set{i} = src{r(1)};
end
T.lon = floor(T.slon * 2) / 2 + 0.25;  T.lat = floor(T.slat * 2) / 2 + 0.25;
T.Pw  = rt_rain(T.lon, T.lat);
T.use = ~(T.Rf > T.Pw);                                 % more recharge than rain is not possible
A = load(p.ai);
[W, wx, wy] = rt_tif(p.wtd);
T.ai = NaN(n, 1);  T.wtd = NaN(n, 1);  T.wtdc = NaN(n, 1);
for i = 1:n
  [d1, ii] = min(abs(A.lon - T.lon(i)));  [d2, jj] = min(abs(A.lat - T.lat(i)));
  if d1 < 0.01 && d2 < 0.01, T.ai(i) = A.ai(ii, jj); end
  r = floor((wy(1) - T.slat(i)) / wy(2)) + 1;  c = floor((T.slon(i) - wx(1)) / wx(2)) + 1;
  T.wtd(i) = W(r, c);
  r = round((wy(1) - (T.lat(i) + 0.25)) / wy(2)) + (1:6);  c = round((T.lon(i) - 0.25 - wx(1)) / wx(2)) + (1:6);
  b = W(r, c);  b = b(~isnan(b));  if ~isempty(b), T.wtdc(i) = mean(b); end
end
T.Rm = NaN(n, 10);  T.Pm = NaN(n, 10);
for k = 1:10
  M = load(fullfile(p.res, sprintf('model_fold%d.mat', k)));
  PP = M.ET + M.runoff_total + M.dTWS;
  for i = 1:n
    ii = find(abs(M.lon - T.lon(i)) < 0.5, 1);  jj = find(abs(M.lat - T.lat(i)) < 0.5, 1);
    T.Rm(i, k) = M.r_gw(ii, jj);  T.Pm(i, k) = PP(ii, jj);
  end
end
T.R = mean(T.Rm, 2);
save(fullfile(p.res, 'places_table.mat'), '-struct', 'T', '-v7');
end

function t = ok(x)
t = isnumeric(x) && ~isempty(x) && ~isnan(x(1));
end

function c = list_method(s)
if ~ischar(s), c = 'none'; return, end
s = upper(strtrim(s));
if strcmp(s, 'WTF'), c = 'WTF';
elseif strncmp(s, 'CMB', 3), c = 'CMB';
elseif strcmp(s, 'T') || strncmp(s, 'ENT', 3) || strncmp(s, 'NOBLE', 5), c = 'tracer';
elseif strncmp(s, 'WB', 2) || strcmp(s, 'L'), c = 'balance';
elseif strcmp(s, 'SMB') || strcmp(s, 'UZ') || strcmp(s, 'EMI'), c = 'soil';
elseif strcmp(s, 'M') || strcmp(s, 'GM') || strcmp(s, 'GW'), c = 'model';
elseif strcmp(s, 'BF'), c = 'baseflow';
else, c = 'none';
end
end
