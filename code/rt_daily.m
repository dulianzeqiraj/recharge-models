function [q, day] = rt_daily(f)
% Daily flow of one river (mm/day) from a table of GRDC-Caravan: column streamflow, one value for each day from
% the first to the last date. Missing and negative values give NaN. day: first date as a serial number.
fid = fopen(f, 'r');
if fid < 0, error('rt_daily: cannot open %s', f); end
t = fread(fid, [1 Inf], 'uint8');  fclose(fid);
t = t(t ~= 13);
if t(end) ~= 10, t(end + 1) = 10; end
h = strsplit(char(t(1:find(t == 10, 1) - 1)), ',');  m = numel(h);  k = find(strcmp(h, 'streamflow'));
s = find(t == ',' | t == 10);                            % end of every field
if isempty(k) || ~strcmp(h{1}, 'date') || mod(numel(s), m) ~= 0, error('rt_daily: unexpected table in %s', f); end
s = reshape(s, m, []);  n = size(s, 2) - 1;              % the first line holds the names
D = t(bsxfun(@plus, s(m, 1:n)' + 1, 0:9)) - 48;          % year-month-day
c = datenum(D(:, 1:4) * [1000; 100; 10; 1], D(:, 6:7) * [10; 1], D(:, 9:10) * [10; 1]);
a = s(k - 1, 2:end) + 1;  b = s(k, 2:end) - 1;           % first and last character of the flow
j = find(b >= a);  w = zeros(1, numel(t) + 1);  w(a(j)) = 1;  w(b(j) + 1) = -1;
t(cumsum(w(1:end-1)) == 0) = ' ';
v = sscanf(char(t), '%f');
if numel(v) ~= numel(j), error('rt_daily: flow without a number in %s', f); end
x = NaN(n, 1);  x(j) = v;  x(x < 0) = NaN;
day = c(1);  q = NaN(c(end) - day + 1, 1);  q(c - day + 1) = x;
end
