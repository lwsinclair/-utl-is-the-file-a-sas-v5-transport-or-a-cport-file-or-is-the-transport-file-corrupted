/* From utl-is-the-file-a-sas-v5-transport-cport-or-is-the-tranport-file-corrupted.sas
   The repo demonstrates creating SAS V5 transport files using PROC COPY.
   Here we use PROC COPY with in-memory libraries to copy sashelp datasets
   and examine their metadata. */
options obs=30;

proc copy in=sashelp out=work;
  select class;
run;quit;

/* Display the copied dataset */
proc print data=work.class(obs=5);
  title "Class dataset copied via PROC COPY";
run;

/* PROC CONTENTS mirrors the repo's proc contents data=sasxpt._all_ */
proc contents data=work.class;
  title "Contents of class dataset (as it would appear in transport file)";
run;

/* Summary statistics on the copied data */
proc means data=work.class n mean min max;
  var age height weight;
  title "Summary statistics for class data";
run;
