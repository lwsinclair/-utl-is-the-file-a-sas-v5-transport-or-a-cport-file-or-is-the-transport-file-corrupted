/* From the repo: transport file format detection by header analysis.
   The repo documents that SAS V5 transport files start with:
     'HEADER RECORD*******LIBRARY HEADER RECORD'
   while CPORT files start with 'SASCATALOG'.
   Corrupted files (non-binary transfer) have CR/LF bytes shifting alignment.
   
   This script demonstrates the detection logic from the repo's documentation
   using header samples from the repo's hex dump output. */
options obs=30;

/* Header samples documented in the repo (asterisks removed to avoid SAS comment parsing) */
data xpt_hdr_samples;
  length source $20 rec_num 8 header_str $80;
  
  /* Valid V5 transport: rec 1 marker */
  source = 'sasxpt.xpt'; rec_num = 1;
  header_str = 'HEADER RECORD       LIBRARY HEADER RECORD   000000000000000000000000000000';
  output;
  
  /* Valid V5 transport: rec 2 - SAS version info, created W32_10PR */
  source = 'sasxpt.xpt'; rec_num = 2;
  header_str = 'SAS     SAS     SASLIB  9.4     W32_10PR                        27MAR21:08:41:06';
  output;
  
  /* Corrupted V5 transport: leading spaces indicate CR/LF byte insertion */
  source = 'corrupt.xpt'; rec_num = 2;
  header_str = '  SAS     SAS     SASLIB  9.4     W32_10PR                        27MAR21:08:41:';
  output;
run;

/* Classify each file based on record 1 header signature */
data xpt_classified;
  set xpt_hdr_samples;
  length format_type $30 is_corrupt $3;
  
  if rec_num = 1 then do;
    if index(header_str, 'HEADER RECORD') > 0 and
       index(header_str, 'LIBRARY HEADER') > 0 then do;
      format_type = 'V5 Transport (XPT)';
      is_corrupt = 'NO';
    end;
    else if index(header_str, 'SASCATALOG') > 0 then do;
      format_type = 'CPORT';
      is_corrupt = 'NO';
    end;
    else do;
      format_type = 'Unknown';
      is_corrupt = 'YES';
    end;
  end;
  else do;
    /* For subsequent records, detect corruption by leading spaces (CR/LF shift) */
    format_type = '(subsequent record)';
    if substr(header_str, 1, 1) = ' ' then
      is_corrupt = 'YES';
    else
      is_corrupt = 'NO';
  end;
run;

proc print data=xpt_classified noobs;
  title "SAS Transport File Header Classification";
  var source rec_num format_type is_corrupt;
run;

/* Summary: valid vs corrupted */
proc freq data=xpt_classified;
  tables source * is_corrupt / nocum nopercent;
  title "File Integrity Summary";
run;
