# Second step: which part of the gap is a second outlet

Written before any value of the baseflow map was compared with field or model recharge. The first results (field over
model recharge by climate and region, the plants' test, Virginia) were already known.

Data: long-term runoff Q and baseflow B from measured rivers, extended to 0.25 degree cells by Cheng et al. (2023),
https://doi.org/10.5281/zenodo.7932122 (TFlow_0.25.tif, BFlow_0.25.tif, mm a year). For each half-degree cell with a field
value: mean of its four cells.

Split of the ratio field / model recharge in each cell (the model has recharge = baseflow = b Q, b the share of baseflow):

    (Rf + 1)/(Rm + 1) = [(b Qo + 1)/(Rm + 1)] * [(Bo + 1)/(b Qo + 1)] * [(Rf + 1)/(Bo + 1)]
                      =        runoff         *    share of baseflow   *   recharge beyond baseflow

o: from the rivers, m: model. Geometric means over the cells, so that the product is exact. Intervals (95%) from
resampling blocks of 5 x 5 degrees, 4000 times; all cells, and each block counted once.

Main group: humid climates (P/PET at least 0.5). Dry climates are reported but not used for the decision.

Decision on the third factor in humid climates:
- interval above 1 in both weightings: something beyond baseflow is needed (a second outlet or a bias of the field values);
- interval contains 1 and stays below 1.25 in both weightings: one outlet is enough at this scale;
- otherwise undecided.
1.25 means that one fifth of recharge leaves by another way than the river.

Checks: without the study of Virginia; without field values that come from baseflow or from models; only values with a
recorded method; Africa, Australia, North America; Virginia against its own water balance (third factor 1.11).
