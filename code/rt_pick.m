function v = rt_pick(f, lon, lat)
% Value of the half-degree cell with the centre lon, lat (columns of the file: lat, lon, value). Each file is read once.
persistent name key val
if isempty(name), name = {};  key = {};  val = {}; end
i = find(strcmp(name, f));
if isempty(i)
  fid = fopen(f);  C = textscan(fid, '%f %f %f', 'Delimiter', ',', 'HeaderLines', 1);  fclose(fid);
  i = numel(name) + 1;  name{i} = f;  val{i} = C{3};
  key{i} = round((C{1} + 90) * 4) * 10000 + round((C{2} + 180) * 4);
end
[ok, k] = ismember(round((lat + 90) * 4) * 10000 + round((lon + 180) * 4), key{i});
v = NaN(numel(lon), 1);  v(ok) = val{i}(k(ok));
end
