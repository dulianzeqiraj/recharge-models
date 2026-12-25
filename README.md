# Recharge and runoff of nine global models against field recharge and measured rivers

MATLAB programs, rules and results of the article

> D. Zeqiraj, A small error in recharge can hide a large error in runoff: nine global models against field recharge and measured
> rivers. In preparation.

The recharge of eight global water models (Gnann et al., 2023) and of H2MV (Baghirov et al., 2025) is compared with recharge
estimated in the field (Wan et al., 2024). The ratio of field to model recharge is split into two factors, the runoff and the
recharge per unit of runoff. Neither of them needs a separation of baseflow. The runoff comes from a map built on measured
rivers (Cheng et al., 2025) and from the measured rivers within 100 km of the field sites.

| Folder | Content |
|---|---|
| `code` | the programs, for MATLAB R2016b or later without toolboxes; `Contents.m` lists them |
| `data` | `virginia.csv`; all other data are downloaded by the reader and put here, see below |
| `notes` | the rule of each step with its checksum; `correction.md`, two corrections made after the steps; `field_values.md`, on field values that come from river flow |
| `results` | the results (JSON) and the tables from which the programs start (MAT) |
| `figs` | figures 1 to 6 of the article and the graphical abstract |

## Programs and results

The rule of a step was written and closed with a checksum (SHA-256) before its result was computed. A dash means that there was
no rule in advance. Step 13 was added when a first version of the article had been written. In `rt_choices` the recharge of whole
years and the cells without more runoff than rain were added later and had no rule either. `rt_values` came last, when all other
results were known.

Forty of the 189 humid field cells lie in Virginia. For 39 of them the table of field recharge gives a water budget as the
technique, but their source, Sanford et al. (2012), obtained the values from the flow of rivers. They stay in the main tables, and
`rt_values` gives all ratios without them; see `notes/field_values.md`.

| Step | Rule | Program | Result | Used in the article for |
|---|---|---|---|---|
| 4 | `plan_4.md` | `rt_models` | `models.json` | field cells with the map, three factors: Tables S3 and S4; groups of cells: Table S7 |
| 5 | `plan_5.md` | `rt_models_rivers` | `models_rivers.json` | all measured rivers: Sections 4.5 and 7.5, Tables S12, S14 and S15 |
| 6 | `plan_6.md` | `rt_methods` | `methods.json` | first test of other separations: Section S3 |
| 7 | `plan_7.md` | `rt_models_near` | `models_near.json` | rivers near the field cells, other distances and groups: Section 4.3, Table S7 |
| 8 | `plan_8.md` | `rt_australia` | `australia.json` | whole catchments in Australia: Section 5, Table S20 |
| 9 | `plan_9.md` | `rt_separations` | `separations.json` | four separations of baseflow: Figs. 5 and 6, Tables S16, S19 and S21 |
| 10 | `plan_10.md` | `rt_precipitation` | `precipitation.json` | rain of the models: Tables 5 and S12 |
| 11 A | `plan_11.md` | `rt_balance` | `balance.json` | runoff of the full period: Tables 5 and S12 |
| 11 B | `plan_11.md` | `rt_response` | `response.json` | response to rain: Fig. 4b, Tables 7 and S18 |
| 11 C | `plan_11.md` | `rt_choices` | `choices.json` | the split as in the article: Tables 3, 6 and 7, Fig. 2, Tables S5 and S6, first rows of Tables 4 and 5; other blocks and constants, recharge of whole years, cells without more runoff than rain: Section S8, Table S13 |
| 12 | `plan_12.md` | `rt_natural` | `natural.json` | rivers with little use of water: Tables 5 and S12 |
| 13 | `plan_13.md` | `rt_lee` | `lee.json` | field values of Australia: Sections 4.2, 5 and 7.5, Tables 4 and S8 |
| | - | `rt_values` | `values.json` | without the field values derived from rivers or models, with the bores of Australia, other limits of the climate, median of the models: Sections 4.2, 4.3 and 7.5, Tables 4, S9, S10 and S11 |
| | - | `rt_by_climate` | `by_climate.json` | classes of climate, evaporation: Fig. 3, Table S17 |
| | - | `rt_statements` | `statements.json` | the two statements checked with numbers, Fig. 4a |
| | - | `rt_closure` | `closure.json` | test of the years behind the monthly fluxes: Section S7 |
| | - | `rt_describe` | `describe.json` | numbers that describe the data: Section 2 |
| | - | `rt_article` | `figs/figure1` to `figure6` | the figures |
| | - | `rt_abstract` | `figs/graphical_abstract` | the graphical abstract, drawn from the data and the results |

`rt_balance(4000, true)` repeats step 11 A with the correction exactly as written in the note, `balance_plan_11.json`.

Steps 1 to 3 (`plan_1.md` to `plan_3.md`, `rt_main`) concern H2MV alone. They came before the article. Their results are not
included, only the tables that the later steps use. `rt_main('figure')` draws three figures for them, `h2mv_figure1` to
`h2mv_figure3`, which are not part of the article.

To check a rule against its checksum, run in the main folder, for example, `sha256sum -c notes/plan_13.sha256`.
Four of the checksum files have a second line with the time in UTC, which `sha256sum` reports as improperly formatted.

## Run

```matlab
cd code
rt_statements    % the two statements checked with numbers; needs no data
rt_article(2:6)  % figures 2 to 6, from the results; figure 1 needs the data
rt_models        % any program of the table; it writes its file in results
```

These tables are included in `results`:

| File | Content |
|---|---|
| `field_table.mat` | field recharge with climate and the values of H2MV, 821 cells |
| `catchments.mat` | measured rivers: place, area, runoff, baseflow index, climate |
| `index_methods.mat`, `index_table1.mat`, `index_table3.mat`, `index_table4.mat`, `index_table5.mat` | baseflow index of the rivers by five separations: Australia and GRDC-Caravan; United States, Brazil, India, Switzerland |
| `australia_table.mat` | recharge and baseflow of 561 catchments in Australia |

The long-term means of H2MV (`model_fold1.mat` to `model_fold10.mat`, 17 MB) are not included. They are made from the published
files with `rt_main('model')`. All programs of the table but `rt_models`, `rt_australia`, `rt_statements` and `rt_closure` need
them. The tables can be built again with `rt_main('aridity')`, `rt_main('tables')` and `rt_main('catchments')`, in this order. The
index files and `australia_table.mat` are written anew if they are deleted; `rt_methods` writes `index_methods.mat` and then has
to run first.

## Data

All data are open. Only `virginia.csv` is included. Put the other files in the folder `data`, or name another folder in the
environment variable `RECHARGE_DATA`.

| File | From |
|---|---|
| `isimip/clm45/qr.csv`, `qtot.csv`, `evap.csv`, the same for `cwatm`, `h08`, `jules-w1`, `lpjml`, `matsiro`, `pcr-globwb`, `watergap2`, and `isimip/pr.csv` | `ISIMIP_2b_aggregated_variables.zip` (Gnann et al., 2023), https://doi.org/10.5281/zenodo.7714885 |
| `h2mv_simulations_monthly/fold1.nc` to `fold10.nc` | H2MV (Baghirov et al., 2025), https://doi.org/10.5281/zenodo.12583615 |
| `1_Ground-based-estimates.xlsx`, `2_List_of_original_Recharge_data.xlsx`, `3_Updated_grid_mean_GWR_recharge_factors.csv` | field recharge (Wan et al., 2024), https://doi.org/10.6084/m9.figshare.23592666.v3 |
| `TFlow_0.25.tif`, `BFlow_0.25.tif` | map of runoff and baseflow (Cheng et al., 2025), https://doi.org/10.5281/zenodo.17431956 |
| `ai_v31_yr.tif` | P/PET (Zomer et al., 2022), https://doi.org/10.6084/m9.figshare.7504448.v7 |
| `camels/camels_*.txt`; daily flow in `camels/usgs_streamflow` | United States, https://doi.org/10.5281/zenodo.15529996 |
| `camels/CAMELS_AUS_Attributes&Indices_MasterTable.csv`; daily flow in `camels/streamflow_mmd.csv` | Australia, https://doi.org/10.5281/zenodo.14289037 |
| `camels/camels_br_*.txt`; daily flow in `camels/03_CAMELS_BR_streamflow_selected_catchments` | Brazil, https://doi.org/10.5281/zenodo.15025488 |
| `camels/camels_ind_*.csv`; daily flow in `camels/streamflow_observed.csv` | India, https://doi.org/10.5281/zenodo.14999580 |
| `camels/CAMELS_CH_*.csv`; daily flow in `camels/observation_based` | Switzerland, https://doi.org/10.5281/zenodo.15025258 |
| `grdc/attributes`, `grdc/timeseries` | all other countries: GRDC-Caravan 0.6 (Färber et al., 2025), https://doi.org/10.5281/zenodo.15349031 |
| `australia/dat07_u.csv`, `aus_0p05_r05.txt`, `aus_0p05_r50.txt`, `aus_0p05_r95.txt` | recharge from the chloride of bores, and the map made from it (Lee et al., 2024), http://www.hydroshare.org/resource/5e7b8bfcc1514680902f8ff43cc254b8 |
| `australia/CAMELS_AUS_v2_Boundaries_adopted.shp`, `.dbf`, `.shx`, `location_boundary_area.csv` | `02_location_boundary_area.zip`, https://doi.org/10.5281/zenodo.13350616 |
| `MeanWaterTabelDepth_meter-from-land-surface.tif`, `WaterTableDepthUncertainty_meter.tif` | depth to water, for steps 1 to 3 only, https://doi.org/10.5281/zenodo.7538161 |
| `cheng2023/TFlow_0.25.tif`, `cheng2023/BFlow_0.25.tif` | first version of the map of runoff and baseflow, for steps 1 to 3 only, https://doi.org/10.5281/zenodo.7932122 |
| `G-RUN_ENSEMBLE_MMM.nc` | runoff (Ghiggi et al., 2021), for steps 1 to 3 only, https://doi.org/10.6084/m9.figshare.12794075.v1 |
| `virginia.csv` (included) | water balance of the 95 counties of Virginia, 1971-2000, inches a year, for steps 1 to 3 only: Table 16 of Sanford et al. (2012), https://doi.org/10.3133/sir20115198; the last two columns are the centre of the one-degree cell of H2MV, from the coordinates in Moeck et al. (2020), https://doi.org/10.1016/j.scitotenv.2020.137042 |

Daily flow is needed only to build the index files again. `australia_table.mat` holds averages of the data of Lee et al. (2024).

## How to read the results

- All ratios have the form (field or river + 1)/(model + 1), in mm/yr. `f`, `lo` and `hi` are the geometric mean and its 95%
  interval with all cells or rivers; `fb`, `lob` and `hib` are the same with each block of 5 x 5 degrees counted once.
- A model value is called too large if both intervals lie below 1, too small if both lie above 1, and undecided otherwise.
- Humid: P/PET of at least 0.5. Dry: below 0.5.
- `models.json`: the numbers of a row are the ratio of recharge, runoff, share of recharge in runoff, field recharge beyond
  baseflow, and the product of the last two. `models_near.json`: ratio of recharge, runoff with the rivers, recharge per unit of
  runoff, and runoff with the map.
- `choices.json`: ratio of recharge, runoff with the map and recharge per unit of runoff; in `near` the same with the rivers
  within 100 km. `above_rain` and `above_rain_rivers` count the field cells and the rivers in which a model has more runoff than
  rain, humid and dry, for the eight models; `cell` names these field cells.
- `values.json`: rows as in `choices.json`; the fourth number of `near` is the runoff with the map in the cells that have measured
  rivers. `group` names the field values and limits, `model` also has the median and the geometric mean of the eight models.
  `left_out` is the mean of seven models, each model left out once. `changed` lists the verdicts that differ from those of the
  article.
- `lee.json`: `chloride` is the field recharge over that of Lee et al. (2024) in the cells of Australia, `row` the split for four
  groups of cells, in the order of `choices.json`. `field`, `runoff` and `second` are the outcomes of the first three rules,
  `changed` the verdicts that the fourth asks for.
- Where a model has no land cell its files give zero for recharge, runoff and evaporation alike. `rt_flux` returns no value there.
- The published recharge and evaporation of the models are slightly too low, because months of 30 days are used and, for seven
  models, one month is averaged as a year. `rt_months` holds the factors, `correction.md` the reasons. The recharge is used as
  published, so that every number can be checked against the public files. Evaporation is corrected.
- Negative recharge or runoff of a model is set to zero; `models.json` gives the number of cells.
- The random numbers of the intervals come from `rt_rand`, in which the generator (Matsumoto and Nishimura, 1998) is written out
  with a fixed start. The intervals therefore do not depend on the version of MATLAB. `rt_statements` draws its samples with the
  functions of MATLAB, so its rounding errors can differ from those in `statements.json`.

## Licence

The programs, the notes and the results are free to use under the MIT licence (`LICENSE`). The tables in `results` hold values
taken from the data named above, and these keep the terms of their sources: CC BY 4.0 for the field recharge, the aridity
index, H2MV, the CAMELS tables, GRDC-Caravan and the depth to water, and CC BY-SA 4.0 for the data of Lee et al. (2024) in
`australia_table.mat`. Please cite the sources when you use them.

Dulian Zeqiraj, Polytechnic University of Tirana, Albania
