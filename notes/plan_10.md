# Tenth step: does the precipitation of the models explain their runoff?

Written on 23 December 2026, before the precipitation of the models was compared with that of any catchment. Known at this
point: all results of the first nine steps, the column names of the tables, and the first row of the precipitation file.

Why. The first factor of the split, runoff of the rivers over runoff of the model, holds two things: how much rain the model
was given, and how much of it the model evaporates. The eight models were run with the same precipitation (mean of
1975-2004 in the data of Gnann et al., 2023), which comes from climate models adjusted to observations. If that
precipitation is too high at the rivers, too much runoff is not an error of the models.

Data. Precipitation and potential evaporation of each catchment from the six tables of rivers of the fifth step (columns
p_mean and pet_mean; GRDC-Caravan: p_mean and pet_mean_FAO_PM). Precipitation of the models: the half-degree cell that holds
the point of the river, as for their runoff. H2MV is left out, because its precipitation is not among the data.

Method. For each river the curve of Turc and Mezentsev,

    E = P E0 / (P^n + E0^n)^(1/n),   Q = P - E,

gets the parameter n that returns the measured runoff with the precipitation and the potential evaporation of the table. Then
the precipitation of the models takes the place of the measured one, with n and E0 unchanged. This gives Q*, the runoff the
river would have with the rain of the models. Rivers whose runoff no n can give (runoff above precipitation, or below
P - E0) are left out, and their number is reported.

Quantities, as geometric means with 95% intervals (4000 draws of blocks of 5 x 5 degrees), with all rivers or cells and with
each block counted once:
    rain        (Pr + 1)/(Pm + 1), precipitation of the catchment over that of the models
    runoff      (Qr + 1)/(Qm + 1), as in the fifth and seventh step, with the rivers used here
    corrected   (Q* + 1)/(Qm + 1), runoff error that is left when both have the same rain
Groups: humid (P/PET at least 0.5) and dry; all rivers of the main group (fifth step), and rivers within 100 km of the field
cells and in the same climate, averaged by cell (seventh step).

Rules
A. The rain of the models is "right within 10%" in a group if both intervals of the first ratio lie between 0.90 and 1.11.
B. For each model that has too much runoff in a group (both upper limits of "runoff" below 1): "not from the rain" if both
   upper limits of "corrected" are below 1 as well; "may come from the rain" if both intervals of "corrected" contain 1;
   otherwise "undecided". The same with the sides exchanged for a model with too little runoff.
The article says that a model turns too much of its rain into runoff only for models with "not from the rain" near the field
sites.

For information, not part of the rules: n = 2 for all rivers; the runoff coefficients (Q/P of the river over Q/P of the
model); without GRDC-Caravan, whose precipitation comes from ERA5-Land; the first ratio by region.
