function b = rt_separate(q)
% Baseflow index of one river by five separations of its daily flow q (NaN: no value). Columns of b:
%   filter of Lyne and Hollick with 0.925, 0.95 and 0.98, three passes (Ladson et al., 2013)
%   smoothed minima of five days (Institute of Hydrology, 1980)
%   filter of Chapman and Maxwell, whose index cannot pass 0.5
% Every record of more than 30 days without a gap is separated on its own; the index is the mean of the records weighted
% with their length.
v = [0; ~isnan(q(:)); 0];  d = diff(v);  i1 = find(d == 1);  i2 = find(d == -1) - 1;  s = zeros(1, 5);  w = zeros(1, 5);
for k = find(i2 - i1 >= 30)'
  x = q(i1(k):i2(k));  m = numel(x);
  if sum(x) <= 0, continue, end
  y = [lyne(x, 0.925), lyne(x, 0.95), lyne(x, 0.98), minima(x), limited(x, 0.98)];
  g = ~isnan(y);  s(g) = s(g) + m * y(g);  w(g) = w(g) + m;
end
b = s ./ w;
end

function b = lyne(x, a)
m = numel(x);  y = pass([x(31:-1:2); x; x(m-1:-1:m-30)], a);
y = flipud(pass(flipud(y), a));  y = max(pass(y, a), 0);
b = sum(y(31:30+m)) / sum(x);
end

function y = pass(x, a)
c = (1 + a) / 2;  f = filter(c * [1 -1], [1 -a], x, (1 - c) * x(1));  y = x - max(f, 0);
end

function b = minima(x)
% Smallest flow of each five days; a turning point is one with 0.9 of it not above its two neighbours; straight lines
% between turning points, never above the flow. The index covers the days from the first to the last turning point.
n = floor(numel(x) / 5);  b = NaN;
if n < 3, return, end
[z, i] = min(reshape(x(1:5*n), 5, n), [], 1);  t = i + 5 * (0:n-1);
j = find(0.9 * z(2:end-1) <= z(1:end-2) & 0.9 * z(2:end-1) <= z(3:end)) + 1;
if numel(j) < 2, return, end
d = (t(j(1)):t(j(end)))';  y = min(interp1(t(j)', z(j)', d), x(d));
if sum(x(d)) > 0, b = sum(y) / sum(x(d)); end
end

function b = limited(x, k)
% Chapman and Maxwell: b(i) = k/(2-k) b(i-1) + (1-k)/(2-k) x(i), never above the flow.
y = filter((1 - k) / (2 - k), [1, -k / (2 - k)], x, k / (2 - k) * x(1) / 2);
b = sum(min(y, x)) / sum(x);
end
