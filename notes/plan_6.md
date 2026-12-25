# Sixth step: does the small share depend on the way baseflow is separated?

Written on 23 December 2026, after the fifth step and before any other separation of the daily flow was computed for the
comparison with the eight models.

What the fifth step gave (2,252 rivers in humid climates): in six of the eight models (CWatM, H08, JULES-W1, LPJmL,
PCR-GLOBWB, WaterGAP2) the baseflow index of the rivers is above the share of recharge in the runoff of the model, with the
whole 95% interval in both weightings. The index comes from one filter (Lyne and Hollick, parameter 0.925, three passes).
Another separation gives another index, so the finding could be a product of the filter.

Rivers: those of the fifth step with daily flow at hand (Australia and the countries of GRDC-Caravan). Methods:
    LH 0.925   the present one, for comparison on the same rivers
    LH 0.95    the same filter, stricter
    LH 0.98    the same filter, the strictest value in use
    minima     smoothed minima of five days, turning points with the factor 0.9 (Institute of Hydrology, 1980)
Every record without gaps is separated on its own and weighted with its length, as before.

Rule, humid climates: the finding "holds for every method" if with each of the three other methods at least five of the
eight models keep the share ratio above 1 with the whole interval in both weightings; otherwise it "depends on the method",
and the methods that break it are named. For information only: a filter with a fixed upper limit of 0.5 for the index
(Chapman and Maxwell), which sets the level by assumption.
