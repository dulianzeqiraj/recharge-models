# Field values that come from river flow

Written on 24 December 2026, after all results were known. This check had no rule written in advance. Its first numbers had been seen
before this note was written.

What was found. Forty of the 189 humid field cells lie in Virginia (United States) and use one study, Sanford et al. (2012). The
published table gives the technique of 39 of them as "water budget" and that of one as a model. The report itself says that
recharge was the net groundwater discharge plus the evapotranspiration of the river banks. The discharge was found by separating
the flow of 48 rivers with the specific conductance of the water, and regressions carried it to the counties. These values are
therefore not independent of river flow. Step 4 had named two checks, without Virginia and without values from baseflow or models.
The second one looked at the technique in the table and so kept 39 of these cells.

What was done. rt_values.m repeats the ratios at the field cells (recharge, runoff with the map, recharge per unit of runoff, and
the runoff with the rivers within 100 km) for these groups:
- without the techniques "baseflow" and "model";
- the same, and without Virginia ("not derived");
- the same, and without every source whose title names river flow, baseflow or a model;
- only values with a named technique;
- without Australia;
- with the chloride of the bores of Lee et al. (2024) in the 60 humid and 158 dry cells of Australia that have at least five bores;
- humid cells and rivers with P/PET from 0.5 to 0.65, and with at least 0.65, 0.75 and 1.
It adds the median and the geometric mean of the eight models, and the mean of seven models with each one left out in turn. The
file values.json holds all of it, and `changed` lists the verdicts that differ from those of the article.

What it shows for the mean of the eight models in humid climates (all cells, in brackets each block of 5 x 5 degrees once).
- Recharge, field over models: 0.94 (0.78) with all values, 0.79 (0.76) without the derived ones. The second result lies below 1 in
  both ways of counting: the models have too much recharge.
- Runoff with the map: 0.64 (0.61) with all values, 0.58 (0.60) without the derived ones, and below 1 in every group.
- Recharge per unit of runoff: 1.47 (1.28) with all values, 1.37 (1.27) without the derived ones, above 1 in both ways of counting.
  With the bores in Australia it is 1.19 (1.16) and undecided.
- Runoff with the rivers within 100 km: 0.37 (0.42) where P/PET lies between 0.5 and 0.65, and 0.91 (0.94), undecided, where it is
  at least 0.65.
The article reports all of this. Its title was changed for the same reason: it does not call the recharge of the models right.
