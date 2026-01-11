*&---------------------------------------------------------------------*
*& Report Y171996_U07_EX1
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN07_EX01.




TYPES :
   BEGIN OF gty_alv,
     carrid   TYPE scarr-carrid,      "ID
     carrname TYPE scarr-carrname,    "Airline
     connid   TYPE spfli-connid,      "No.
     cityfrom TYPE spfli-cityfrom,    "Depart city
     cityto   TYPE spfli-cityto,      "Arrival city
     deptime  TYPE spfli-deptime,     "Depart
     arrtime  TYPE spfli-arrtime,     "Arrival
   END OF gty_alv.

DATA: gs_layout         TYPE slis_layout_alv,
      gt_fcat           TYPE slis_t_fieldcat_alv, "Storage field catalog list
      gt_grid           TYPE TABLE OF gty_alv.    "Storage data for list/grid

INCLUDE Y171996_UN07_EX01_T01. " Global declarations
INCLUDE Y171996_UN07_EX01_F00. " ALV logic
INCLUDE Y171996_UN07_EX01_F01. " Business logic

SELECTION-SCREEN: BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-b01.
PARAMETERS p_mode TYPE char1 AS LISTBOX VISIBLE LENGTH 10 OBLIGATORY.
SELECTION-SCREEN: END OF BLOCK b1.

INITIALIZATION.
  DATA: lt_values TYPE vrm_values,
        ls_value  TYPE vrm_value.

  ls_value-key = '1'.
  ls_value-text = 'List Display'.
  APPEND ls_value TO lt_values.

  ls_value-key = '2'.
  ls_value-text = 'Grid Display'.
  APPEND ls_value TO lt_values.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'P_MODE'
      values = lt_values.

START-OF-SELECTION.

  PERFORM get_data.
  PERFORM display_alv USING p_mode.
