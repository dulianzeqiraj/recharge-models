function B = rt_both()
% African places for which MacDonald et al. (2021) record water-table rises together with chloride
% or with other tracers. Their list gives one recharge value for the two methods.
p = rt_paths();
[~, ~, a] = xlsread(p.lists, 'McDonald2021_africa');
B.id = [];  B.country = {};  B.lat = [];  B.lon = [];  B.recharge = [];  B.rain = [];  B.chloride = [];  B.reference = {};
for i = 2:size(a, 1)
  m = {'', ''};
  for j = 1:2, if ischar(a{i, 8 + j}), m{j} = upper(strtrim(a{i, 8 + j})); end, end
  if ~any(strcmp(m, 'WTF')), continue, end
  cl = any(strcmp(m, 'CMB'));  tr = any(strcmp(m, 'ENT'));
  if ~cl && ~tr, continue, end
  B.id(end + 1, 1) = a{i, 1};  B.country{end + 1, 1} = a{i, 3};  B.lat(end + 1, 1) = a{i, 4};  B.lon(end + 1, 1) = a{i, 5};
  B.recharge(end + 1, 1) = a{i, 6};  B.rain(end + 1, 1) = a{i, 19};  B.chloride(end + 1, 1) = cl;  B.reference{end + 1, 1} = a{i, 16};
end
B.places = numel(B.id);  B.with_chloride = sum(B.chloride);
B.studies_chloride = numel(unique(B.reference(B.chloride == 1)));
fprintf('African places with water-table rises and a second method: %d, with chloride %d (%d studies)\n', B.places, B.with_chloride, B.studies_chloride);
end
