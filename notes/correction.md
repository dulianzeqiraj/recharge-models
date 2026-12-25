# Correction: cells where a model has no data

Written on 23 December 2026, after step 12.

What was found. The files of the eight models (Gnann et al., 2023) hold no mark for a missing value. Where a model has no land
cell, recharge, runoff and evaporation are all written as zero, whatever the rain. The programs of steps 4 to 12 read these
zeros as values. The rule of step 4 says that a cell is used if every one of the eight models has recharge and runoff there,
so such cells had to be left out.

How many. Of 63,297 cells: CLM4.5 4,088, CWatM 688, PCR-GLOBWB 631, JULES-W1 107, LPJmL 91, WaterGAP2 42, H08 1, MATSIRO 1.
In the data of the article only CLM4.5 is affected: no humid field cell, one dry field cell, 16 rivers in humid and 5 rivers in
dry climates, two of the humid ones within 100 km of a field cell.

What was done. rt_flux.m returns no value where the three fluxes are all zero, and every program reads the models through it.
All programs that use a model were run again.

What changed. Field cells: humid 189 as before, dry 388 to 387. Rivers: humid 2,252 to 2,236, dry 442 to 437; rivers near the
humid field cells 562 to 560.
- Humid field cells with the map of runoff (Table 3): no number changed.
- Rivers near the humid field cells: CLM4.5 from 0.67 to 0.66, all other changes in the third digit, no verdict changed.
- All humid rivers: runoff ratio of CLM4.5 from 0.87 (1.01) to 0.83 (0.90). With the rivers of step 10 CLM4.5 now has too much
  runoff (before: undecided). The interval of the mean of eight ends at 1.00, so its verdict in step 5 stands on the limit.
- Share, step 9: with five-day minima the mean of eight is no longer above 1 in both ways of counting. The numbers of models
  with too small a share (6, 6, 2 and 6 of 8) are as before.
- Reaction to rain at all humid rivers: JULES-W1 from "too strongly" to "undecided".
No conclusion of the article rests on a verdict that changed.


# Correction: a single month averaged as a year

Written on 23 December 2026, after the first correction.

What was found. The program that made the files of the eight models (process_fluxes_and_storages of Gnann et al., 2023) cuts
the monthly recharge and evaporation of all models but CWatM from January 1975 to January 2005, both included. It then forms 31
yearly sums, the last of which holds one month, and averages them. The published values are therefore too low by the factor
(30 + 1/12) / 31 = 0.970. Months of 30 days make all monthly fluxes, also those of CWatM, too low by 360 / 365.25 = 0.986. Step 11
knew only the second factor. The runoff of these models is made from daily values of 1991 to 2000 and is not affected.

How it was tested (rt_closure.m, closure.json). Where little water runs off, evaporation must be equal to rain minus runoff. In
cells between 45 degrees south and north, with more than 200 mm/yr of rain and a runoff below a tenth of it, the median of
evaporation (months of the right length) over rain minus runoff is 1.005 in CWatM, which has whole years, and 0.977 in CLM4.5,
0.966 in H08, 0.971 in JULES-W1, 0.961 in LPJmL, 0.974 in PCR-GLOBWB and 0.972 in WaterGAP2. The balance of MATSIRO does not close.

What was done. rt_months.m gives the full factor, 1.0455 for seven models and 1.0146 for CWatM. Evaporation is multiplied by it in
rt_balance.m, rt_response.m and rt_by_climate.m. Recharge is used as published in the main tables, because the rules were written
for it. The same tables with recharge times the factor are the last choice of rt_choices.m ("recharge of whole years").

What changed.
- Step 11 near the humid field cells: the runoff ratio of the mean of seven models goes from 0.74 (0.75) with the published runoff
  to 0.70 (0.67) with the factor of the note and to 0.74 (0.70) with the full factor. The rule of the note is met in both cases, for
  the mean and for CLM4.5, CWatM and LPJmL. The version with the factor of the note is kept in balance_plan_11.json.
- Shares of the seven models above 1 in humid climates: 6, 6, 4 and 6 with the factor of the note, 6, 5, 2 and 5 with the full one.
- Classes of climate: the ratios of evaporation are about 3% lower than before; the runoff is the same.
- Recharge of whole years: no verdict of the tables with the map changes, in humid or dry climates. With the rivers near the dry
  field cells one changes: the mean of eight models has too much recharge (before: undecided).
