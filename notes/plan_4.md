# Fourth step: the same split for eight more global models

Written on 23 December 2026, before any recharge or runoff of these models was compared with field values or with the
rivers. Known at this point: all results of the first three steps, which concern one model (H2MV). Of the new data only
the list of files, the column names, the number of rows and the first row of some files were looked at.

Data: means of 1975-2004 of eight global water models, half-degree cells, mm/yr (Gnann et al., 2023, Nature Water;
https://doi.org/10.5281/zenodo.7714885): CLM4.5, CWatM, H08, JULES-W1, LPJmL, MATSIRO, PCR-GLOBWB, WaterGAP2. Used:
groundwater recharge qr, total runoff qtot and precipitation pr.

Cells: the 577 half-degree cells of the earlier steps (field value, P/PET, H2MV value, map of the rivers). All models are
compared in the same cells: a cell is used if every one of the eight models has qr and qtot there. The value of H2MV is
the one of the earlier steps (one-degree cell).

Split, for each model m, with the runoff Qo and the baseflow Bo of the map of measured rivers (Cheng et al., 2025):

    (Rf + 1)/(Rm + 1) = (sm Qo + 1)/(Rm + 1) * (Bo + 1)/(sm Qo + 1) * (Rf + 1)/(Bo + 1),    sm = Rm/Qm

that is runoff, share of recharge in runoff against the share of baseflow of the rivers, and field recharge beyond
baseflow. The third factor holds no value of a model, so it is the same for all nine. sm may exceed 1 where a model loses
recharge by another way than the river; then the second factor also carries that way out. Cells with Qm below 1 mm/yr:
sm is set to Rm/(Qm + 1).

Groups: humid P/PET at least 0.5, dry below 0.5. Geometric means over the cells and the same with each block of 5 x 5
degrees counted once; 95% intervals from 4000 draws of blocks. Medians are given as well.

What is asked, and the rule for each answer
A. Is the gap in humid climates common to the models? "Common" if at least 7 of the 9 models have a ratio field/model
   whose interval lies above 1 in both weightings. "Not common" if at most 4 do. Otherwise "mixed".
B. Is the share the main reason in humid climates? For each model that has the gap in A: the factor with the largest
   logarithm among the first two, in both weightings. "The share is the common reason" if this is the share for at least
   three quarters of these models; "the runoff" in the same way; otherwise "the reason differs from model to model".
C. Do the models that agree better with the rivers agree better with the field values? Over the nine models, rank
   correlation (Spearman) between |ln| of the product of the first two factors and |ln| of the ratio field/model, humid
   and dry apart. The two contain the same model value, so a correlation is expected in part by construction. It is
   reported, and no conclusion is drawn from it alone.
D. In dry climates the third factor was above 1 in the earlier steps (1.72 all cells, 2.09 blocks once). A model with
   recharge equal to baseflow cannot meet both the field values and the rivers there. For each model the two misfits
   |ln(Rf/Rm)| and |ln(Bo/Rm)| (group means of the logarithms) are given, with half of |ln(Rf/Bo)|, which is the least
   possible larger one of the two.

Checks: medians; without the study of Virginia; without field values from baseflow or models; Africa alone; the ensemble
mean of the eight models as a tenth model.
