*&---------------------------------------------------------------------*
*& Report Y171996_UN09_EX01
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN09_EX01.

*----------------------------------------------------------------------*
* Data Declarations
*----------------------------------------------------------------------*
" Internal table for SPFLI data
DATA: gt_spfli TYPE TABLE OF spfli,
      gs_spfli TYPE spfli.

" Internal table for airline totals
TYPES: BEGIN OF gty_airline_total,
         carrid       TYPE spfli-carrid,
         total_fltime TYPE i,
       END OF gty_airline_total.

DATA: gt_airline_totals TYPE TABLE OF gty_airline_total,
      gs_airline_total  TYPE gty_airline_total,
      gs_max_airline    TYPE gty_airline_total.

" Variables for file handling
DATA: lv_filename TYPE string,
      lv_path     TYPE string,
      gt_output   TYPE TABLE OF string,
      gs_output   TYPE string.

" Working variables
DATA: lv_max_fltime TYPE i,
      lv_carrid     TYPE spfli-carrid.

*----------------------------------------------------------------------*
* Selection Screen
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_class TYPE string LOWER CASE DEFAULT 'SE1739',
              p_code  TYPE string LOWER CASE DEFAULT 'SE171996'.
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.

  " Select all data from SPFLI
  SELECT * FROM spfli INTO TABLE gt_spfli.

  IF sy-subrc = 0.
    " Calculate total flight time per airline (skip records with 0 flight time)
    LOOP AT gt_spfli INTO gs_spfli WHERE fltime > 0.
      " Read existing entry for this airline
      READ TABLE gt_airline_totals INTO gs_airline_total
           WITH KEY carrid = gs_spfli-carrid.

      IF sy-subrc = 0.
        " Update existing total
        gs_airline_total-total_fltime = gs_airline_total-total_fltime + gs_spfli-fltime.
        MODIFY gt_airline_totals FROM gs_airline_total INDEX sy-tabix.
      ELSE.
        " Create new entry
        gs_airline_total-carrid = gs_spfli-carrid.
        gs_airline_total-total_fltime = gs_spfli-fltime.
        APPEND gs_airline_total TO gt_airline_totals.
      ENDIF.

      CLEAR: gs_airline_total, gs_spfli.
    ENDLOOP.

    " Find airline with longest total flight time
    LOOP AT gt_airline_totals INTO gs_airline_total.
      IF gs_airline_total-total_fltime > lv_max_fltime.
        lv_max_fltime = gs_airline_total-total_fltime.
        gs_max_airline = gs_airline_total.
      ENDIF.
    ENDLOOP.

    " Display winner
    WRITE: / 'Airline with longest total flight time:'.
    WRITE: / '  ', 'Carrier ID', ':', gs_max_airline-carrid COLOR COL_POSITIVE.
    WRITE: / '  ', 'Total Flight Time', ':', gs_max_airline-total_fltime COLOR COL_POSITIVE, 'minutes'.
    SKIP 1.

    " Display all airlines in a clean table
    WRITE: / 'All Airlines Ranking:'.
    WRITE: / '+------------+------------------+'.
    DATA: lv_table_header TYPE string.
    CONCATENATE '| ' 'Carrier ID' ' | ' 'Total Flight Time' '|' INTO lv_table_header.
    WRITE: / lv_table_header.
    WRITE: / '+------------+------------------+'.

    " Sort by flight time descending
    SORT gt_airline_totals BY total_fltime DESCENDING.

    LOOP AT gt_airline_totals INTO gs_airline_total.
      DATA: lv_fltime_str(10) TYPE c.

      " Format flight time with proper alignment
      WRITE gs_airline_total-total_fltime TO lv_fltime_str RIGHT-JUSTIFIED.

      " Display table output with proper spacing
      IF gs_airline_total-carrid = gs_max_airline-carrid.
        WRITE: / '|     ', gs_airline_total-carrid COLOR COL_KEY, '  |', lv_fltime_str COLOR COL_POSITIVE, '      |'.
      ELSE.
        WRITE: / '|     ', gs_airline_total-carrid, '  |', lv_fltime_str, '      |'.
      ENDIF.

      CLEAR: lv_fltime_str.
    ENDLOOP.

    WRITE: / '+------------+------------------+'.
    SKIP 1.

    " Prepare data for file upload
    CLEAR: gt_output.

    " Simple file header
    CONCATENATE 'Winner airline:' gs_max_airline-carrid
                INTO gs_output SEPARATED BY space.
    APPEND gs_output TO gt_output.
    gs_output = ''.
    APPEND gs_output TO gt_output.

    " Add all flights for winner airline
    LOOP AT gt_spfli INTO gs_spfli WHERE carrid = gs_max_airline-carrid.
      " Convert numeric fields to string
      DATA: lv_fltime_file TYPE string,
            lv_deptime_str TYPE string,
            lv_arrtime_str TYPE string.

      lv_fltime_file = gs_spfli-fltime.
      lv_deptime_str = gs_spfli-deptime.
      lv_arrtime_str = gs_spfli-arrtime.

      CONCATENATE gs_spfli-carrid
                  gs_spfli-connid
                  gs_spfli-countryfr
                  gs_spfli-cityfrom
                  gs_spfli-airpfrom
                  gs_spfli-countryto
                  gs_spfli-cityto
                  gs_spfli-airpto
                  lv_fltime_file
                  lv_deptime_str
                  lv_arrtime_str
                  INTO gs_output SEPARATED BY '|'.
      APPEND gs_output TO gt_output.
      CLEAR: lv_fltime_file, lv_deptime_str, lv_arrtime_str.
    ENDLOOP.

    " Upload to Application Server
    CONCATENATE p_class '_' p_code '_U9.txt' INTO lv_filename.
    CONCATENATE '/tmp/' lv_filename INTO lv_path.

    OPEN DATASET lv_path FOR OUTPUT IN TEXT MODE ENCODING UTF-8.
    IF sy-subrc = 0.
      LOOP AT gt_output INTO gs_output.
        TRANSFER gs_output TO lv_path.
      ENDLOOP.
      CLOSE DATASET lv_path.

      SKIP 1.
      WRITE: / 'File Upload Status:'.
      WRITE: / '  ', 'Status', '   :', 'SUCCESS' COLOR COL_POSITIVE.
      WRITE: / '  ', 'File Path', ':', lv_path.
      WRITE: / '  ', 'Lines written:', lines( gt_output ).
    ELSE.
      WRITE: / 'File Upload Status:'.
      WRITE: / '  ', 'Status', ':', 'FAILED' COLOR COL_NEGATIVE.
      WRITE: / '  ', 'File Path', ':', lv_path.
    ENDIF.
  ELSE.
    WRITE: / 'Error: No data found in SPFLI table' COLOR COL_NEGATIVE.
  ENDIF.
