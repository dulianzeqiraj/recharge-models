# Eleventh step: the years behind the runoff of the models, and what a wrong runoff does to the reaction of recharge

Written on 23 December 2026. Known at this point: all results of the first ten steps, and the balance of the models in the
data of Gnann et al. (2023), described below. No comparison with field values or rivers has been made with the quantities
defined here.

## Part A. Do the runoff and the recharge of the models belong to the same years?

What was seen. Rain P, evaporation E and recharge R of the data set are means of 1975-2004. The balance P - E - Q of six
models (CLM4.5, H08, JULES-W1, LPJmL, PCR-GLOBWB, WaterGAP2) leaves the same pattern on the map: rank correlation between
two models 0.53 to 0.83, and only 0.13 to 0.36 with CWatM. The public program of the data set explains it. It reads the
daily runoff in files of ten years and then averages the last file (1991-2000); the runoff of CWatM is monthly and is
averaged over all years. The median of what is left over is about 25 mm a year, so the runoff of the 30 years is likely to be
larger than the runoff in the files.

Check. The runoff of the 30 years is taken from the balance, Qb = P - a E, with a = 365.25/360, because the program counts
months of 30 days. Recharge is multiplied by the same a. MATSIRO is left out: a quarter of its cells leave more than 17% of
the rain, which other years cannot explain. For the other seven models a cell counts only if |P - a E - Q| is at most a
quarter of the rain; the number of cells left out is reported. "Mean of seven" is the mean of these models, with Qb and,
for comparison, with Q.

Quantities: field / model recharge, runoff ratio and recharge per unit of runoff, as in the fourth step (map, field cells),
the fifth step (all rivers) and the seventh step (rivers within 100 km of the field cells); and the share ratio of the ninth
step with its four separations.

Rule A, humid climates. "Too much runoff" is kept in the article for a model in one of the three comparisons only if both
upper limits lie below 1 with Q and with Qb. For the shares the article gives the number of models above 1 with Qb next to
the number with Q (among the same seven models). If the mean of seven has not too much runoff with Qb near the field sites,
the title of the article is changed.

## Part B. The reaction of recharge to a change of rain

Why. A model can have the right recharge today because too much runoff is multiplied by too small a share. If the share does
not change with the rain, recharge reacts to rain as the runoff does, and the reaction of the runoff depends on its level.
With the curve of the tenth step, Q = P - P E0/(P^n + E0^n)^(1/n), the elasticity of the runoff is

    e = d ln Q / d ln P = 1 + (P - Q)/Q / (1 + (E0/P)^n).

Method. For each river n and e from the rain, the potential evaporation and the runoff of the table. For each model n and e
from the rain of the models, the potential evaporation of the river and the runoff of the model in the same cell. Rivers where
either of the two has no n are left out. Quantity: e of the model / e of the river, geometric means as before, for all
rivers and for the rivers near the field sites, humid and dry.

Rule B. "Reacts too weakly" if both upper limits lie below 1, "too strongly" if both lower limits lie above 1, otherwise
"undecided". The article says that the mean of the eight models reacts too weakly to rain although its recharge is right only
if this holds near the humid field sites. For information: the change of runoff when the rain falls by 10%, and the same with
Qb. This is a calculation with a curve, not a run of the models, and the article says so.

## Part C. Choices, for information

Humid climates, fourth and seventh step: blocks of 2.5 and 10 degrees instead of 5; 0.1 and 5 mm added instead of 1 mm.
