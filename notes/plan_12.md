# Twelfth step: does the use of water by people explain the runoff that the models have in excess?

Written on 23 December 2026. Known at this point: all results of the first eleven steps, and the attributes of the
catchments named below (their ranges, not their link with any result).

Why. The runoff of the models is the water that leaves the soil and the groundwater of a cell, before people take any of it
from a river. A measured river has lost what was taken upstream and evaporated. A runoff ratio below 1 could come from this.

Rivers with little water use, taken from the main group of the fifth step:
    United States   all; the basins of CAMELS belong to the Hydro-Climatic Data Network 2009, chosen for little disturbance
    Australia       no impoundment and no diversion (impound_fac = 0, flow_div_fac = 0) and at most 1% of the catchment
                    irrigated (sum of lc05_irrcrop, lc06_irrpast and lc07_irrsuga)
    GRDC-Caravan    at most 1% of the catchment irrigated (ire_pc_sse); reservoirs hold less than 10% of the yearly flow, as
                    before
    Brazil, India, Switzerland   left out, because the tables at hand say nothing about water use

Quantities: runoff ratio (q + 1)/(Qm + 1), as in the seventh step (rivers within 100 km of the field cells and in the same
climate) and as in the fifth step (all rivers), eight models and their mean. Means over the cells or rivers and the same with
each block of 5 x 5 degrees once; 95% intervals from 4000 draws of blocks.

Rule, humid climates near the field sites, for CLM4.5, CWatM, LPJmL and the mean of eight: "not from the use of water" if both
upper limits lie below 1 with these rivers; otherwise "undecided", and the article then says that water use may be part of the
reason. For information: all humid rivers, dry climates, and the same without GRDC-Caravan.
