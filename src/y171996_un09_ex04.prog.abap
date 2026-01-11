*&---------------------------------------------------------------------*
*& Report Y171996_UN09_EX04
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN09_EX04 NO STANDARD PAGE HEADING.

*----------------------------------------------------------------------*
* Data Declarations
*----------------------------------------------------------------------*
" Structure for flight data
TYPES: BEGIN OF gty_flight_data,
         airline   TYPE string,
         flight    TYPE string,
         city_from TYPE string,
         city_to   TYPE string,
       END OF gty_flight_data.

" Internal tables
DATA: gt_flight_data TYPE TABLE OF gty_flight_data,
      gs_flight_data TYPE gty_flight_data.

" Variables for file handling
DATA: lv_upload_path TYPE string,
      gt_raw_data    TYPE TABLE OF string,
      gs_raw_line    TYPE string.

" ALV related data
DATA: go_alv_grid  TYPE REF TO cl_gui_alv_grid,
      go_container TYPE REF TO cl_gui_custom_container.

" Field catalog for ALV
DATA: gt_fieldcat TYPE lvc_t_fcat,
      gs_fieldcat TYPE lvc_s_fcat,
      gs_layout   TYPE lvc_s_layo.

*----------------------------------------------------------------------*
* Selection Screen
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_file TYPE string LOWER CASE OBLIGATORY
              DEFAULT 'D:\thanh\temp\flight_data.txt'.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
  PARAMETERS: p_class TYPE string LOWER CASE DEFAULT 'SE1739',
              p_code  TYPE string LOWER CASE DEFAULT 'SE171996'.
SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
* Text Elements
*----------------------------------------------------------------------*
* TEXT-001: File Upload Settings
* TEXT-002: Student Information

*----------------------------------------------------------------------*
* Main Processing
*----------------------------------------------------------------------*
START-OF-SELECTION.

  " Display header
  WRITE: / '================================================'.
  WRITE: / ' FILE UPLOAD & ALV DISPLAY'.
  WRITE: / '================================================'.
  SKIP 1.

  " Step 1: Validate file path
  IF p_file IS INITIAL.
    WRITE: / 'Error: Please specify a file path' COLOR COL_NEGATIVE.
    EXIT.
  ENDIF.

  WRITE: / 'File Upload Settings:'.
  WRITE: / '- File Path:', p_file.
  WRITE: / '- Class:', p_class.
  WRITE: / '- Student Code:', p_code.
  SKIP 1.

  " Step 2: Upload file from presentation server
  PERFORM upload_file_from_presentation.

  " Step 3: Process uploaded data
  PERFORM process_uploaded_data.

  " Step 4: Display data using ALV
  PERFORM display_data_with_alv.

*----------------------------------------------------------------------*
* Subroutines
*----------------------------------------------------------------------*
FORM upload_file_from_presentation.

  WRITE: / 'Step 1: Uploading file from Presentation Server'.
  WRITE: / '-----------------------------------------------'.
  WRITE: / 'Uploading from:', p_file.

  " Upload file using GUI_UPLOAD
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = p_file
      filetype                = 'ASC'
      has_field_separator     = ''
    TABLES
      data_tab                = gt_raw_data
    EXCEPTIONS
      file_open_error         = 1
      file_read_error         = 2
      no_batch                = 3
      gui_refuse_filetransfer = 4
      invalid_type            = 5
      no_authority            = 6
      unknown_error           = 7
      bad_data_format         = 8
      header_not_allowed      = 9
      separator_not_allowed   = 10
      header_too_long         = 11
      unknown_dp_error        = 12
      access_denied           = 13
      dp_out_of_memory        = 14
      disk_full               = 15
      dp_timeout              = 16
      OTHERS                  = 17.

  IF sy-subrc = 0.
    WRITE: / 'Status: File uploaded successfully' COLOR COL_POSITIVE.
    WRITE: / 'Lines read:', lines( gt_raw_data ).

    " Display file preview
    WRITE: / 'File preview (all lines):'.
    WRITE: / '-------------------------'.

    DATA: lv_counter TYPE i VALUE 1.
    LOOP AT gt_raw_data INTO gs_raw_line.
      WRITE: / lv_counter, ':', gs_raw_line.
      lv_counter = lv_counter + 1.
    ENDLOOP.

  ELSE.
    WRITE: / 'Error: File upload failed' COLOR COL_NEGATIVE.
    WRITE: / 'Return code:', sy-subrc.

    CASE sy-subrc.
      WHEN 1.
        WRITE: / 'Reason: File open error - Check if file exists'.
      WHEN 2.
        WRITE: / 'Reason: File read error - Check file permissions'.
      WHEN 4.
        WRITE: / 'Reason: GUI refuses file transfer'.
      WHEN 13.
        WRITE: / 'Reason: Access denied - Check file permissions'.
      WHEN OTHERS.
        WRITE: / 'Reason: Unknown error - Check file format and path'.
    ENDCASE.
    EXIT.
  ENDIF.

ENDFORM.

FORM process_uploaded_data.

  WRITE: / 'Step 2: Processing uploaded data'.
  WRITE: / '--------------------------------'.

  " Clear flight data table
  CLEAR: gt_flight_data.

  " Debug: Show processing details
  DATA: lv_line_counter TYPE i VALUE 1.

  " Expected format: VNA | Vietnam Airlines | HCM | HaNoi
  LOOP AT gt_raw_data INTO gs_raw_line.

    WRITE: / 'Processing line', lv_line_counter, ':', gs_raw_line.

    " Skip empty lines
    IF gs_raw_line IS INITIAL.
      WRITE: / '  -> Skipped: Empty line'.
      lv_line_counter = lv_line_counter + 1.
      CONTINUE.
    ENDIF.

    " Parse line using | separator
    IF gs_raw_line CS '|'.
      " Use temporary variables to avoid DATA() issues
      DATA: lv_airline_raw   TYPE string,
            lv_flight_raw    TYPE string,
            lv_city_from_raw TYPE string,
            lv_city_to_raw   TYPE string.

      SPLIT gs_raw_line AT '|' INTO lv_airline_raw
                                    lv_flight_raw
                                    lv_city_from_raw
                                    lv_city_to_raw.

      " Clean up spaces
      gs_flight_data-airline = lv_airline_raw.
      gs_flight_data-flight = lv_flight_raw.
      gs_flight_data-city_from = lv_city_from_raw.
      gs_flight_data-city_to = lv_city_to_raw.

      " Remove leading/trailing spaces
      CONDENSE: gs_flight_data-airline,
                gs_flight_data-flight,
                gs_flight_data-city_from,
                gs_flight_data-city_to.

      " Debug: Show parsed data
      WRITE: / '  -> Parsed:', gs_flight_data-airline, '|',
                                gs_flight_data-flight, '|',
                                gs_flight_data-city_from, '|',
                                gs_flight_data-city_to.

      " More lenient validation - only check if airline is not empty
      IF gs_flight_data-airline IS NOT INITIAL.
        APPEND gs_flight_data TO gt_flight_data.
        WRITE: / '  -> Added to table (Record', lines( gt_flight_data ), ')'.
      ELSE.
        WRITE: / '  -> Skipped: Airline code is empty'.
      ENDIF.

      CLEAR: gs_flight_data, lv_airline_raw, lv_flight_raw,
             lv_city_from_raw, lv_city_to_raw.
    ELSE.
      WRITE: / '  -> Skipped: No | separator found'.
    ENDIF.

    lv_line_counter = lv_line_counter + 1.
  ENDLOOP.

  SKIP 1.
  WRITE: / 'Data processing completed'.
  WRITE: / 'Valid records found:', lines( gt_flight_data ).

  " Display processed data summary
  IF gt_flight_data IS NOT INITIAL.
    WRITE: / 'Processed Data Summary:'.
    WRITE: / '+--------+----------------------+----------+----------+'.
    WRITE: / '|Airline |      Flight Name     |City From | City To  |'.
    WRITE: / '+--------+----------------------+----------+----------+'.

    LOOP AT gt_flight_data INTO gs_flight_data.
      DATA: lv_airline_disp(8) TYPE c,
            lv_flight_disp(22) TYPE c,
            lv_from_disp(10)   TYPE c,
            lv_to_disp(10)     TYPE c.

      lv_airline_disp = gs_flight_data-airline.
      lv_flight_disp = gs_flight_data-flight.
      lv_from_disp = gs_flight_data-city_from.
      lv_to_disp = gs_flight_data-city_to.

      WRITE: / '|', lv_airline_disp, '|', lv_flight_disp, '|', lv_from_disp, '|', lv_to_disp, '|'.
    ENDLOOP.

    WRITE: / '+--------+----------------------+----------+----------+'.
  ELSE.
    WRITE: / 'Warning: No valid flight data found' COLOR COL_TOTAL.
    WRITE: / 'Expected format: Airline|Flight Name|City From|City To'.
    WRITE: / 'Example: VNA|Vietnam Airlines|HCM|HaNoi'.
  ENDIF.

ENDFORM.

FORM display_data_with_alv.

  WRITE: / 'Step 3: Displaying data with ALV'.
  WRITE: / '--------------------------------'.

  " Check if we have data to display
  IF gt_flight_data IS INITIAL.
    WRITE: / 'No data available for ALV display' COLOR COL_NEGATIVE.
    EXIT.
  ENDIF.

  " Show summary before ALV
  WRITE: / 'Preparing ALV with', lines( gt_flight_data ), 'records...'.

  " Prepare field catalog
  PERFORM build_field_catalog.

  " Prepare layout
  PERFORM build_alv_layout.

  " Display ALV using cl_salv_table (simpler approach)
  PERFORM display_alv_using_salv.

ENDFORM.

FORM build_field_catalog.

  " Clear field catalog
  CLEAR: gt_fieldcat.

  " Field 1: Airline
  gs_fieldcat-fieldname = 'AIRLINE'.
  gs_fieldcat-coltext = 'Airline'.
  gs_fieldcat-outputlen = 8.
  gs_fieldcat-key = 'X'.
  APPEND gs_fieldcat TO gt_fieldcat.
  CLEAR gs_fieldcat.

  " Field 2: Flight
  gs_fieldcat-fieldname = 'FLIGHT'.
  gs_fieldcat-coltext = 'Flight Name'.
  gs_fieldcat-outputlen = 25.
  APPEND gs_fieldcat TO gt_fieldcat.
  CLEAR gs_fieldcat.

  " Field 3: City From
  gs_fieldcat-fieldname = 'CITY_FROM'.
  gs_fieldcat-coltext = 'City From'.
  gs_fieldcat-outputlen = 12.
  APPEND gs_fieldcat TO gt_fieldcat.
  CLEAR gs_fieldcat.

  " Field 4: City To
  gs_fieldcat-fieldname = 'CITY_TO'.
  gs_fieldcat-coltext = 'City To'.
  gs_fieldcat-outputlen = 12.
  APPEND gs_fieldcat TO gt_fieldcat.
  CLEAR gs_fieldcat.

ENDFORM.

FORM build_alv_layout.

  " Set ALV layout options
  gs_layout-zebra = 'X'.           " Alternating row colors
  gs_layout-grid_title = 'Flight Data from Uploaded File'.
  gs_layout-smalltitle = 'X'.      " Small title
  gs_layout-no_toolbar = ''.       " Show toolbar
  gs_layout-no_totline = ''.       " Show totals line

ENDFORM.

FORM display_alv_using_salv.

  " Use SALV (Simple ALV) for easier implementation
  DATA: lo_alv       TYPE REF TO cl_salv_table,
        lo_functions TYPE REF TO cl_salv_functions,
        lo_columns   TYPE REF TO cl_salv_columns_table,
        lo_column    TYPE REF TO cl_salv_column_table.

  TRY.
      " Create ALV object
      CALL METHOD cl_salv_table=>factory
        IMPORTING
          r_salv_table = lo_alv
        CHANGING
          t_table      = gt_flight_data.

      " Get functions object (for toolbar)
      lo_functions = lo_alv->get_functions( ).
      lo_functions->set_all( abap_true ).

      " Get columns object
      lo_columns = lo_alv->get_columns( ).
      lo_columns->set_optimize( abap_true ).

      " Set column texts
      TRY.
          lo_column ?= lo_columns->get_column( 'AIRLINE' ).
          lo_column->set_long_text( 'Airline Code' ).
          lo_column->set_medium_text( 'Airline' ).
          lo_column->set_short_text( 'Airline' ).
        CATCH cx_salv_not_found.
      ENDTRY.

      TRY.
          lo_column ?= lo_columns->get_column( 'FLIGHT' ).
          lo_column->set_long_text( 'Flight Company Name' ).
          lo_column->set_medium_text( 'Flight Name' ).
          lo_column->set_short_text( 'Flight' ).
        CATCH cx_salv_not_found.
      ENDTRY.

      TRY.
          lo_column ?= lo_columns->get_column( 'CITY_FROM' ).
          lo_column->set_long_text( 'Departure City' ).
          lo_column->set_medium_text( 'City From' ).
          lo_column->set_short_text( 'From' ).
        CATCH cx_salv_not_found.
      ENDTRY.

      TRY.
          lo_column ?= lo_columns->get_column( 'CITY_TO' ).
          lo_column->set_long_text( 'Destination City' ).
          lo_column->set_medium_text( 'City To' ).
          lo_column->set_short_text( 'To' ).
        CATCH cx_salv_not_found.
      ENDTRY.

      " Set title
      DATA: lo_display TYPE REF TO cl_salv_display_settings.
      lo_display = lo_alv->get_display_settings( ).
      lo_display->set_list_header( 'Flight Data Upload - Task 4' ).
      lo_display->set_striped_pattern( abap_true ).

      " Display ALV
      lo_alv->display( ).

      WRITE: / 'ALV display completed successfully' COLOR COL_POSITIVE.
      WRITE: / 'Records displayed:', lines( gt_flight_data ).

    CATCH cx_salv_msg INTO DATA(lo_cx_msg).
      WRITE: / 'Error creating ALV:' COLOR COL_NEGATIVE.
      WRITE: / lo_cx_msg->get_text( ).

      " Fallback: Display using simple list
      PERFORM display_fallback_list.

  ENDTRY.

ENDFORM.

FORM display_fallback_list.

  WRITE: / 'Fallback: Displaying data as simple list'.
  WRITE: / '========================================='.
  SKIP 1.

  WRITE: / 'Flight Data Summary:'.
  WRITE: / '+----------+---------------------------+-------------+-------------+'.
  WRITE: / '| Airline  |        Flight Name        |  City From  |   City To   |'.
  WRITE: / '+----------+---------------------------+-------------+-------------+'.

  LOOP AT gt_flight_data INTO gs_flight_data.
    DATA: lv_air_fall(10)    TYPE c,
          lv_flight_fall(27) TYPE c,
          lv_from_fall(13)   TYPE c,
          lv_to_fall(13)     TYPE c.

    lv_air_fall = gs_flight_data-airline.
    lv_flight_fall = gs_flight_data-flight.
    lv_from_fall = gs_flight_data-city_from.
    lv_to_fall = gs_flight_data-city_to.

    WRITE: / '|', lv_air_fall, '|', lv_flight_fall, '|', lv_from_fall, '|', lv_to_fall, '|'.
  ENDLOOP.

  WRITE: / '+----------+---------------------------+-------------+-------------+'.
  WRITE: / 'Total records:', lines( gt_flight_data ).

ENDFORM.
