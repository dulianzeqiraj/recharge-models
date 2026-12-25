# Fifth step: do two errors cancel? A check at measured rivers

Written on 23 December 2026, after the fourth step and before the runoff or the recharge of the eight models was compared
with any measured river.

What the fourth step gave (humid climates, 189 cells): the mean of the eight models has the recharge of the field values,
ratio 0.94 [0.74-1.17] with all cells and 0.78 [0.64-0.93] with each block once. The split shows two parts that oppose each
other: runoff 0.64 and 0.62 (the models have more runoff than the map of the rivers), share 1.35 and 1.40 (too small a part
of it is recharge). This was noticed after looking. It rests on one map and on the cells with field values. It is tested
here on other data: the measured rivers themselves, without the map, where most cells have no field value.

Rivers: the table of the third step, main group (catchment up to 10,000 km2, snow below 20% of precipitation, index above
zero, P/PET known). Model: the half-degree cell that holds the gauge (centre of the catchment in Australia).
For each model and for the mean of the eight:
    runoff ratio   (q + 1)/(Qm + 1)
    share ratio    index / sm,   sm = (Rm + 1)/(Qm + 1), so that a model without recharge does not give infinity
Geometric means with each river once and with each block of 5 x 5 degrees once; 95% intervals from 4000 draws of blocks.

Rule for humid climates, mean of the eight models:
- "too much runoff" if the interval of the runoff ratio lies below 1 in both weightings;
- "too small a share" if the interval of the share ratio lies above 1 in both weightings;
- "two errors that cancel" is confirmed if both hold, "not confirmed" if one of them has its interval on the other side or
  across 1 in either weighting.
For the single models the number of those where both hold is given. Dry climates are reported, not used for the rule.

Checks: rivers up to 2500 km2; without the United States; without Brazil; median.
