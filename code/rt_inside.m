function k = rt_inside(ring, x, y)
% Points inside a polygon with several rings (holes, islands): a line from the point to the east crosses the rings an
% odd number of times. The crossings are found once for all points of the same latitude.
% ring: cell with closed rings, columns lon, lat;  x, y: columns with the points;  k: true for the points inside
n = numel(ring);  e = cell(n, 1);
for j = 1:n, r = ring{j};  e{j} = [r(1:end-1, :), r(2:end, :)]; end
e = cell2mat(e);  k = false(size(x));
near = find(x >= min(e(:, 1)) & x <= max(e(:, 1)) & y >= min(e(:, 2)) & y <= max(e(:, 2)));
if isempty(near), return, end
[u, ~, g] = unique(y(near));  [~, o] = sort(g);  last = cumsum(accumarray(g(:), 1));  first = [1; last(1:end-1) + 1];
for i = 1:numel(u)
  c = (e(:, 2) > u(i)) ~= (e(:, 4) > u(i));  a = e(c, :);
  z = a(:, 1) + (u(i) - a(:, 2)) ./ (a(:, 4) - a(:, 2)) .* (a(:, 3) - a(:, 1));
  j = near(o(first(i):last(i)));  t = x(j);
  k(j) = mod(sum(repmat(z(:), 1, numel(j)) > repmat(t(:)', numel(z), 1), 1), 2) == 1;
end
end
