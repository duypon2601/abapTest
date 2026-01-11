*&---------------------------------------------------------------------*
*& Include          YZ171996_UN08_EX02_CUSTOMT01
*&---------------------------------------------------------------------*
TABLES: SPFLI.

DATA : GV_OKCODE TYPE SY-UCOMM,
       GT_ALV1   TYPE STANDARD TABLE OF SPFLI.

DATA: GV_GRID_TITLE TYPE LVC_TITLE,
      GS_LAYOUT     TYPE LVC_S_LAYO,
      GS_VARIANT    TYPE DISVARIANT,
      GT_EXCLUDE    TYPE UI_FUNCTIONS,
      GT_SORT       TYPE LVC_T_SORT,
      GT_FILTER     TYPE LVC_T_FILT,
      GT_FIELDCAT   TYPE LVC_T_FCAT.

DATA : GO_CUSTOM_CONT_01 TYPE REF TO CL_GUI_CUSTOM_CONTAINER,
       GO_GRID_01        TYPE REF TO CL_GUI_ALV_GRID.

SELECT-OPTIONS : P_CARR FOR SPFLI-CARRID.
