function rt_model(folds)
% Long-term means of the published H2MV simulations, one file per fold.
% folds: numbers of the folds to read (default 1:10).
% Written: model_fold<k>.mat with means in mm/yr on the 1-degree grid (lon x lat).
if nargin < 1, folds = 1:10; end
p = rt_paths();
if ~exist(p.res, 'dir'), mkdir(p.res); end
flux = {'r_gw', 'baseflow', 'runoff_total', 'runoff_surface', 'ET', 'r_soil'};
for k = folds
  f    = fullfile(p.h2mv, sprintf('fold%d.nc', k));
  lon  = double(ncread(f, 'lon'));
  lat  = double(ncread(f, 'lat'));
  t    = double(ncread(f, 'time'));                    % days since 31 January 2001
  dv   = datevec(datenum(2001, 1, 31) + t(:));
  yr   = dv(:, 1);  mo = dv(:, 2);
  nd   = eomday(yr, mo);                               % days of each month
  nt   = numel(nd);
  years = sum(nd) / 365.25;
  M    = struct();
  M.lon = lon(:);  M.lat = lat(:);  M.yr = yr;  M.mo = mo;  M.nd = nd;  M.years = years;
  w    = reshape(nd, 1, 1, nt);
  for i = 1:numel(flux)
    a = double(ncread(f, flux{i}));                    % mm/day, lon x lat x time
    M.(flux{i}) = sum(a .* w, 3) / years;              % mm/yr; a missing month gives NaN
    if i == 1
      M.nvalid = sum(~isnan(a), 3);
      cyc = zeros(numel(lon), numel(lat), 12);
      for m = 1:12, cyc(:, :, m) = mean(a(:, :, mo == m), 3) * mean(nd(mo == m)); end
      M.cycle = cyc;                                   % mean monthly recharge, mm/month
    end
  end
  g   = double(ncread(f, 'GW'));
  s   = double(ncread(f, 'tws'));
  % storage: difference of monthly means, first and last month (227 months apart)
  M.dGW  = (g(:, :, nt) - g(:, :, 1)) / ((nt - 1) / 12);   % mm/yr
  M.dTWS = (s(:, :, nt) - s(:, :, 1)) / ((nt - 1) / 12);
  M.GWmean = mean(g, 3);
  save(fullfile(p.res, sprintf('model_fold%d.mat', k)), '-struct', 'M', '-v7');
  report(k, M);
end
end

function report(k, M)
ok = ~isnan(M.r_gw);
fprintf('fold %d: %d cells, median r_gw %.1f, baseflow %.1f, ET %.1f, runoff %.1f mm/yr\n', k, sum(ok(:)), ...
  median(M.r_gw(ok)), median(M.baseflow(ok)), median(M.ET(ok)), median(M.runoff_total(ok)));
end
