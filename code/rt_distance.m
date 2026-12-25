function D = rt_distance(lon1, lat1, lon2, lat2)
% Distance (km) between every point of the first list (rows) and every point of the second (columns).
r = pi / 180;  n = numel(lon1);  m = numel(lon2);
a = repmat(lat1(:) * r, 1, m);  b = repmat(lat2(:)' * r, n, 1);
h = sin((a - b) / 2) .^ 2 + cos(a) .* cos(b) .* sin((repmat(lon1(:), 1, m) - repmat(lon2(:)', n, 1)) * r / 2) .^ 2;
D = 2 * 6371 * asin(min(1, sqrt(h)));
end
