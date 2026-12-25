# Eighth step: Australia, the recharge of a whole catchment against the baseflow of its own river

Written on 23 December 2026 after the data had been downloaded and before any recharge was compared with a river. Read so
far: the names of the columns, the number of rows, the two programs and the abstract of the authors (means 43.5 mm/yr of the
bores and 22.7 mm/yr of the map), the list of the catchments.

Why. In dry climates the field recharge is about twice the baseflow of the rivers within 100 km: 2.11 | 2.07 (all cells |
each block once), and 2.01 [1.37-2.93] | 1.70 [1.06-2.54] in the 99 cells of Australia. Two explanations are left. Part of
the recharge never reaches a river, so an aquifer needs a second outlet; or the field sites lie where recharge is larger than
in the land around them. In Australia the chloride of 98,568 bores and a map made from them (Lee et al., 2024) give recharge
nearly everywhere, so the recharge of a whole catchment can be set against the baseflow at its own outlet.

Data.
    recharge from the map    mean over the cells of 0.05 degrees with the centre inside the boundary, map R50, weighted
                             with the cosine of the latitude; a catchment without such a centre takes the cell of its centroid
    recharge from the bores  bores inside the boundary, column "Recharge RC 50%"; geometric mean for each cell of 0.05
                             degrees, then the geometric mean of these cells; at least 5 bores
    baseflow                 index x mean runoff, daily flow of CAMELS-AUS version 2 (Fowler et al., 2024), with the four
                             separations of the sixth step: filter 0.925, filter 0.95, filter 0.98, minima of five days
Catchments up to 10,000 km2 with snow below 20%; dry: P/PET below 0.5, humid: from 0.5, as before (116 and 427 rivers).
Ratio (R + 1)/(B + 1) in mm/yr; geometric means over the catchments and with each block of 5 x 5 degrees once; 95% intervals
from 4000 draws of the blocks.

The test is hard on a second outlet. After land has been cleared the chloride of the groundwater still shows the older,
smaller recharge, and plants that drink from the groundwater leave its chloride behind. Both make the recharge too small.

Rule 1, dry climates, eight combinations (two recharges, four separations):
    "second outlet proven"       all eight have both lower limits above 1.25
    "no sign of a second outlet" all eight have both upper limits below 1.25
    otherwise                    "not decided"; the combinations on each side are named.

Rule 2, contrast C = ratio in dry climates / ratio in humid climates, same recharge and same separation, the blocks of both
drawn together. If the true baseflow is a constant times the computed one, and the true recharge a constant times that of the
chloride, both constants cancel, and in humid climates baseflow cannot exceed recharge. Then at least 1 - 1/C of the dry
recharge does not reach the river. "Proven for any constant error" if all eight have both lower limits of C above 1.

For information, not part of the rules: catchments not nested in another one; all sizes; at least 20 bores; arithmetic mean
of the bores; dry below 0.35 and below 0.65; 0.1 and 5 mm added in place of 1 mm; the maps R05 and R95.

What each outcome does to the article. Proven by rule 1: the need for a second outlet in dry climates becomes a main result.
Rule 2 only: the article claims the contrast, not the level. Neither: the factor 2 of the field sites is written as a result
of where recharge was measured, or as open, and the message rests on humid climates alone.
