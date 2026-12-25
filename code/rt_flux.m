function v = rt_flux(p, model, flux, lon, lat)
% Mean flux of a global model, mm/yr, in the half-degree cells with the centres lon, lat; flux is 'qr', 'qtot' or 'evap'.
% Where a model has no land cell its files give zero for recharge, runoff and evaporation alike, whatever the rain. Such a
% cell holds no data of the model and is returned as NaN.
f = @(s) rt_pick(fullfile(p.isimip, model, [s '.csv']), lon, lat);
v = f(flux);  v(f('qr') == 0 & f('qtot') == 0 & f('evap') == 0) = NaN;
end
