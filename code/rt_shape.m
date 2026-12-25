function [ring, name] = rt_shape(f)
% Polygons of a shapefile and the first column of its table.
% f: name of the file without extension
% ring{i}: cell with the rings of polygon i, each with the columns lon, lat;  name{i}: its text in the table
fid = fopen([f '.shp'], 'r');
if fid < 0, error('rt_shape: cannot open %s.shp', f); end
b = fread(fid, Inf, '*uint8');  fclose(fid);
ring = {};  pos = 100;  n = 0;
while pos + 8 < numel(b)
  len = 2 * double(typecast(b(pos+8:-1:pos+5), 'int32'));                  % length of the record in bytes, high byte first
  c = pos + 8;  n = n + 1;
  if typecast(b(c+1:c+4), 'int32') ~= 5, error('rt_shape: record %d is not a polygon', n); end
  k = double(typecast(b(c+37:c+40), 'int32'));  m = double(typecast(b(c+41:c+44), 'int32'));
  first = double(typecast(b(c+45:c+44+4*k), 'int32'));  e = c + 44 + 4 * k;
  xy = reshape(typecast(b(e+1:e+16*m), 'double'), 2, m)';  last = [first(2:end); m];
  ring{n} = cell(k, 1);
  for j = 1:k, ring{n}{j} = xy(first(j)+1:last(j), :); end
  pos = c + len;
end
fid = fopen([f '.dbf'], 'r');  b = fread(fid, Inf, '*uint8')';  fclose(fid);
rows = double(typecast(b(5:8), 'int32'));  head = double(typecast(b(9:10), 'uint16'));  wide = double(typecast(b(11:12), 'uint16'));
size1 = double(b(33 + 16));                                                % width of the first column
if rows ~= n, error('rt_shape: %d polygons and %d rows', n, rows); end
name = cell(n, 1);
for i = 1:n
  s = head + (i - 1) * wide + 1;                                           % the first byte marks deleted rows
  name{i} = strtrim(char(b(s+1:s+size1)));
end
end
