# Ninth step: baseflow by four separations for all rivers, and near the field sites

Written on 23 December 2026, after the daily flows named below had been downloaded and before any of them was separated.
Looked at so far: the lists of files, their first lines, the marks for missing days, and the number of rivers near the
field sites by country.

Why. Two results of the article use baseflow, which is computed and not measured.
1. The share of recharge in the runoff of the models was compared with four separations on 987 rivers in humid climates
   (sixth step), because daily flow was at hand for two of the six tables only.
2. Field recharge against the baseflow of the rivers within 100 km (third step, part C) rests on one filter: humid 1.16 with
   all cells and 1.00 with each block once, dry 2.11 and 2.07.
Now the daily flow of the other four tables is added, so every river of the table is separated in the same way.

Data. CAMELS for the United States (daily flow of 1980-2014; Newman et al., 2015), Brazil (Chagas et al., 2020), India
(Mangukiya et al., 2025) and Switzerland (Hoege et al., 2023). All days with a value are used. The values of the sixth step
are kept for Australia and GRDC-Caravan. Mean runoff stays the one of the table of rivers. Separations: filter 0.925, 0.95,
0.98 (three passes) and minima of five days, by the program of the sixth step.

Check before the comparison. The index of the filter 0.925 from the daily flow against the index published in the four
tables: at least 90% of the rivers of each table within 0.05. If a table fails, the reason is looked for first, and it is
reported. A table that still fails is left out of the four separations.

A. Share, all rivers with daily flow in the main group (catchment up to 10,000 km2, snow below 20%, all eight models
present), as in the fifth step. Ratio: index / ((Rm + 1)/(Qm + 1)). The rule of the sixth step is kept: "holds for every
method" if with each of the four methods at least five of the eight models have the ratio above 1 with the whole interval in
both weightings; otherwise "depends on the method", and the methods that break it are named. H2MV is given as well.

B. Near the field sites, with the cells and the rivers of the third step, part C: rivers within 100 km and in the same
climate, value carried from the river to the site with the pattern of the map. For each separation the ratio
(Rf + 1)/(B + 1), geometric means over the cells and with each block of 5 x 5 degrees once, 4000 draws of blocks.
    humid   rule of the third step for each separation: "something beyond baseflow is needed" if the interval lies above 1
            in both weightings; "one outlet is enough" if it contains 1 and ends below 1.25 in both; otherwise "undecided"
    dry     "recharge beyond baseflow at the field sites, whatever the separation" if with each of the four separations both
            lower limits lie above 1.25; otherwise the separations on each side are named
The filter 0.925 gave the largest index of the four in the sixth step. So in dry climates the ratio can hardly fall. Open is
how far it rises in humid climates.

C. Contrast near the field sites: ratio in dry climates / ratio in humid climates with the same separation, blocks of both
drawn together. "Holds for any constant error of the baseflow" if with each of the four separations both lower limits lie
above 1. This concerns the places where recharge was measured. Whole catchments in Australia did not confirm it (eighth
step), so the wording of the article for dry climates stays "open" whatever comes out here.

For information, not part of the rules: rivers within 50 and 200 km; without Virginia; river value used as it is, without
the map; medians; the runoff of the rivers against each model by region.
