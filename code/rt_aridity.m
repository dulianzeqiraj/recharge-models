function rt_aridity()
% Half-degree means of P/PET from the 30 arc-second raster of Zomer et al. (2022), version 3.1.
% Pixels with value 0 (sea, no data) are left out. The raster needs about 1.6 GB of memory.
p = rt_paths();
A = imread(p.airaw);                                   % 18000 x 43200, from 90 N to 60 S, values x 10000
if size(A, 1) ~= 18000 || size(A, 2) ~= 43200, error('rt_aridity: unexpected size of the raster'); end
lon = (-179.75:0.5:179.75)';  lat = (89.75:-0.5:-59.75)';
ai  = NaN(720, 300);
for j = 1:720
  c = double(A(:, (j - 1) * 60 + (1:60)))';            % 60 columns of pixels, one strip of half-degree cells
  c = reshape(c, 3600, 300);                           % one column for each cell
  n = sum(c > 0, 1);
  m = sum(c, 1) ./ n * 1e-4;
  m(n == 0) = NaN;
  ai(j, :) = m;
end
save(p.ai, 'lon', 'lat', 'ai', '-v7');
fprintf('P/PET: %d half-degree cells with a value\n', sum(~isnan(ai(:))));
end
