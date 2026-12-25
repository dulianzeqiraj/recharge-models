% Programs of the article "A small error in recharge can hide a large error in runoff: nine global models against field
% recharge and measured rivers", D. Zeqiraj. MATLAB R2016b or later, without toolboxes.
%
% rt_statements needs no data. The other programs read the tables in the folder results and the public data that the
% README of the repository lists.
%
% Results of the article, one file each in the folder results
%   rt_models        - Step 4: field recharge and the map of runoff against nine models
%   rt_models_rivers - Step 5: runoff and share of recharge at all measured rivers
%   rt_methods       - Step 6: baseflow index by five separations
%   rt_models_near   - Step 7: runoff from the rivers near the field cells
%   rt_australia     - Step 8: recharge of whole catchments in Australia
%   rt_separations   - Step 9: four separations of baseflow, rivers of all tables
%   rt_precipitation - Step 10: rain of the models against that of the catchments
%   rt_balance       - Step 11 A: runoff of the full period
%   rt_response      - Step 11 B: response of the runoff to rain
%   rt_choices       - Step 11 C: the split as in the article, with other choices beside it
%   rt_natural       - Step 12: rivers with little use of water
%   rt_lee           - Step 13: field values of Australia
%   rt_values        - Field values derived from rivers or models, limits of the climate, median of the models
%   rt_by_climate    - Runoff and evaporation by class of climate
%   rt_statements    - The two statements checked with numbers
%   rt_closure       - Do the monthly fluxes cover whole years?
%   rt_describe      - Numbers that describe the data
%
% Figures
%   rt_article       - Figures 1 to 6 of the article
%   rt_abstract      - Graphical abstract
%
% Steps 1 to 3, H2MV alone
%   rt_main          - All parts, or one of them by name
%   rt_outlet        - Recharge against baseflow of H2MV in the long term
%   rt_climate       - Excess of field over model recharge in four classes of climate
%   rt_groups        - The same by region and by field method
%   rt_checks        - Main test of step 1 and its checks
%   rt_contrast      - Does the excess grow towards shallow water tables?
%   rt_slope         - Trend of the excess with depth to water
%   rt_pairs         - Cells with two kinds of field estimates
%   rt_both          - Places in Africa with one value for two kinds of estimates
%   rt_split         - Virginia: the excess split into three factors
%   rt_cell          - Values of H2MV in one cell
%   rt_rivers        - Step 2: three factors with the map of runoff and baseflow
%   rt_gauges        - Step 3: share of baseflow at measured rivers
%   rt_near          - Step 3: recharge beyond baseflow with rivers near the field cells
%   rt_figure        - Three figures of these steps
%
% Tables made from the public data
%   rt_model         - Long-term means of H2MV
%   rt_aridity       - P/PET of half-degree cells
%   rt_field         - Field recharge, half-degree cells
%   rt_places        - Field recharge, place by place
%   rt_catchments    - Measured rivers
%   rt_flows         - Baseflow index of the rivers of one table, from the daily flow
%   rt_index_all     - Baseflow index by four separations, all rivers
%   rt_chloride      - Recharge from chloride in Australia
%   rt_rain          - Precipitation of half-degree cells
%   rt_river_climate - Precipitation and potential evaporation of the catchments
%
% Reading
%   rt_paths         - Folders and files
%   rt_eight         - Recharge and runoff of all models at a list of points
%   rt_flux          - One flux of one global model
%   rt_months        - Factor for months of 30 days and incomplete years
%   rt_h2mv          - Recharge and runoff of H2MV at a list of points
%   rt_map           - Runoff and baseflow of the map
%   rt_pick          - Values of a table of half-degree cells
%   rt_table         - Columns of a text table
%   rt_daily         - Daily flow of one river
%   rt_tif           - Raster in GeoTIFF format
%   rt_shape         - Polygons of a shapefile
%
% Calculation
%   rt_means         - Geometric means with intervals from resampled blocks
%   rt_dry_humid     - Ratio of the means of two groups of places
%   rt_blocks        - Blocks of 5 x 5 degrees
%   rt_rand          - Random numbers with a fixed start
%   rt_quant         - Quantiles
%   rt_huber         - Linear fit with Huber weights
%   rt_distance      - Distances between two lists of points
%   rt_inside        - Points inside a polygon
%   rt_index         - Baseflow index of daily flows, standard filter
%   rt_separate      - Baseflow index of one river by five separations
%   rt_curve_flow    - Runoff of the curve of Turc and Mezentsev
%   rt_curve         - Parameter of that curve from the runoff
