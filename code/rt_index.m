function b = rt_index(Q)
% Baseflow index of daily flows: baseflow / flow, one column of Q for each river (NaN: no value).
% Filter of Lyne and Hollick in the standard form of Ladson et al. (2013): parameter 0.925, three passes
% (forward, backward, forward), 30 values mirrored at both ends. Every record without gaps is filtered
% separately; records of 30 days or less, or without flow, are left out, and the index is the mean of the
% records weighted with their length, as in the script of these authors.
n = size(Q, 2);  b = NaN(1, n);
for j = 1:n
  q = Q(:, j);  v = [0; ~isnan(q); 0];  d = diff(v);
  i1 = find(d == 1);  i2 = find(d == -1) - 1;  s = 0;  w = 0;
  for k = find(i2 - i1 >= 30)'
    x = q(i1(k):i2(k));  m = numel(x);
    y = pass([x(31:-1:2); x; x(m-1:-1:m-30)]);
    y = flipud(pass(flipud(y)));
    y = max(pass(y), 0);
    if sum(x) > 0, s = s + m * sum(y(31:30+m)) / sum(x);  w = w + m; end
  end
  if w > 0, b(j) = s / w; end
end
end

function y = pass(x)
% One pass of the filter: the quick part f(i) = a f(i-1) + (1+a)/2 (x(i) - x(i-1)) is taken off where positive.
a = 0.925;  c = (1 + a) / 2;
f = filter(c * [1 -1], [1 -a], x, (1 - c) * x(1));
y = x - max(f, 0);
end
