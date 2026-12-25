function rt_main(part)
% Steps 1 to 3: recharge of the published H2MV model against recharge estimated in the field.
% rt_main             all parts in this order
% rt_main('cells')    one part: model, aridity, tables, outlet, climate, slopes, cells, places, pairs,
%                     split, rivers, rivers2023, catchments, gauges, near, figure
% The numbers of each part are written to results/<part>.json. See README.md for the data.
parts = {'model', 'aridity', 'tables', 'outlet', 'climate', 'slopes', 'cells', 'places', 'pairs', 'split', 'rivers', ...
         'rivers2023', 'catchments', 'gauges', 'near', 'figure'};
if nargin < 1, part = parts; elseif ischar(part), part = {part}; end
p = rt_paths();
for i = 1:numel(part)
  switch part{i}
    case 'model',   rt_model(1:10);
    case 'aridity', rt_aridity();
    case 'tables',  rt_field();  rt_places();
    case 'outlet'
      S = rt_outlet();
      S.coastal_cell = rt_cell(19.5, 41.5);  S.next_cell = rt_cell(20.5, 41.5);
      write_json(fullfile(p.res, 'outlet.json'), S);
    case 'climate'
      T = load(fullfile(p.res, 'field_table.mat'));
      S.counts  = counts(T);
      S.classes = rt_climate(T, 4000);
      S.groups  = rt_groups(T, 4000);
      write_json(fullfile(p.res, 'climate.json'), S);
    case 'slopes'
      T = load(fullfile(p.res, 'field_table.mat'));
      name = {'WTF', 'CMB', 'tracer', 'balance', 'none', 'all', 'all, P/PET below 0.5', 'all, P/PET 0.5 or more'};
      set1 = {{'WTF'}, {'CMB'}, {'tracer'}, {'balance'}, {'none'}, [], [], []};
      lim  = [0 Inf; 0 Inf; 0 Inf; 0 Inf; 0 Inf; 0 Inf; 0 0.5; 0.5 Inf];
      for k = 1:numel(name)
        r = rt_slope(T, set1{k}, struct('nb', 2000, 'aimin', lim(k, 1), 'aimax', lim(k, 2)));
        S.group(k) = struct('name', name{k}, 'n', r.n, 'growth', r.G, 'growthci', r.Gci, 'depth', r.depth);
        fprintf('%-24s n %3d  growth from deep to shallow %.2f [%.2f %.2f]\n', name{k}, r.n, r.G, r.Gci);
      end
      write_json(fullfile(p.res, 'slopes.json'), S);
    case 'cells'
      T = load(fullfile(p.res, 'field_table.mat'));
      S.checks = rt_checks(T, 2000);
      write_json(fullfile(p.res, 'cells.json'), S);
    case 'places'
      L = load(fullfile(p.res, 'places_table.mat'));
      S.counts = counts(L);
      S.above_rain = sum(L.Rf > L.Pw);
      S.checks = rt_checks(L, 2000);
      S.wider      = brief(rt_contrast(L, {'WTF', 'balance'}, {'CMB', 'tracer'}, struct('nb', 4000)));
      S.wider_step = brief(rt_contrast(L, {'WTF', 'balance'}, {'CMB', 'tracer'}, struct('nb', 4000, 'step', 8)));
      write_json(fullfile(p.res, 'places.json'), S);
    case 'pairs'
      L = load(fullfile(p.res, 'places_table.mat'));
      S.pairs = rt_pairs(L);  S.both = rt_both();
      write_json(fullfile(p.res, 'pairs.json'), S);
    case 'split'
      S = rt_split();
      write_json(fullfile(p.res, 'split.json'), S);
    case 'rivers'
      S = rt_rivers(4000);
      write_json(fullfile(p.res, 'rivers.json'), S);
    case 'rivers2023'
      S = rt_rivers(4000, true);
      write_json(fullfile(p.res, 'rivers_2023.json'), S);
    case 'catchments'
      S = rt_catchments();
      write_json(fullfile(p.res, 'catchments.json'), S);
    case 'gauges'
      S = rt_gauges(4000);
      write_json(fullfile(p.res, 'gauges.json'), S);
    case 'near'
      S = rt_near(4000);
      write_json(fullfile(p.res, 'near.json'), S);
    case 'figure',  rt_figure();
    otherwise, error('rt_main: unknown part %s', part{i});
  end
  clear S
end
end

function c = counts(T)
% Number of estimates by field method: used, and used with a value of the model.
name = {'WTF', 'CMB', 'tracer', 'balance', 'soil', 'model', 'baseflow', 'none'};
c.total = numel(T.use);  c.used = sum(T.use);  c.in_model = sum(T.use & ~isnan(T.R));
c.method = name;
for i = 1:numel(name)
  q = T.use & strcmp(T.m, name{i});
  c.n(i) = sum(q);  c.n_in_model(i) = sum(q & ~isnan(T.R));
end
end

function b = brief(w)
b = struct('n1', w.n1, 'n2', w.n2, 'near', w.near, 'F', w.F, 'Fci', w.Fci, 'level', w.level, 'levelci', w.levelci);
end

function write_json(f, S)
fid = fopen(f, 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
fprintf('written: %s\n', f);
end
