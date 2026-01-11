*&---------------------------------------------------------------------*
*& Report Y171996_UN09_EX02
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN09_EX02 NO STANDARD PAGE HEADING.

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
      gs_min_airline    TYPE gty_airline_total.

" Variables for file handling
DATA: lv_filename  TYPE string,
      lv_path      TYPE string,
      gt_file_data TYPE TABLE OF string,
      gs_line      TYPE string.

" Working variables
DATA: lv_min_fltime TYPE i VALUE 999999.

*----------------------------------------------------------------------*
* Selection Screen
*----------------------------------------------------------------------*
PARAMETERS: p_class TYPE string LOWER CASE DEFAULT 'SE1739',
            p_code  TYPE string LOWER CASE DEFAULT 'SE171996'.

*----------------------------------------------------------------------*
* Main Processing
*----------------------------------------------------------------------*
START-OF-SELECTION.

  " Step 1: Build file path
  CONCATENATE p_class '_' p_code '_U9.txt' INTO lv_filename.
  CONCATENATE '/tmp/' lv_filename INTO lv_path.

  " Step 2: Open and read existing file
  WRITE: / '================================================'.
  WRITE: / ' OPEN FILE & ADD NEW DATA'.
  WRITE: / '================================================'.
  SKIP 1.
  WRITE: / 'Opening file on Application Server:'.
  WRITE: / '   File Path:', lv_path.

  OPEN DATASET lv_path FOR INPUT IN TEXT MODE ENCODING UTF-8.
  IF sy-subrc = 0.
    " Read existing data
    DO.
      READ DATASET lv_path INTO gs_line.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      APPEND gs_line TO gt_file_data.
    ENDDO.
    CLOSE DATASET lv_path.

    WRITE: / '   Status: File opened successfully'.
    WRITE: / '   Lines read:', lines( gt_file_data ).
  ELSE.
    WRITE: / '   Status: File not found'.
    EXIT.
  ENDIF.

  SKIP 1.

  " Step 3: Find airline with shortest total flight time
  WRITE: / 'Finding airline with shortest total flight time:'.
  WRITE: / '------------------------------------------------'.

  SELECT * FROM spfli INTO TABLE gt_spfli
    WHERE fltime > 0.

  IF sy-subrc = 0.
    " Calculate total flight time per airline
    LOOP AT gt_spfli INTO gs_spfli.
      READ TABLE gt_airline_totals INTO gs_airline_total
           WITH KEY carrid = gs_spfli-carrid.

      IF sy-subrc = 0.
        gs_airline_total-total_fltime = gs_airline_total-total_fltime + gs_spfli-fltime.
        MODIFY gt_airline_totals FROM gs_airline_total INDEX sy-tabix.
      ELSE.
        gs_airline_total-carrid = gs_spfli-carrid.
        gs_airline_total-total_fltime = gs_spfli-fltime.
        APPEND gs_airline_total TO gt_airline_totals.
      ENDIF.
      CLEAR gs_airline_total.
    ENDLOOP.

    " Sort and display all airlines with their total flight times
    SORT gt_airline_totals BY total_fltime ASCENDING.

    WRITE: / 'All Airlines Flight Time Summary:'.
    WRITE: / '+-------------+-------------------------+'.
    WRITE: / '|   Airline   | Total Flight Time (min) |'.
    WRITE: / '+-------------+-------------------------+'.

    LOOP AT gt_airline_totals INTO gs_airline_total.
      DATA: lv_carrid_display(11) TYPE c,
            lv_fltime_display(23) TYPE c.

      lv_carrid_display = gs_airline_total-carrid.
      lv_fltime_display = gs_airline_total-total_fltime.

      WRITE: / '|', lv_carrid_display, '|', lv_fltime_display, '|'.

      " Get the first one (shortest)
      IF sy-tabix = 1.
        gs_min_airline = gs_airline_total.
      ENDIF.
    ENDLOOP.
    WRITE: / '+-------------+-------------------------+'.

    SKIP 1.
    WRITE: / 'Winner: Airline with shortest total flight time'.
    WRITE: / '   Airline Code:', gs_min_airline-carrid.
    WRITE: / '   Total Time:  ', gs_min_airline-total_fltime, 'minutes'.

    " Step 4: Add new data below old data
    APPEND '--- NEW DATA: SHORTEST FLIGHT TIME AIRLINE ---' TO gt_file_data.

    CONCATENATE 'Shortest airline:' gs_min_airline-carrid
                INTO gs_line SEPARATED BY space.
    APPEND gs_line TO gt_file_data.

    " Add flight details for shortest airline
    LOOP AT gt_spfli INTO gs_spfli WHERE carrid = gs_min_airline-carrid.
      DATA: lv_fltime_str  TYPE string,
            lv_deptime_str TYPE string,
            lv_arrtime_str TYPE string.

      lv_fltime_str = gs_spfli-fltime.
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
                  lv_fltime_str
                  lv_deptime_str
                  lv_arrtime_str
                  INTO gs_line SEPARATED BY '|'.
      APPEND gs_line TO gt_file_data.
      CLEAR: lv_fltime_str, lv_deptime_str, lv_arrtime_str.
    ENDLOOP.

    " Step 5: Write updated data back to file
    OPEN DATASET lv_path FOR OUTPUT IN TEXT MODE ENCODING UTF-8.
    IF sy-subrc = 0.
      LOOP AT gt_file_data INTO gs_line.
        TRANSFER gs_line TO lv_path.
      ENDLOOP.
      CLOSE DATASET lv_path.
      WRITE: / 'New data added successfully to file'.
    ELSE.
      WRITE: / 'Error: Cannot write to file'.
    ENDIF.

  ELSE.
    WRITE: / 'Error: No data found in SPFLI table'.
    EXIT.
  ENDIF.

  SKIP 2.

  " Step 6: Show data in beautiful format
  PERFORM display_file_content.
  SKIP 1.
  PERFORM display_flight_details.

*----------------------------------------------------------------------*
* Subroutines
*----------------------------------------------------------------------*
FORM display_file_content.

  WRITE: / '================================================'.
  WRITE: / 'FILE CONTENT DISPLAY'.
  WRITE: / '================================================'.
  SKIP 1.

  DATA: lv_counter TYPE i VALUE 1.

  LOOP AT gt_file_data INTO gs_line.
    " Check if this is a header line
    IF gs_line CS 'NEW DATA' OR gs_line CS 'Winner' OR gs_line CS 'Shortest airline'.
      WRITE: / '-', gs_line.
    ELSEIF gs_line CS '|' AND gs_line NS 'NEW DATA'.
      " This is flight data - skip for now, will show in separate section
    ELSEIF gs_line IS NOT INITIAL.
      WRITE: /5 gs_line.
    ENDIF.
  ENDLOOP.

  WRITE: / 'Total lines in file:', lines( gt_file_data ).

ENDFORM.

FORM display_flight_details.

  WRITE: / '================================================'.
  WRITE: / 'FLIGHT DETAILS - SHORTEST AIRLINE'.
  WRITE: / '================================================'.
  SKIP 1.

  DATA: lv_has_flight_data TYPE abap_bool VALUE abap_false.

  " Display flight details in a nice table format
  LOOP AT gt_file_data INTO gs_line.
    IF gs_line CS '|' AND gs_line NS 'NEW DATA' AND gs_line NS 'Shortest airline'.

      " Print header only once
      IF lv_has_flight_data = abap_false.
        WRITE: / '+---------+--------+-----------+-------------+-------------+-----------+-------------+-------------+---------+---------+---------+'.
        WRITE: / '| Airline | Flight | From Ctry |  From City  | From Airport|  To Ctry  |   To City   | To Airport  |Fl.Time  |Dep.Time |Arr.Time |'.
        WRITE: / '+---------+--------+-----------+-------------+-------------+-----------+-------------+-------------+---------+---------+---------+'.
        lv_has_flight_data = abap_true.
      ENDIF.

      " Parse and display flight data
      SPLIT gs_line AT '|' INTO DATA(lv_carrid) DATA(lv_connid) DATA(lv_countryfr)
                                DATA(lv_cityfrom) DATA(lv_airpfrom) DATA(lv_countryto)
                                DATA(lv_cityto) DATA(lv_airpto) DATA(lv_fltime)
                                DATA(lv_deptime) DATA(lv_arrtime).

      " Format fields for display
      DATA: lv_carrid_f(7)    TYPE c,
            lv_connid_f(6)    TYPE c,
            lv_countryfr_f(9) TYPE c,
            lv_cityfrom_f(11) TYPE c,
            lv_airpfrom_f(11) TYPE c,
            lv_countryto_f(9) TYPE c,
            lv_cityto_f(11)   TYPE c,
            lv_airpto_f(11)   TYPE c,
            lv_fltime_f(7)    TYPE c,
            lv_deptime_f(7)   TYPE c,
            lv_arrtime_f(7)   TYPE c.

      lv_carrid_f = lv_carrid.
      lv_connid_f = lv_connid.
      lv_countryfr_f = lv_countryfr.
      lv_cityfrom_f = lv_cityfrom.
      lv_airpfrom_f = lv_airpfrom.
      lv_countryto_f = lv_countryto.
      lv_cityto_f = lv_cityto.
      lv_airpto_f = lv_airpto.
      lv_fltime_f = lv_fltime.
      lv_deptime_f = lv_deptime.
      lv_arrtime_f = lv_arrtime.

      WRITE: / '|', lv_carrid_f, '|', lv_connid_f, '|', lv_countryfr_f,
               '|', lv_cityfrom_f, '|', lv_airpfrom_f, '|', lv_countryto_f,
               '|', lv_cityto_f, '|', lv_airpto_f, '|', lv_fltime_f,
               '|', lv_deptime_f, '|', lv_arrtime_f, '|'.
    ENDIF.
  ENDLOOP.

  IF lv_has_flight_data = abap_true.
    WRITE: / '+---------+--------+-----------+-------------+-------------+-----------+-------------+-------------+---------+---------+---------+'.
  ELSE.
    WRITE: / 'No flight data found in file'.
  ENDIF.

ENDFORM.
