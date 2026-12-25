function [R, Q] = rt_eight(p, lon, lat)
% Recharge and runoff (mm/yr) of the models in the cell that holds each point. Columns 1 to 8: the global models of Gnann
% et al. (2023), half-degree cells; 9: their mean; 10: H2MV, one-degree cells. Losses are set to zero.
dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', 'matsiro', 'pcr-globwb', 'watergap2'};
x = floor(lon * 2) / 2 + 0.25;  y = floor(lat * 2) / 2 + 0.25;  R = NaN(numel(lon), 10);  Q = R;
for m = 1:8
  R(:, m) = rt_flux(p, dirs{m}, 'qr', x, y);
  Q(:, m) = rt_flux(p, dirs{m}, 'qtot', x, y);
end
R(R < 0) = 0;  Q(Q < 0) = 0;  R(:, 9) = mean(R(:, 1:8), 2);  Q(:, 9) = mean(Q(:, 1:8), 2);
[R(:, 10), Q(:, 10)] = rt_h2mv(p, lon, lat);
end
