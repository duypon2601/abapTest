*&---------------------------------------------------------------------*
*& Report Y171996_UN10_EX01
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN10_EX01.
*----------------------------------------------------------------------*
* TYPE-POOLS
*----------------------------------------------------------------------*
TYPE-POOLS: ICON.

*----------------------------------------------------------------------*
* DATA DECLARATIONS
*----------------------------------------------------------------------*
TYPES: BEGIN OF TY_BILL,
         STATUS           TYPE ICON_D,
         USER_ID          TYPE CHAR10,
         ORDER_ID         TYPE CHAR10,
         PURCHASE_DATE    TYPE DATS,
         DELIVERY_DATE    TYPE DATS,
         EMAIL            TYPE CHAR40,
         DELIVERY_ADDRESS TYPE CHAR40,
         ERDAT            TYPE DATS,
         ERZET            TYPE TIMS,
         ERNAM            TYPE CHAR12,
         AEDAT            TYPE DATS,
         AEZET            TYPE TIMS,
         AENAM            TYPE CHAR12,
       END OF TY_BILL.

DATA: GT_BILL  TYPE TABLE OF TY_BILL,
      GS_BILL  TYPE TY_BILL,
      GV_COUNT TYPE I,
      GV_MODE  TYPE C LENGTH 1.

*----------------------------------------------------------------------*
* SELECTION SCREEN
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK B1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: P_USER  TYPE CHAR10 OBLIGATORY,
              P_ORDER TYPE CHAR10 OBLIGATORY.
SELECTION-SCREEN END OF BLOCK B1.

SELECTION-SCREEN BEGIN OF BLOCK B2 WITH FRAME TITLE TEXT-002.
  PARAMETERS: RB_DISP  RADIOBUTTON GROUP GRP1 DEFAULT 'X',
              RB_UPD   RADIOBUTTON GROUP GRP1,
              RB_BATCH RADIOBUTTON GROUP GRP1.
SELECTION-SCREEN END OF BLOCK B2.

*----------------------------------------------------------------------*
* START-OF-SELECTION
*----------------------------------------------------------------------*
START-OF-SELECTION.
  " Determine mode
  IF RB_DISP = 'X'.
    GV_MODE = 'D'.
  ELSEIF RB_UPD = 'X'.
    GV_MODE = 'U'.
  ELSE.
    GV_MODE = 'B'.
  ENDIF.

  " Execute based on mode
  CASE GV_MODE.
    WHEN 'D'.
      PERFORM GET_DATA.
      IF GV_COUNT > 0.
        PERFORM DISPLAY_SIMPLE.
      ENDIF.

    WHEN 'U'.
      PERFORM GET_DATA.
      PERFORM DISPLAY_SIMPLE.
      PERFORM SAVE_DATA.

    WHEN 'B'.
      PERFORM UPDATE_BATCH.
  ENDCASE.

*----------------------------------------------------------------------*
* FORM GET_DATA
*----------------------------------------------------------------------*
FORM GET_DATA.
  CLEAR: GT_BILL, GV_COUNT.

  " Get data from database table
  SELECT USER_ID
         ORDER_ID
         PURCHASE_DATE
         DELIVERY_DATE
         EMAIL
         DELIVERY_ADDRESS
         ERDAT
         ERZET
         ERNAM
         AEDAT
         AEZET
         AENAM
    FROM Y171996_TST1
    INTO CORRESPONDING FIELDS OF TABLE GT_BILL
    WHERE USER_ID = P_USER
      AND ORDER_ID = P_ORDER.

  " Count records
  DESCRIBE TABLE GT_BILL LINES GV_COUNT.

  " Show message
  IF GV_COUNT > 0.
    MESSAGE I001(Y171996_UNIT10) WITH GV_COUNT.
  ELSE.
    MESSAGE I002(Y171996_UNIT10).
  ENDIF.

  " Set initial status icons
  LOOP AT GT_BILL INTO GS_BILL.
    GS_BILL-STATUS = ICON_LED_YELLOW.
    MODIFY GT_BILL FROM GS_BILL INDEX SY-TABIX.
  ENDLOOP.
ENDFORM.

*----------------------------------------------------------------------*
* FORM DISPLAY_SIMPLE
*----------------------------------------------------------------------*
FORM DISPLAY_SIMPLE.
  " Simple display using WRITE statements
  WRITE: / 'Bill Payment Information'.
  WRITE: / '========================'.
  WRITE: /.

  LOOP AT GT_BILL INTO GS_BILL.
    WRITE: / 'Status:', GS_BILL-STATUS,
           / 'User ID:', GS_BILL-USER_ID,
           / 'Order ID:', GS_BILL-ORDER_ID,
           / 'Purchase Date:', GS_BILL-PURCHASE_DATE,
           / 'Delivery Date:', GS_BILL-DELIVERY_DATE,
           / 'Email:', GS_BILL-EMAIL,
           / 'Delivery Address:', GS_BILL-DELIVERY_ADDRESS,
           / 'Created On:', GS_BILL-ERDAT,
           / 'Created At:', GS_BILL-ERZET,
           / 'Created By:', GS_BILL-ERNAM,
           / 'Changed On:', GS_BILL-AEDAT,
           / 'Changed At:', GS_BILL-AEZET,
           / 'Changed By:', GS_BILL-AENAM,
           / '------------------------'.
  ENDLOOP.

  IF GV_MODE = 'U'.
    WRITE: / 'Mode: Create/Update - Editable'.
  ELSE.
    WRITE: / 'Mode: Display - Read Only'.
  ENDIF.
ENDFORM.

*----------------------------------------------------------------------*
* FORM SAVE_DATA
*----------------------------------------------------------------------*
FORM SAVE_DATA.
  " Simple save logic
  LOOP AT GT_BILL INTO GS_BILL.
    " Update audit fields
    GS_BILL-AEDAT = SY-DATUM.
    GS_BILL-AEZET = SY-UZEIT.
    GS_BILL-AENAM = SY-UNAME.

    " Update database
    UPDATE Y171996_TST1 SET
      DELIVERY_DATE = SY-DATUM
      AEDAT = GS_BILL-AEDAT
      AEZET = GS_BILL-AEZET
      AENAM = GS_BILL-AENAM
    WHERE USER_ID = GS_BILL-USER_ID
      AND ORDER_ID = GS_BILL-ORDER_ID.
  ENDLOOP.

  COMMIT WORK.

  IF SY-SUBRC = 0.
    MESSAGE S005(Y171996_UNIT10).
  ELSE.
    MESSAGE E006(Y171996_UNIT10).
  ENDIF.
ENDFORM.

*----------------------------------------------------------------------*
* FORM UPDATE_BATCH
*----------------------------------------------------------------------*
FORM UPDATE_BATCH.
  DATA: LV_JOBNAME  TYPE BTCJOB,
        LV_JOBCOUNT TYPE BTCJOBCNT.

  " Create job name
  CONCATENATE 'SE171996' '_Unit10_' SY-DATUM INTO LV_JOBNAME.

  " Open job
  CALL FUNCTION 'JOB_OPEN'
    EXPORTING
      JOBNAME          = LV_JOBNAME
    IMPORTING
      JOBCOUNT         = LV_JOBCOUNT
    EXCEPTIONS
      CANT_CREATE_JOB  = 1
      INVALID_JOB_DATA = 2
      JOBNAME_MISSING  = 3
      OTHERS           = 4.

  IF SY-SUBRC <> 0.
    MESSAGE E007(Y171996_UNIT10).
    RETURN.
  ENDIF.

  " Submit batch program
  SUBMIT Y171996_UN10_BATCH_JOB
    VIA JOB LV_JOBNAME NUMBER LV_JOBCOUNT
    AND RETURN.

  " Close job
  CALL FUNCTION 'JOB_CLOSE'
    EXPORTING
      JOBCOUNT          = LV_JOBCOUNT
      JOBNAME           = LV_JOBNAME
      STRTIMMED         = 'X'
    EXCEPTIONS
      CANT_START_JOB    = 1
      INVALID_STARTDATE = 2
      JOBNAME_MISSING   = 3
      JOB_CLOSE_FAILED  = 4
      JOB_NOSTEPS       = 5
      JOB_NOTEX         = 6
      LOCK_FAILED       = 7
      OTHERS            = 8.

  IF SY-SUBRC = 0.
    MESSAGE S008(Y171996_UNIT10) WITH LV_JOBNAME.
    WRITE: / 'Batch job created:', LV_JOBNAME.
    WRITE: / 'Check SM37 for job status'.
  ELSE.
    MESSAGE E009(Y171996_UNIT10).
  ENDIF.
ENDFORM.
