function a = rt_months(model)
% Factor that turns the mean of a monthly flux (recharge, evaporation) in the files of the global models into mm/yr.
% The files count months of 30 days, which gives 365.25/360. For seven models the mean is taken over 31 yearly sums, 1975 to
% 2005, the last one of which holds a single month, January 2005. With a twelfth of the flux in January, the sum of 30 years
% and a month is divided by 31, which gives 31/(30 + 1/12). The files of CWatM cover 27 whole years. See rt_closure.
a = 365.25 / 360;
if ~strcmp(model, 'cwatm'), a = a * 31 / (30 + 1 / 12); end
end
