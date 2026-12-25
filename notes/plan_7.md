# Seventh step: the runoff of the models near the field sites, from measured rivers

Written on 23 December 2026, before the runoff of any of the eight models was compared with the measured rivers near the
field sites.

Why: in the fourth step the runoff comes from a map (Cheng et al., 2025). In humid climates it gives too much runoff, with
the whole interval below 1 in both weightings, for six of the eight models (CLM4.5, CWatM, H08, LPJmL, MATSIRO, WaterGAP2)
and for the mean of eight. In the fifth step the measured rivers of all regions confirm this for two of them only (CWatM,
LPJmL). The two steps differ in the source of the runoff and in the places. This step keeps the places and changes the
source.

Data: the cells of the fourth step (577, humid 189), the rivers of the fifth step (main group), the same models.
For a field cell i, the rivers j within 100 km and in the same climate are taken. The model is read at the cell of the river,
so river and model are compared at the same place:
    runoff ratio at i     mean over j of ln((q_j + 1)/(Qm_j + 1))
    field / model at i    ln((Rf + 1)/(Rm + 1)), as in the fourth step
    rest                  field / model minus runoff ratio, that is recharge per unit of runoff
In the same cells the runoff ratio with the map at the field cell, ln((Qo + 1)/(Qm + 1)), is given for comparison.
Means over the cells and the same with each block of 5 x 5 degrees once; 95% intervals from 4000 draws of blocks.

Rule for humid climates, each model and the mean of eight:
- "too much runoff" if the interval of the runoff ratio lies below 1 in both weightings, "too little" if above 1 in both,
  otherwise "undecided";
- the statement "right recharge hides two opposite errors" is kept for a model if its runoff ratio lies below 1 and its rest
  above 1, each with the whole interval in both weightings, with the map (fourth step) and with the rivers (this step).
- if no model passes, the title of the plan is changed.
Dry climates are reported, not used for the rule.

Checks: rivers within 50 and 200 km; without Virginia.
