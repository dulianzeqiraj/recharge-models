# First test: plan (fixed before any field value was compared with the model)

Date: 23 December 2026, before the model file was opened. Until now only the number of field cells,
their climate, depth to water and recorded method have been looked at.

## Question
Is the excess of field recharge over the published H2MV recharge larger where the water table is
shallow, in estimates from water-table rises (WTF, recharge before plants use groundwater) but not in
estimates from chloride (CMB, recharge left after that use)?

## Data
- Model: H2MV v1.0, monthly, ten folds (Zenodo 12583615). Long-term mean of r_gw, baseflow, runoff, ET.
- Field: Wan et al. (2024), table 1, half-degree cells (figshare 23592666). Karst cells and the cells
  marked for deletion are left out: 752 cells, of which 27 WTF, 95 CMB, 372 without a method.
- Depth to water: mean of four global groundwater models, 5 arc-minutes (Zenodo 7538161), at the site.
- Climate: P/PET (Global Aridity Index v3.1), mean of the half-degree cell.

## Matching
A half-degree field cell takes the value of the one-degree model cell that contains it.
Model value = mean over the ten folds and over all months, weighted by days.

## Quantities
y = ln((Rf + 1)/(Rm + 1)), Rf field and Rm model recharge in mm/yr.
x = ln(P/PET), z = ln(max(depth, 1 m)).

## Step 0. One outlet
In the published files long-term r_gw must equal long-term baseflow (up to the change of storage).

## Step 1. Excess by climate
Median of (Rf+1)/(Rm+1) for P/PET < 0.2, 0.2-0.5, 0.5-1, > 1; all methods together; 95% interval from
resampling blocks of 5 x 5 degrees. Also the share of cells with Rf < Rm.

## Step 2. Main test
Cells with method WTF or CMB as first method, within the range of P/PET covered by both.
y = a_m + b1 x + b2 x^2 + d_m z + e, with m = WTF or CMB; Huber fit; block resampling (5 degrees).
F = exp(-(d_WTF - d_CMB) (z75 - z25)), z25 and z75 the quartiles of z in the cells used:
the factor by which the WTF excess grows from deep to shallow water, relative to the chloride excess.

Decision:
- 95% interval of F above 1: supported; the specific yield must then be ruled out.
- interval contains 1 and lies below 2: plants cannot explain a doubling; the plants' share is dropped.
- interval contains both 1 and 2: undecided with the data that exist; say how many places are missing.

## Step 3. Secondary
- slope of the excess with depth for each method alone (WTF, CMB, other tracers, water balance, none);
- gross group (WTF, water balance, lysimeter, soil physics) against chloride;
- the original lists place by place (Mohan, MacDonald, Scanlon) instead of the averaged cells.

## Step 4. Checks
Each fold alone; depth averaged over the cell instead of at the site; recharge divided by precipitation;
offset 0.1 and 5 mm/yr instead of 1; no limit on P/PET; without Africa; blocks of 10 degrees.

## Step 5. If undecided
Number of WTF places needed for an interval that separates 1 from 2, with places chosen at the shallow
and the deep end of the same climate.
