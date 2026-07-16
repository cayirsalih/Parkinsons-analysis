/* Mock cohort: group 0=HC (healthy control), 1=PD, 2=PDd (PD with depression).
   Columns mirror the analysis dataset the original script reads via `libname.dataset`:
   demographics (sex/age), clinical scales (UPDRS1-4/UPDRStot/Duration/madrs/moca),
   and r1-r7 (per-region imaging values used later as Amygdala/DLPFC/CingulumAnt/Hippocampus etc). */
data one;
  input id group sex male age UPDRS1 UPDRS2 UPDRS3 UPDRS4 UPDRStot Duration madrs moca r1 r2 r3 r4 r5 r6 r7;
  datalines;
1 0 1 1 55.6 2.9 4.1 0 0.0 0 . 1.1 26.9 2.42 2.29 2.27 2.08 1.94 1.95 2.01
2 0 2 0 60.1 0.0 4.8 0 0.0 0 . 2.4 29.2 2.54 2.07 2.22 2.27 1.94 2.04 1.96
3 0 2 0 68.9 2.1 5.8 0 0.0 0 . 3.2 28.9 1.75 2.0 1.73 1.71 1.65 1.77 2.07
4 0 2 0 77.7 1.5 2.7 0 0.0 0 . 3.4 29.5 2.25 2.27 2.3 1.86 1.66 1.91 1.81
5 1 1 1 67.3 1.9 3.9 14.4 2.3 24.0 4.0 9.4 27.1 2.34 2.01 1.89 1.51 2.21 1.87 1.24
6 1 1 1 70.1 3.2 3.6 17.1 1.8 31.2 6.0 4.1 24.5 1.74 2.05 1.65 1.92 2.55 1.54 1.59
7 1 1 1 74.8 3.4 4.8 12.8 0.8 19.4 8.5 6.8 25.3 1.34 1.65 1.75 1.64 2.01 1.37 1.63
8 1 2 0 65.0 1.7 7.5 18.2 2.6 32.7 10.6 4.1 26.0 1.67 1.74 2.14 1.64 1.61 1.67 1.29
9 2 1 1 68.8 3.0 4.4 23.8 1.7 33.1 6.7 27.8 25.5 1.86 1.64 1.68 0.72 1.17 1.22 0.87
10 2 1 1 61.1 2.8 4.9 31.4 3.0 44.5 4.8 20.6 24.8 0.99 1.29 1.18 1.22 1.29 1.29 1.42
11 2 1 1 68.5 3.3 6.1 14.1 0.8 30.6 2.8 13.1 19.3 1.19 1.48 1.31 0.84 1.13 1.16 0.95
12 2 1 1 57.2 5.9 3.6 22.6 1.2 35.7 8.1 23.7 24.4 1.54 1.19 1.82 1.35 1.46 1.0 1.28
;
run;

data two;set one;
Region=1;y=r1;output;
Region=2;y=r2;output;
Region=3;y=r3;output;
Region=4;y=r4;output;
Region=5;y=r5;output;
Region=6;y=r6;output;
Region=7;y=r7;output;

data primary;set two;
*primary regions;
if region in (1,2,3,4);

proc mixed;class id region group sex;
model y=region|group sex age;
repeated region/sub=id type=un;
lsmeans group group*region/cl;lsmeans group*region/slice=group;lsmeans group*region/slice=region;
estimate 'HC vs PD averaged over region'   group 1 -1 0/cl;
estimate 'HC vs PDd averaged over region'  group 1 0 -1/cl;
estimate 'PD vs PDd averaged over region'  group 0 1 -1/cl;
estimate 'HC vs PD in Amygdala'    group 1 -1 0 region*group 1 -1 0  0 0 0  0 0 0  0 0 0/cl;
estimate 'HC vs PD in DLPFC'       group 1 -1 0 region*group 0 0 0  1 -1 0  0 0 0  0 0 0/cl;
estimate 'HC vs PD in CingulumAnt' group 1 -1 0 region*group 0 0 0  0 0 0  1 -1 0  0 0 0/cl;
estimate 'HC vs PD in Hippocampus' group 1 -1 0 region*group 0 0 0  0 0 0  0 0 0  1 -1 0/cl;
estimate 'HC vs PDd in Amygdala'    group 1 0 -1 region*group 1 0 -1  0 0 0  0 0 0  0 0 0/cl;
estimate 'HC vs PDd in DLPFC'       group 1 0 -1 region*group 0 0 0  1 0 -1  0 0 0  0 0 0/cl;
estimate 'HC vs PDd in CingulumAnt' group 1 0 -1 region*group 0 0 0  0 0 0  1 0 -1  0 0 0/cl;
estimate 'HC vs PDd in Hippocampus' group 1 0 -1 region*group 0 0 0  0 0 0  0 0 0  1 0 -1/cl;
estimate 'PD vs PDd in Amygdala'    group 0 1 -1 region*group 0 1 -1  0 0 0  0 0 0  0 0 0/cl;
estimate 'PD vs PDd in DLPFC'       group 0 1 -1 region*group 0 0 0  0 1 -1  0 0 0  0 0 0/cl;
estimate 'PD vs PDd in CingulumAnt' group 0 1 -1 region*group 0 0 0  0 0 0  0 1 -1  0 0 0/cl;
estimate 'PD vs PDd in Hippocampus' group 0 1 -1 region*group 0 0 0  0 0 0  0 0 0  0 1 -1/cl;
run;
