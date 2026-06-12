/* Winsorize macro from Lemmon et al. (JF 2008) 2020-09-11.sas
   Extracted from the local (non-rsubmit) portion.
   Mock firm-level financial data substituted for WRDS/Compustat.
*/

/* Build mock capital structure dataset matching the script's variable names */
data comp_extract1;
  input gvkey $ datadate date9. fyear sich dlc dltt at prcc_f cshpri
        pstkl txditc invt sale oibdp ppent intan dvc Log_sales
        Mkt_book Profitability Tangibility Cash_flow_vol div_payer
        Total_Debt Book_Leverage Mkt_leverage ME ff38;
  datalines;
G001 01JAN2000 2000 3674 0.5  2.1 15.0 25.0 1000 0.1  0.0  0.5 10.0  2.0 5.0 1.0 0.5 2.30 1.5 0.13 0.33 0.12 1 2.6 0.17 0.18 1025 2
G002 01JAN2000 2000 3674 0.3  1.5 12.0 18.0  800 0.2  0.1  0.4  8.0  1.5 4.5 0.9 0.0 2.08 1.4 0.12 0.38 0.11 0 1.8 0.15 0.16  810 3
G003 01JAN2000 2000 3599 0.8  3.2 20.0 30.0 1200 0.3  0.2  0.8 12.0  2.5 6.0 1.2 0.8 2.48 1.6 0.14 0.30 0.15 1 4.0 0.20 0.21 1230 4
G004 01JAN2000 2000 4512 0.2  0.8  8.0 10.0  600 0.0  0.0  0.2  6.0  1.0 3.0 0.5 0.2 1.79 1.2 0.10 0.38 0.09 0 1.0 0.10 0.12  602 5
G005 01JAN2000 2000 2000 1.0  4.0 25.0 35.0 1500 0.4  0.3  1.0 15.0  3.0 7.5 1.5 1.0 2.71 1.8 0.15 0.31 0.18 1 5.0 0.23 0.24 1540 6
G006 01JAN2001 2001 5000 0.4  1.8 14.0 22.0  900 0.15 0.05 0.6  9.0  1.8 4.8 1.0 0.4 2.20 1.45 0.12 0.34 0.11 1 2.2 0.16 0.17  920 2
G007 01JAN2001 2001 5000 0.6  2.4 18.0 26.0 1100 0.25 0.15 0.7 11.0  2.2 5.5 1.1 0.6 2.40 1.55 0.13 0.32 0.14 1 3.0 0.18 0.19 1130 3
G008 01JAN2001 2001 3500 0.1  0.5  6.0  8.0  500 0.05 0.0  0.1  5.0  0.8 2.5 0.4 0.0 1.61 1.1 0.10 0.40 0.08 0 0.6 0.08 0.10  503 4
G009 01JAN2001 2001 6770 0.7  2.8 22.0 32.0 1300 0.35 0.25 0.9 13.0  2.7 6.5 1.3 0.7 2.56 1.65 0.14 0.31 0.16 1 3.5 0.22 0.23 1330 5
G010 01JAN2001 2001 7200 0.9  3.6 24.0 34.0 1400 0.38 0.28 0.95 14.0 2.9 7.0 1.4 0.9 2.64 1.75 0.15 0.31 0.17 1 4.5 0.21 0.22 1450 6
G011 01JAN2002 2002 3674 1.2  5.0 30.0 40.0 1600 0.50 0.40 1.2 16.0  3.2 8.0 1.6 1.2 2.77 1.9 0.16 0.30 0.20 1 6.2 0.26 0.27 1650 2
G012 01JAN2002 2002 4500 0.05 0.3  4.0  5.0  400 0.02 0.0  0.1  4.0  0.6 2.0 0.3 0.0 1.39 1.05 0.12 0.40 0.07 0 0.35 0.07 0.09 401 3
G013 01JAN2002 2002 5500 0.45 2.0 16.0 24.0  950 0.20 0.10 0.65 9.5  1.9 5.0 1.05 0.45 2.25 1.5 0.12 0.35 0.12 1 2.45 0.17 0.18  970 4
G014 01JAN2002 2002 6000 0.55 2.2 17.0 25.0 1050 0.22 0.12 0.68 10.5 2.1 5.2 1.08 0.55 2.35 1.52 0.13 0.33 0.13 1 2.75 0.19 0.20 1070 5
G015 01JAN2002 2002 7500 0.85 3.4 23.0 33.0 1350 0.37 0.27 0.92 13.5 2.8 6.8 1.35 0.85 2.60 1.70 0.14 0.31 0.17 1 4.25 0.22 0.23 1380 6
;
run;

/* Fama-French 38-industry classification macro from Lemmon et al. (JF 2008) */
%macro ff38(dsin=, dsout=, sicvar=sich, varname=ff38);
  data &dsout;
  set &dsin;
  if ( &sicvar ge 0100 and &sicvar le 0999) then &varname= 1;
  if ( &sicvar ge 1000 and &sicvar le 1299) then &varname= 2;
  if ( &sicvar ge 1300 and &sicvar le 1399) then &varname= 3;
  if ( &sicvar ge 1400 and &sicvar le 1499) then &varname= 4;
  if ( &sicvar ge 1500 and &sicvar le 1799) then &varname= 5;
  if ( &sicvar ge 2000 and &sicvar le 2099) then &varname= 6;
  if ( &sicvar ge 2100 and &sicvar le 2199) then &varname= 7;
  if ( &sicvar ge 2200 and &sicvar le 2299) then &varname= 8;
  if ( &sicvar ge 2300 and &sicvar le 2399) then &varname= 9;
  if ( &sicvar ge 2400 and &sicvar le 2499) then &varname=10;
  if ( &sicvar ge 2500 and &sicvar le 2599) then &varname=11;
  if ( &sicvar ge 2600 and &sicvar le 2661) then &varname=12;
  if ( &sicvar ge 2700 and &sicvar le 2799) then &varname=13;
  if ( &sicvar ge 2800 and &sicvar le 2899) then &varname=14;
  if ( &sicvar ge 2900 and &sicvar le 2999) then &varname=15;
  if ( &sicvar ge 3000 and &sicvar le 3099) then &varname=16;
  if ( &sicvar ge 3100 and &sicvar le 3199) then &varname=17;
  if ( &sicvar ge 3200 and &sicvar le 3299) then &varname=18;
  if ( &sicvar ge 3300 and &sicvar le 3399) then &varname=19;
  if ( &sicvar ge 3400 and &sicvar le 3499) then &varname=20;
  if ( &sicvar ge 3500 and &sicvar le 3599) then &varname=21;
  if ( &sicvar ge 3600 and &sicvar le 3699) then &varname=22;
  if ( &sicvar ge 3700 and &sicvar le 3799) then &varname=23;
  if ( &sicvar ge 3800 and &sicvar le 3879) then &varname=24;
  if ( &sicvar ge 3900 and &sicvar le 3999) then &varname=25;
  if ( &sicvar ge 4000 and &sicvar le 4799) then &varname=26;
  if ( &sicvar ge 4800 and &sicvar le 4829) then &varname=27;
  if ( &sicvar ge 4830 and &sicvar le 4899) then &varname=28;
  if ( &sicvar ge 4900 and &sicvar le 4949) then &varname=29;
  if ( &sicvar ge 4950 and &sicvar le 4959) then &varname=30;
  if ( &sicvar ge 4960 and &sicvar le 4969) then &varname=31;
  if ( &sicvar ge 4970 and &sicvar le 4979) then &varname=32;
  if ( &sicvar ge 5000 and &sicvar le 5199) then &varname=33;
  if ( &sicvar ge 5200 and &sicvar le 5999) then &varname=34;
  if ( &sicvar ge 6000 and &sicvar le 6999) then &varname=35;
  if ( &sicvar ge 7000 and &sicvar le 8999) then &varname=36;
  if ( &sicvar ge 9000 and &sicvar le 9999) then &varname=37;
  if &varname eq . then &varname = 38;
  run;
%mend;

/* Apply FF38 classification */
%ff38(dsin=comp_extract1, dsout=comp_extract1, varname=ff38_check);

/* Winsorize macro from Lemmon et al. (JF 2008) */
%macro winsor(dsetin=, dsetout=, byvar=none, vars=, type=winsor, pctl=1 99);
  %if &dsetout = %then %let dsetout = &dsetin;
  %let varL=;
  %let varH=;
  %let xn=1;
  %do %until ( %scan(&vars,&xn)= );
    %let token = %scan(&vars,&xn);
    %let varL = &varL &token.L;
    %let varH = &varH &token.H;
    %let xn=%EVAL(&xn + 1);
  %end;
  %let xn=%eval(&xn-1);
  data xtemp;
    set &dsetin;
    run;
  %if &byvar = none %then %do;
    data xtemp;
      set xtemp;
      xbyvar = 1;
      run;
    %let byvar = xbyvar;
  %end;
  proc sort data = xtemp; by &byvar; run;
  proc univariate data = xtemp noprint;
    by &byvar;
    var &vars;
    output out = xtemp_pctl PCTLPTS = &pctl PCTLPRE = &vars PCTLNAME = L H;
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

/* Invoke winsorize macro on leverage and firm characteristics */
%winsor(dsetin=comp_extract1, dsetout=comp_extract_w,
  byvar=none,
  vars=Log_sales Mkt_book Profitability Tangibility Cash_flow_vol,
  type=winsor, pctl=1 99);

/* Summary stats matching Step 1.6 in Lemmon et al. script */
proc sql;
  create table beta1 as
  select distinct mean(Book_Leverage) as mean,
                  median(Book_Leverage) as median,
                  std(Book_Leverage) as std
  from comp_extract_w;
quit;
data beta1; format stat $30.; set beta1; stat='Book Leverage'; run;

proc sql;
  create table beta2 as
  select distinct mean(Mkt_leverage) as mean,
                  median(Mkt_leverage) as median,
                  std(Mkt_leverage) as std
  from comp_extract_w;
quit;
data beta2; format stat $30.; set beta2; stat='Market Leverage'; run;

proc sql;
  create table beta3 as
  select distinct mean(Log_sales) as mean,
                  median(Log_sales) as median,
                  std(Log_sales) as std
  from comp_extract_w;
quit;
data beta3; format stat $30.; set beta3; stat='Log sales'; run;

proc sql;
  create table beta4 as
  select distinct mean(Mkt_book) as mean,
                  median(Mkt_book) as median,
                  std(Mkt_book) as std
  from comp_extract_w;
quit;
data beta4; format stat $30.; set beta4; stat='Market to book'; run;

data result;
  set beta1 beta2 beta3 beta4;
run;

proc print data=result noobs;
  title 'Capital Structure Summary Statistics (Lemmon et al. JF 2008 replication)';
  var stat mean median std;
  format mean median std 8.4;
run;
