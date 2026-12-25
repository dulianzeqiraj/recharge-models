function [x, id, s] = rt_table(f, sep, name)
% Read columns of a text table with a header line. Lines that start with # are left out.
% f: file, sep: separator, name: names of the columns to read.
% x: one column of numbers for each name (missing values and text give NaN), id: first column as text,
% s: the columns of x as text.
fid = fopen(f, 'r');
if fid < 0, error('rt_table: cannot open %s', f); end
t = fread(fid, Inf, 'uint8')';  fclose(fid);
t(t > 127) = '-';                                    % letters outside ASCII are only in names
t = strsplit(strtrim(strrep(char(t), char(13), '')), char(10));
t = t(cellfun('isempty', regexp(t, '^\s*(#|$)', 'once')));
h = strtrim(strsplit(strrep(t{1}, '"', ''), sep, 'CollapseDelimiters', false));
c = zeros(1, numel(name));
for j = 1:numel(name), c(j) = find(strcmp(h, name{j})); end
n = numel(t) - 1;  s = cell(n, numel(name));  id = cell(n, 1);
for i = 1:n
  w = cut(t{i + 1}, sep);
  if numel(w) ~= numel(h), error('rt_table: %s, line %d has %d columns, not %d', f, i + 1, numel(w), numel(h)); end
  s(i, :) = w(c);  id{i} = w{1};
end
x = str2double(s);
end

function w = cut(s, sep)
% Split one line; a separator inside quotes does not count.
if any(s == '"'), s = regexprep(s, '"[^"]*"', '-'); end
w = strsplit(s, sep, 'CollapseDelimiters', false);
end
