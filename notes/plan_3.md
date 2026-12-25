# Third step: the published map and rivers near the field sites

Written on 23 December 2026, before any of the new values was compared with the model or with field recharge. Known at
this point: all results of the first two steps. The third factor (recharge beyond baseflow) in humid climates was 1.23
[1.00-1.45] with all cells and 0.99 [0.83-1.16] with each block once, which the rule of plan_2.md calls undecided. Only
places, areas, record lengths and climate of the new rivers were looked at, to see how many there are.

New data
1. The map of runoff and baseflow of Cheng et al. (2025, Water Resources Research 61, e2025WR039863),
   https://doi.org/10.5281/zenodo.17431956. It is the published version of the map used so far (2023) and rests on 1461
   catchments instead of 1226.
2. Daily flow of 5356 rivers in 25 countries, GRDC-Caravan 0.6 (Faerber et al., 2025),
   https://doi.org/10.5281/zenodo.15349031. Used: the 21 countries that are not in the five CAMELS tables, among them
   South Africa, Namibia and Liberia.

Which rivers
- catchment up to 10,000 km2, as before;
- at least 3650 days with a value; area of the catchment known within 10% (quality High or Medium in the data);
- reservoirs hold less than 10% of the yearly flow (HydroATLAS), because dams smooth the flow and raise the index;
- index from the daily flow with the same filter as before (Ladson et al., 2013);
- main group: snow below 20% of precipitation, for all countries, because the filter counts snowmelt as baseflow. All
  rivers together are given as a check.

A. The split of plan_2.md again with the published map
Same rule. The published map replaces the older one in the report, whatever it gives. The older one is kept as a check.

B. Share of baseflow in more countries
Index of the rivers divided by the share in the model cell, as before. Same rule: in humid climates the share of the
model is too low if, with each block counted once, the whole 95% interval lies above 1. Africa is given on its own.

C. Recharge beyond baseflow with measured rivers
For each humid field cell, all rivers of the main group within 100 km and in the same climate. Baseflow of a river: index
times mean flow. The third factor contains no value of the model, so field cells where the model is empty are used too.
  direct    (Rf + 1) / (B + 1), B the geometric mean of the rivers
  carried   the map carries the value of the rivers to the site: ln B(site) = ln map(site) + mean of
            [ln B(river) - ln map(river)], each with 1 mm added. This takes out the difference in rain and relief between
            the site and the rivers. Only the pattern of the map is used, not its level.
Decision, on the carried values in humid climates, all cells and each block of 5 x 5 degrees once (4000 draws):
- interval above 1 in both: something beyond baseflow is needed (a second outlet or a bias of the field values);
- interval contains 1 and stays below 1.25 in both: one outlet is enough at this scale;
- otherwise undecided. Also undecided if the direct values, each block once, lie wholly on the other side of 1.

Checks for C: 50 and 200 km; only field values with a recorded method; without field values that come from baseflow or
from models; without the study of Virginia; only cells with a value of the model; rivers of the five tables alone;
medians; Africa, Australia, North America; dry climates (reported, not used for the decision).
