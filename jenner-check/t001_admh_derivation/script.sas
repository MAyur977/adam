/* jenner-check bundle: t001_admh_derivation
   Source: ADMH (1).sas (upstream MAyur977/adam)
   This is the same CDISC ADaM ADMH (Medical History) derivation logic the
   author wrote, unmodified below the SOURCE DATA line. The only edits are:
     - the two hardcoded external LIBNAMEs (SDTM_d, adam) pointing at the
       author's private SAS Studio home directories are replaced with small
       inline DATALINES standing in for SDTM_d.mh / SDTM_d.SUPPMH /
       SDTM_d.ADSL, and the final output LIBNAME is dropped in favor of a
       WORK dataset so the run is self-contained.
     - values below are synthetic mock data (not the author's real study
       data), shaped to match the columns and types the script reads.
*/

/* ---- mock SDTM_d.mh -------------------------------------------------- */
data mh;
  length usubjid $ 20 mhseq 8 mhterm $ 40 mhllt $ 40 mhlltcd 8 mhdecod $ 40
         mhptcd 8 mhhlt $ 40 mhhltcd 8 mhhlgt $ 40 mhhlgtcd 8 mhcat $ 20
         mhbodsys $ 40 mhbdsycd 8 mhsoc $ 40 mhsoccd 8 mhstdtc $ 10 mhendtc $ 10
         domain $ 8;
  informat mhstdtc mhendtc $10.;
  input usubjid $ mhseq mhterm $ mhstdtc mhendtc domain $;
  datalines;
XXX-YYY-103-01-1001 1 Seasonal_allergies 2018-03-05 2018-04 ADMH
XXX-YYY-103-01-1002 1 Hypertension 2015 2018-06-15 ADMH
XXX-YYY-103-01-1003 1 Migraine 2019-01-11 2019-01-11 ADMH
;
run;

/* ---- mock SDTM_d.SUPPMH ------------------------------------------------ */
data suppmh;
  length rdomain $ 8 studyid $ 12 usubjid $ 20 idvarval $ 8 qnam $ 8 qval $ 20;
  input rdomain $ studyid $ usubjid $ idvarval qnam $ qval $;
  datalines;
MH XXX-YYY-103 XXX-YYY-103-01-1001 1 MHCLSIG N
MH XXX-YYY-103 XXX-YYY-103-01-1002 1 MHCLSIG Y
MH XXX-YYY-103 XXX-YYY-103-01-1003 1 MHCLSIG N
;
run;

/* ---- mock SDTM_d.ADSL --------------------------------------------------- */
data adsl;
  length studyid $ 12 subjid $ 6 usubjid $ 20 rfstdtc $ 10 siteid $ 4
         sex $ 1 race $ 20 ethnic $ 20 dcsreas $ 20 dcsreasp $ 20
         trt01p $ 12 trt01a $ 12 subdisp $ 20;
  input studyid $ subjid $ usubjid $ rfstdtc siteid $ age sex $ race $
        ethnic $ enrlfl $ scrnfl $ complfl $ saffl $ scrfl $ dcsreas $ dcsreasp $
        trt01p $ trt01pn trt01a $ trt01an trtsdt trtedt cohort cohortn dose
        dthdt dthfl $ eosdt subdisp $;
  format trtsdt trtedt dthdt eosdt yymmdd10.;
  datalines;
XXX-YYY-103 1001 XXX-YYY-103-01-1001 2018-03-01 701 45 M White Not_Hispanic Y N Y Y Y . . Placebo 1 Placebo 1 21260 21320 1 1 54 . N . Completed
XXX-YYY-103 1002 XXX-YYY-103-01-1002 2018-06-10 701 61 F White Not_Hispanic Y N Y Y Y . . Xanomeline_High 2 Xanomeline_High 2 21290 21350 1 1 81 . N . Completed
XXX-YYY-103 1003 XXX-YYY-103-01-1003 2019-01-05 702 38 F Black Not_Hispanic Y N N Y Y AE Rash Xanomeline_Low 3 Xanomeline_Low 3 21460 21500 1 1 54 . N . Discontinued
;
run;

/* ======================================================================
   SOURCE DATA — unmodified from upstream ADMH (1).sas below this line,
   with SDTM_d.<name> / adam.<name> references pointed at the WORK
   datasets built above instead of the author's external LIBNAMEs.
   ====================================================================== */

data mh1;
set mh;
length mhseql $ 40.;
mhseql=put(mhseq,best.);
ASTDY=MHSTDY;
AENDY=MHENDY;
run;

data MH2;
length Studyid $ 12.;
set MH1;
if length(mhstdtc)=10 then do;
ASTDTC=mhstdtc;
ASTDTF="";
end;

if length(mhstdtc)=7 then do;
ASTDTC=catx('-',mhstdtc,'01');
ASTDTF="D";
end;

if length(mhstdtc)=4 then do;
ASTDTC=catx('-',mhstdtc,'01','01');
ASTDTF="M";
end;

if length(mhendtc)=10 then do;
AENDTC=mhendtc;
AENDTF="";
end;

if length(mhendtc)=7 then do;
if substr(mhendtc,6,2) = '02' then AENDTC=catx('-',mhendtc,'28');
else if substr(mhendtc,6,2) in('04' '06' '09' '11' ) then AENDTC=catx('-',mhendtc,'30');
else AENDTC=catx('-',mhendtc,'31');
AENDTF="D";
end;

if length(mhendtc)=4 then do;
AENDTC=catx('-',mhendtc,'12','30');
AENDTF="M";
end;

if length(astdtc)=10 then ASTDT=input(astdtc,yymmdd10.);

if length(aendtc)=10 then AENDT=input(aendtc,yymmdd10.);
FORMAT ASTDT AENDT DATE9.;
drop Domain;
run;

DATA SUPPMH1;
SET suppmh(DROP=RDOMAIN STUDYID);
mhseql=IDVARVAL;
IF QNAM="MHCLSIG" THEN MHCLSIG=QVAL;
RUN;

DATA ADSL1;
SET adsl;
STUDYID="XXX-YYY-103";
USUBJID=catx("-",studyid,"01",subjid);
TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;
RUN;

data MS;
merge MH2 (in=A) SUPPMH1(in=B);
by usubjid mhseql;
DOMAIN="ADMH";
run;

data AMS;
merge MS(in=X) ADSL1(in=Y);
by usubjid;
if X;
run;

%let keep_admh = STUDYID USUBJID DOMAIN SUBJID RFSTDTC SITEID AGE SEX RACE
ETHNIC ENRLFL SCRNFL COMPLFL SAFFL SCRFL DCSREAS DCSREASP TRT01P TRT01PN
TRT01A TRT01AN TRTSDT TRTSTM TRTSDTM TRTEDT TRTETM TRTEDTM COHORT COHORTN
DOSE DTHDT DTHFL EOSDT SUBDISP MHSEQ MHTERM MHLLT MHLLTCD MHDECOD MHPTCD MHHLT
MHHLTCD MHHLGT MHHLGTCD MHCAT MHBODSYS MHBDSYCD MHSOC MHSOCCD MHSTDTC MHENDTC
MHENRF MHCLSIG ASTDT AENDT ASTDY AENDY TRTP TRTPN TRTA TRTAN;

data admh(keep=&keep_admh);
retain &keep_admh;
set AMS;
label STUDYID='Study Identifier' USUBJID='Unique Subject Identifier'
      SUBJID='Subject Identifier for the Study'
      RFSTDTC='Subject Reference Start Date/Time' SITEID='Study Site Identifier'
      AGE='Age' SEX='Sex' RACE='Race' ETHNIC='Ethnicity' ENRLFL='Enrolled Flag'
      SCRNFL='Screen Failure Flag' COMPLFL='Completers Population Flag'
      SAFFL='Safety Population Flag' SCRFL='Screened Population Flag'
      DCSREAS='Reason for Discontinuation from Study'
      DCSREASP='Reason spec for Discont from study'
      TRT01P='Planned Treatment for Period 01'
      TRT01PN='Planned Treatment for Period 01 (N)'
      TRT01A='Actual Treatment for Period 01'
      TRT01AN='Actual Treatment for Period 01 (N)'
      TRTSDT='Date of First Exposure to Treatment'
      TRTSTM='Time of First Exposure to Treatment'
      TRTSDTM='Datetime of First Exposure to Treatment'
      TRTEDT='Date of Last Exposure to Treatment'
      TRTETM='Time of Last Exposure to Treatment'
      TRTEDTM='Datetime of Last Exposure to Treatment' COHORT='Cohort'
      COHORTN='Cohort (N)' DOSE='Dose' DTHDT='Date of Death'
      DTHFL='Subject Death Flag' EOSDT='End of Study Date'
      SUBDISP='Subject Id/Age/Gender/Race' DOMAIN='Domain Abbreviation'
      MHSEQ='Sequence Number' MHTERM='Reported Term for the Medical History'
      MHLLT='Lowest Level Term' MHLLTCD='Lowest Level Term Code'
      MHDECOD='Dictionary-Derived Term' MHPTCD='Preferred Term Code'
      MHHLT='High Level Term' MHHLTCD='High Level Term Code'
      MHHLGT='High Level Group Term' MHHLGTCD='High Level Group Term Code'
      MHCAT='Category for Medical History' MHBODSYS='Body System or Organ Class'
      MHBDSYCD='Body System or Organ Class Code' MHSOC='Primary System Organ Class'
      MHSOCCD='Primary System Organ Class Code'
      MHSTDTC='Start Date/Time of Medical History Event'
      MHENDTC='End Date/Time of Medical History Event'
      MHENRF='End Relative to Reference Period' MHCLSIG='Clinically Significant'
      ASTDT='Analysis Start Date' AENDT='Analysis End Date'
      ASTDY='Analysis Start Relative Day' AENDY='Analysis End Relative Day'
      TRTP='Planned Treatment' TRTPN='Planned Treatment (N)'
      TRTA='Actual Treatment'  TRTAN='Actual Treatment (N)';
run;

proc print data=admh label noobs;
  var usubjid mhterm astdt aendt trtp;
  title "ADMH (mock data) - Analysis Medical History";
run;
