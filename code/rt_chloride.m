function [L, n] = rt_chloride(p, lon, lat, u)
% Recharge from chloride (Lee et al., 2024) in the half-degree cells of the rows u: map and bores. n: number of bores.
d = fullfile(p.root, 'australia');  L = NaN(numel(lon), 2);  n = zeros(numel(lon), 1);
M = dlmread(fullfile(d, 'aus_0p05_r50.txt'), ' ', 6, 0);  M = M(:, 1:841);  M(M == -999) = NaN;
if ~isequal(size(M), [681 841]), error('rt_chloride: unexpected size of the map'); end
gx = 112 + 0.05 * (0:840);  gy = -10 - 0.05 * (0:680)';                                         % centres of the cells
fid = fopen(fullfile(d, 'dat07_u.csv'));  h = strsplit(strtrim(fgetl(fid)), ',');
c = [find(strcmp(h, 'lon')), find(strcmp(h, 'lat')), find(strcmp(h, 'Recharge RC 50% mm/y'))];
w = repmat({'%*s'}, 1, numel(h));  w(c) = {'%f'};  C = textscan(fid, [w{:}], 'Delimiter', ',');  fclose(fid);
[~, o] = sort(c);  C(o) = C;  bx = C{1};  by = C{2};  br = C{3};                              % the columns come in the order of the file
for i = find(u)'
  a = part(abs(gy - lat(i))) .* cosd(gy);  b = part(abs(gx - lon(i)));  y = find(a > 0);  x = find(b > 0);
  if ~isempty(y) && ~isempty(x)
    w = a(y) * b(x);  z = M(y, x);  k = ~isnan(z);
    if any(k(:)), L(i, 1) = sum(w(k) .* z(k)) / sum(w(k)); end
  end
  k = find(bx >= lon(i) - 0.25 & bx < lon(i) + 0.25 & by >= lat(i) - 0.25 & by < lat(i) + 0.25 & ~isnan(br));  n(i) = numel(k);
  if numel(k) < 5, continue, end
  [~, ~, e] = unique(floor((bx(k) - 111.975) / 0.05) * 1000 + floor((by(k) + 44.025) / 0.05));  % one value for each cell
  L(i, 2) = exp(mean(accumarray(e, log(br(k))) ./ accumarray(e, 1)));
end
end

function w = part(d)
% Part of a cell of the map that lies within 0.25 degrees of the centre: all, one half on the edge, or nothing.
w = double(d < 0.25 - 1e-6) + 0.5 * double(abs(d - 0.25) <= 1e-6);
end
