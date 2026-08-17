/* Adapted from "Project Code (1).sas" for the Jenner compatibility bundle.
   Original analysis: multiple linear regression predicting PUBG kills.
   Substitutions applied (see meta.json for details):
     - PROC IMPORT of a hardcoded personal CSV path replaced with an inline
       DATALINES step carrying 20 rows in the same PUBG "train_V2.csv" column
       shape (the run_jenner.sh runner uploads only script + autoexec text,
       so a bundle can't depend on a sibling data file being sent along).
     - The original LIBNAME to a hardcoded personal directory was never actually
       read from downstream in the original script, so it is omitted here.
   Everything from the DATA step onward is the author's own logic, unmodified. */

/* sample of the PUBG "train_V2.csv" columns (20 rows, matchType=solo-fpp) */
data work.pubg_trainV2;
	input Id $ groupId $ matchId $ assists boosts damageDealt DBNOs
		headshotKills heals killPlace killPoints kills killStreaks
		longestKill matchDuration matchType $ maxPlace numGroups
		rankPoints revives rideDistance roadKills swimDistance teamKills
		vehicleDestroys walkDistance weaponsAcquired winPoints winPlacePerc;
	datalines;
p0001 g0001 m0001 0 2 153.4 1 0 1 45 1050 1 1 45.2  1500 solo-fpp 96 92 -1 0 120.5 0 0.0  0 0 982.1  3 1480 0.4082
p0002 g0002 m0001 0 0 0.0   0 0 0 88 0    0 0 0.0   1500 solo-fpp 96 92 -1 0 0.0   0 0.0  0 0 120.3  1 0    0.0204
p0003 g0003 m0001 0 4 412.7 2 1 3 12 1350 3 2 132.6 1650 solo-fpp 96 92 -1 0 890.4 0 15.2 0 0 2210.8 6 1500 0.8542
p0004 g0004 m0001 0 1 89.1  0 0 0 63 980  0 0 0.0   1500 solo-fpp 96 92 -1 0 340.2 0 0.0  0 0 540.6  2 940  0.2653
p0005 g0005 m0001 0 3 265.9 1 0 2 30 1120 2 1 78.3  1580 solo-fpp 96 92 -1 0 455.0 0 4.1  0 0 1340.7 4 1150 0.5714
p0006 g0006 m0001 0 0 0.0   0 0 1 92 850  0 0 0.0   1420 solo-fpp 96 92 -1 0 0.0   0 0.0  0 0 210.4  1 830  0.0510
p0007 g0007 m0001 0 5 530.2 3 2 4 6  1400 4 3 201.4 1700 solo-fpp 96 92 -1 1 1120.6 0 22.0 0 0 2890.3 7 1520 0.9388
p0008 g0008 m0001 0 2 178.5 1 0 1 50 1000 1 1 55.0  1490 solo-fpp 96 92 -1 0 90.2  0 0.0  0 0 760.5  3 1020 0.3776
p0009 g0009 m0001 0 1 60.4  0 0 0 70 900  0 0 0.0   1350 solo-fpp 96 92 -1 0 60.1  0 0.0  0 0 410.2  2 880  0.1837
p0010 g0010 m0001 0 3 320.8 2 1 2 20 1250 2 2 95.7  1600 solo-fpp 96 92 -1 0 610.3 0 8.4  0 0 1780.9 5 1300 0.6939
p0011 g0011 m0002 0 0 0.0   0 0 0 95 700  0 0 0.0   1300 solo-fpp 90 88 -1 0 0.0   0 0.0  0 0 95.3   1 650  0.0112
p0012 g0012 m0002 0 4 478.3 2 1 3 10 1380 3 2 168.9 1720 solo-fpp 90 88 -1 0 980.5 0 18.6 0 0 2450.1 6 1490 0.8989
p0013 g0013 m0002 0 2 150.0 1 0 1 48 1010 1 1 42.1  1510 solo-fpp 90 88 -1 0 150.4 0 0.0  0 0 890.4  3 1050 0.3820
p0014 g0014 m0002 0 1 95.6  0 0 0 66 920  0 0 0.0   1400 solo-fpp 90 88 -1 0 220.0 0 0.0  0 0 480.1  2 900  0.2135
p0015 g0015 m0002 0 3 290.4 1 0 2 28 1150 2 1 82.6  1590 solo-fpp 90 88 -1 0 505.2 0 5.3  0 0 1420.6 4 1180 0.5955
p0016 g0016 m0002 0 0 0.0   0 0 0 98 600  0 0 0.0   1250 solo-fpp 90 88 -1 0 0.0   0 0.0  0 0 60.2   1 580  0.0056
p0017 g0017 m0002 0 6 612.9 4 2 5 4  1420 5 3 225.7 1750 solo-fpp 90 88 -1 1 1350.2 0 26.4 0 0 3120.5 8 1550 0.9663
p0018 g0018 m0002 0 2 165.3 1 0 1 52 990  1 1 50.5  1480 solo-fpp 90 88 -1 0 110.7 0 0.0  0 0 700.3  3 1000 0.3596
p0019 g0019 m0002 0 1 70.2  0 0 0 74 870  0 0 0.0   1330 solo-fpp 90 88 -1 0 50.9  0 0.0  0 0 380.5  2 850  0.1573
p0020 g0020 m0002 0 4 350.6 2 1 2 18 1280 2 2 102.3 1620 solo-fpp 90 88 -1 0 650.8 0 9.8  0 0 1890.2 5 1350 0.7191
;
run;

/* DATA step modifications */
/* Transforming Kills variable to log_kills in order to ensure that the constance variance assumption has been met */
data work.pubgtrain;
	set work.pubg_trainV2;
	log_kills = LOG(kills+1);
	Drop assists revives teamKills DBNOs groupId numGroups rankPoints
		killPlace winPoints maxPlace matchType;
	where matchType="solo-fpp";
run;

title1 'Descriptive Statistics Using PROC UNIVARIATE for Kills';
proc univariate data=work.pubgtrain;
    var log_kills;
    histogram log_kills / normal(mu=est sigma=est) kernel;
    inset skewness kurtosis / position=ne;
    probplot log_kills / normal(mu=est sigma=est);
    inset skewness kurtosis;
run;

/* exploring correlation */
ods graphics / reset=all imagemap;
title1 'Correlation Analysis';

proc corr data=work.pubgtrain rank;
	var WinPlacePerc boosts heals vehicleDestroys
		 longestKill walkDistance matchDuration rideDistance roadKills
		swimDistance weaponsAcquired;
	with log_kills;
run;

/* automatic model selection using backwards stepwise selection (including kill-like predictors)*/
ODS graphics / imagemap=ON;
title1 'Backwards Selection';

proc reg data=work.pubgtrain plots(only)=(rsquare adjrsq cp);
	model log_kills = boosts damageDealt headshotKills heals killPoints
		killStreaks longestKill matchDuration rideDistance roadKills swimDistance
		vehicleDestroys walkDistance weaponsAcquired / selection=backward;
	run;
quit;

title1;

/* adjusted selection */
ODS graphics / imagemap=ON;
title1 'Backwards Selection';

proc reg data=work.pubgtrain plots(only)=(rsquare adjrsq cp);
	model log_kills = boosts heals longestKill matchDuration
	rideDistance swimDistance vehicleDestroys walkDistance weaponsAcquired
		/ selection=backward slstay=0.01;
	run;
quit;

title1;

/* model 1 - using multiple linear regression (backward stepwise model) */
ODS graphics off;

title1 'Multiple Linear Regression Model for Predicting kills';
proc reg data=work.pubgtrain plots(maxpoints=none);
model log_kills = boosts winPlacePerc heals matchDuration longestKill
		rideDistance swimDistance vehicleDestroys walkDistance weaponsAcquired;
run;
quit;
