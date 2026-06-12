/* Stock repurchases EPS accretion analysis
   From: Stock repurchases as an earnings management device-2020-11-24.sas
   Extracted Step 3: Pre/post-buyback EPS calculations and accretion indicator.
   Mock quarterly firm data substituted for WRDS/Compustat/FRB external libnames.
*/

/* Mock quarterly firm data matching the script's variable names */
data comp_extract4;
  input gvkey $ datadate date9. CSHOQ CSHOQ_1 PRCCQ PRSTKCY PSTKQ PSTKQ_1
        PSTKRQ PSTKRQ_1 SSTKY NIQ CHEQ CHEQ_1 EPSPXQ EPSPXQ_1 SALEQ SALEQ_1
        SALEQG REPOPERC REPOSHARES REPO ATQ rate;
  datalines;
G001 31MAR1990 1.05 1.00 45.0 0.5 0.1 0.05 0.08 0.07 0.20 2.5 3.0 2.8 2.38 2.20 50 48 4.2  2.1 0.05 0.45 120.0 0.050
G002 30JUN1990 0.95 1.00 42.0 0.3 0.1 0.07 0.06 0.05 0.15 2.0 2.5 2.3 2.11 2.05 45 44 2.3  1.5 0.07 0.28 100.0 0.049
G003 30SEP1990 1.10 1.05 50.0 0.8 0.2 0.12 0.15 0.12 0.30 3.0 4.0 3.6 2.73 2.50 60 56 7.1  3.8 0.08 0.68 150.0 0.051
G004 31DEC1990 0.80 0.85 38.0 0.2 0.05 0.03 0.04 0.03 0.10 1.5 2.0 1.9 1.88 1.80 35 34 2.9  1.2 0.03 0.17  80.0 0.048
G005 31MAR1991 1.20 1.15 55.0 1.0 0.3 0.20 0.25 0.22 0.40 3.5 5.0 4.5 2.92 2.70 70 65 7.7  5.2 0.09 0.85 180.0 0.053
G006 30JUN1991 1.00 1.00 47.0 0.4 0.1 0.08 0.09 0.08 0.20 2.2 3.2 3.0 2.20 2.10 52 50 4.0  2.0 0.06 0.38 130.0 0.052
G007 30SEP1991 1.15 1.10 52.0 0.7 0.2 0.15 0.18 0.16 0.35 2.8 3.8 3.4 2.43 2.30 62 58 6.9  3.2 0.07 0.60 155.0 0.050
G008 31DEC1991 0.90 0.92 40.0 0.3 0.08 0.05 0.06 0.05 0.12 1.8 2.2 2.0 2.00 1.95 40 39 2.6  1.3 0.04 0.27  90.0 0.047
G009 31MAR1992 1.05 1.00 48.0 0.6 0.15 0.10 0.12 0.10 0.25 2.6 3.5 3.2 2.48 2.35 55 52 5.8  2.9 0.07 0.50 135.0 0.049
G010 30JUN1992 0.98 1.00 44.0 0.25 0.08 0.06 0.07 0.06 0.18 2.1 2.8 2.6 2.14 2.08 47 45 4.4  1.8 0.05 0.22 110.0 0.048
;
run;

/* Step 3.1. Estimate Pre-buyback and post-buyback EPS - from script Step 3 */
data comp_extract4;
  set comp_extract4;
  qtrdate = intnx('qtr', datadate, 0, 'E');
  preEPS = epspxq_1 / cshoq_1;
  rate1 = rate / 100;
  w = intck('day', datadate, qtrdate) / 90;
  postEPS = (epspxq_1 - w*(cshoq - cshoq_1)*prccq*rate1) /
            (cshoq_1 - w*(cshoq - cshoq_1));
  AsifEPS1 = niq / (cshoq_1 + 0.5*(sstky + pstkq - pstkq_1));
  AsifEPS2 = (niq - w*(cshoq - cshoq_1)*prccq*rate1) /
             (cshoq_1 + 0.5*(sstky + pstkq - pstkq_1));
  if (preEPS / prccq) > rate1 then acc1 = 1;
  else acc1 = 0;
  if (postEPS / prccq) > rate1 then acc2 = 1;
  else acc2 = 0;
  preerror = (preEPS - AsifEPS1) / AsifEPS1;
run;

/* Count accretive firm-quarters */
proc sql;
  create table accretion_summary as
  select distinct
    sum(acc1) as n_accretive_pre,
    sum(acc2) as n_accretive_post,
    count(*) as n_total,
    mean(preerror) as mean_preerror
  from comp_extract4;
quit;

proc print data=accretion_summary noobs;
  title 'Repurchase Accretion Summary (Stock Repurchases EPS Mgmt Replication)';
  format n_accretive_pre n_accretive_post n_total 6.0
         mean_preerror 8.4;
run;

/* %winsor macro from the same script */
%macro winsor(dsetin=, dsetout=, byvar=none, vars=, type=winsor, pctl=1 99);
  %if &dsetout = %then %let dsetout = &dsetin;
  %let varL=; %let varH=; %let xn=1;
  %do %until ( %scan(&vars,&xn)= );
    %let token = %scan(&vars,&xn);
    %let varL = &varL &token.L;
    %let varH = &varH &token.H;
    %let xn=%EVAL(&xn + 1);
  %end;
  %let xn=%eval(&xn-1);
  data xtemp; set &dsetin; run;
  %if &byvar = none %then %do;
    data xtemp; set xtemp; xbyvar = 1; run;
    %let byvar = xbyvar;
  %end;
  proc sort data=xtemp; by &byvar; run;
  proc univariate data=xtemp noprint;
    by &byvar; var &vars;
    output out=xtemp_pctl PCTLPTS=&pctl PCTLPRE=&vars PCTLNAME=L H;
    run;
  data &dsetout;
    merge xtemp xtemp_pctl;
    by &byvar;
    array trimvars{&xn} &vars;
    array trimvarl{&xn} &varL;
    array trimvarh{&xn} &varH;
    do xi = 1 to dim(trimvars);
      %if &type = winsor %then %do;
        if not missing(trimvars{xi}) then do;
          if (trimvars{xi} < trimvarl{xi}) then trimvars{xi} = trimvarl{xi};
          if (trimvars{xi} > trimvarh{xi}) then trimvars{xi} = trimvarh{xi};
        end;
      %end;
      %else %do;
        if not missing(trimvars{xi}) then do;
          if (trimvars{xi} < trimvarl{xi}) then delete;
          if (trimvars{xi} > trimvarh{xi}) then delete;
        end;
      %end;
    end;
    drop &varL &varH xbyvar xi;
    run;
%mend winsor;

/* Apply winsorization to repurchase variables as in Step 2.2 of the script */
%winsor(dsetin=comp_extract4, dsetout=comp_extract4_w,
  byvar=none,
  vars=repo reposhares repoperc niq saleq,
  type=winsor, pctl=1 99);

/* Summary stats on repurchase activity - Step 2.5 */
proc univariate data=comp_extract4_w noprint;
  var repo;
  output out=temp pctlpts=(25 50 75) pctlpre=p_ mean=mean std=stddev n=n;
run;
data temp; format stat $20.; set temp; stat='Net repurchases'; run;

proc univariate data=comp_extract4_w noprint;
  var reposhares;
  output out=temp1 pctlpts=(25 50 75) pctlpre=p_ mean=mean std=stddev n=n;
run;
data temp1; format stat $20.; set temp1; stat='Repurchased shares'; run;

data repurchase_stats;
  set temp temp1;
run;

proc print data=repurchase_stats noobs;
  title 'Repurchase Descriptive Statistics';
  var stat n mean stddev p_25 p_50 p_75;
  format mean stddev p_25 p_50 p_75 8.3;
run;
