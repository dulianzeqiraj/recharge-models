function [Z, lon, lat] = rt_tif(f, rows)
% Read a single-band float GeoTIFF in geographic coordinates, plain or with LZW compression.
% rows: rows to read of a file with LZW compression (default all); the others stay NaN.
% Z(row, column) with row 1 in the north; lon, lat are the cell edges of the first corner and the steps:
% lon = [west edge, step], lat = [north edge, step].
fid = fopen(f, 'r', 'ieee-le');
if fid < 0, error('rt_tif: cannot open %s', f); end
h = fread(fid, 4, 'uint8');
if h(1) ~= 73 || h(3) ~= 42, fclose(fid); error('rt_tif: little-endian TIFF expected'); end
o = fread(fid, 1, 'uint32');
fseek(fid, o, 'bof');
n = fread(fid, 1, 'uint16');
nc = 0; nr = 0; comp = 0; bits = 0; pred = 1; per = 0; scale = []; tie = [];
for k = 1:n
  fseek(fid, o + 2 + 12 * (k - 1), 'bof');
  tag = fread(fid, 1, 'uint16');  typ = fread(fid, 1, 'uint16');  cnt = fread(fid, 1, 'uint32');
  if typ == 3, v = fread(fid, 1, 'uint16'); cl = 'uint16'; else, v = fread(fid, 1, 'uint32'); cl = 'uint32'; end
  switch tag
    case 256, nc = v;
    case 257, nr = v;
    case 258, bits = v;
    case 259, comp = v;
    case 273, fseek(fid, v, 'bof');  off = fread(fid, cnt, cl);
    case 278, per = v;
    case 279, fseek(fid, v, 'bof');  len = fread(fid, cnt, cl);
    case 317, pred = v;
    case 33550, fseek(fid, v, 'bof');  scale = fread(fid, 3, 'double');
    case 33922, fseek(fid, v, 'bof');  tie = fread(fid, 6, 'double');
  end
end
if bits == 32 && comp == 1 && all(diff(off) == len(1:end-1))
  fseek(fid, off(1), 'bof');
  Z = fread(fid, nc * nr, 'single');
elseif bits == 32 && comp == 5 && pred == 1
  Z = NaN(nc, nr);
  if nargin < 2, rows = 1:nr; end
  for k = unique(ceil(rows(:)' / per))
    fseek(fid, off(k), 'bof');
    r = (k - 1) * per + 1 : min(k * per, nr);
    Z(:, r) = reshape(double(typecast(uint8(unlzw(fread(fid, len(k), 'uint8'), 4 * nc * numel(r))), 'single')), nc, numel(r));
  end
else
  fclose(fid);  error('rt_tif: 32-bit file, plain or LZW, expected');
end
fclose(fid);
Z = reshape(Z, nc, nr)';
Z(Z < -1e30) = NaN;
lon = [tie(4), scale(1)];
lat = [tie(5), scale(2)];
end

function out = unlzw(b, n)
% LZW as in TIFF 6.0. Every string of the table is a piece of the output already written, so the table
% keeps only where it starts and how long it is.
b = [b; 0; 0; 0];  out = zeros(n, 1);  s = zeros(4096, 1);  l = zeros(4096, 1);
two = 2 .^ (0:24);  p = 0;  q = 0;  w = 9;  next = 258;  ps = 0;  pl = 0;
while q < n
  i = floor(p / 8);  v = b(i + 1) * 65536 + b(i + 2) * 256 + b(i + 3);
  c = mod(floor(v / two(25 - (p - 8 * i) - w)), two(w + 1));  p = p + w;
  if c == 257, break, end
  if c == 256, w = 9;  next = 258;  pl = 0;  continue, end
  if c < 256
    m = 1;  out(q + 1) = c;
  elseif c < next
    m = l(c + 1);  out(q + 1 : q + m) = out(s(c + 1) : s(c + 1) + m - 1);
  else
    m = pl + 1;  out(q + 1 : q + pl) = out(ps : ps + pl - 1);  out(q + m) = out(ps);
  end
  if pl > 0, s(next + 1) = ps;  l(next + 1) = pl + 1;  next = next + 1; end
  ps = q + 1;  pl = m;  q = q + m;
  if next >= 2047, w = 12; elseif next >= 1023, w = 11; elseif next >= 511, w = 10; end
end
end
