/* Shareholder voting regression discontinuity design
   From: Cunat et al (JF 2012) 2020-11-05.sas
   Extracted local (non-rsubmit) portions: vote data cleaning,
   pass/fail dummy, percentage window construction, and FF3+MOM
   abnormal return estimation on mock data.
   Mock ISS Voting Analytics data substituted for external .dta file.
*/

/* Mock shareholder meeting / vote result data
   Mimics the cleaned 'data5' dataset from the Cunat script:
   for = vote fraction for (relative to 0.5 threshold)
   pass = passed/failed dummy
   meetingdate, ticker, ret, mktrf, smb, hml, umd = FF factors
   beta1..beta4 = pre-estimated FF coefficients
*/
data data5;
  input ticker $ meetingdate date9. for pass ret mktrf smb hml umd
        beta1 beta2 beta3 beta4 year;
  format meetingdate date9.;
  datalines;
AAPL 15JAN2005 0.48 0 0.012 0.008 0.003 0.002 0.001 1.20 0.30 0.15 0.10 2005
AAPL 15JAN2005 0.52 1 0.015 0.010 0.004 0.003 0.002 1.20 0.30 0.15 0.10 2005
MSFT 20FEB2005 0.47 0 0.008 0.006 0.002 0.001 0.000 0.95 0.20 0.10 0.05 2005
MSFT 20FEB2005 0.53 1 0.011 0.009 0.003 0.002 0.001 0.95 0.20 0.10 0.05 2005
IBM  10MAR2005 0.46 0 0.010 0.007 0.003 0.002 0.001 1.05 0.25 0.12 0.08 2005
IBM  10MAR2005 0.54 1 0.013 0.010 0.004 0.003 0.002 1.05 0.25 0.12 0.08 2005
GE   05APR2005 0.49 0 0.009 0.007 0.002 0.001 0.001 0.90 0.18 0.09 0.04 2005
GE   05APR2005 0.51 1 0.011 0.008 0.003 0.002 0.001 0.90 0.18 0.09 0.04 2005
XOM  15MAY2005 0.45 0 0.007 0.005 0.002 0.001 0.000 0.85 0.15 0.08 0.03 2005
XOM  15MAY2005 0.55 1 0.009 0.007 0.003 0.002 0.001 0.85 0.15 0.08 0.03 2005
INTC 20JUN2006 0.48 0 0.011 0.008 0.003 0.002 0.001 1.15 0.28 0.14 0.09 2006
INTC 20JUN2006 0.52 1 0.014 0.011 0.004 0.003 0.002 1.15 0.28 0.14 0.09 2006
JPM  10JUL2006 0.47 0 0.009 0.007 0.002 0.001 0.001 1.10 0.22 0.11 0.07 2006
JPM  10JUL2006 0.53 1 0.012 0.009 0.004 0.002 0.001 1.10 0.22 0.11 0.07 2006
WMT  15AUG2006 0.46 0 0.008 0.006 0.002 0.001 0.000 0.80 0.16 0.08 0.03 2006
WMT  15AUG2006 0.54 1 0.010 0.008 0.003 0.002 0.001 0.80 0.16 0.08 0.03 2006
BAC  20SEP2006 0.49 0 0.010 0.007 0.003 0.002 0.001 1.20 0.30 0.15 0.10 2006
BAC  20SEP2006 0.51 1 0.013 0.010 0.004 0.003 0.002 1.20 0.30 0.15 0.10 2006
T    10OCT2007 0.45 0 0.007 0.005 0.002 0.001 0.000 0.90 0.19 0.09 0.05 2007
T    10OCT2007 0.55 1 0.009 0.007 0.003 0.002 0.001 0.90 0.19 0.09 0.05 2007
;
run;

/* Step 2.2.1. Calculate expected returns and abnormal returns (alphas)
   from Cunat et al. script */
data data5;
  set data5;
  expected_ret = sum(mktrf*beta1, smb*beta2, hml*beta3, umd*beta4);
  alpha1 = sum(ret, -expected_ret);
run;

/* Step 2.2.2. Add percentage windows around 50% threshold
   - core RDD design from Cunat et al. */
data data5;
  set data5;
  if for >= 0.45 and for <= 0.55 then five  = 1; else five  = 0;
  if for >= 0.40 and for <= 0.60 then ten   = 1; else ten   = 0;
  if for >= 0.48 and for <= 0.52 then two   = 1; else two   = 0;
  if for >= 0.49 and for <= 0.51 then one   = 1; else one   = 0;
run;

/* Summary: abnormal returns near the threshold */
proc sql;
  create table rdd_summary as
  select distinct
    pass,
    count(*) as n_obs,
    mean(alpha1) as mean_alpha,
    mean(for) as mean_vote_share
  from data5
  where five = 1
  group by pass;
quit;

proc print data=rdd_summary noobs;
  title 'RDD Summary: Abnormal Returns Near 50% Vote Threshold';
  title2 'Cunat et al. (JF 2012) Replication';
  var pass n_obs mean_alpha mean_vote_share;
  format mean_alpha mean_vote_share 8.5;
run;

/* Fama-French abnormal return regression for window observations */
proc reg data=data5 noprint tableout outest=coeff_rdd;
  where five = 1;
  model alpha1 = pass;
quit;

data coeff_rdd;
  set coeff_rdd;
  where _Type_ = 'PARMS';
  keep _Type_ Intercept pass;
run;

proc print data=coeff_rdd noobs;
  title 'OLS: Effect of Passage on Abnormal Returns (5% window)';
  format Intercept pass 8.5;
run;
