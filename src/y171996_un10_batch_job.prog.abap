*&---------------------------------------------------------------------*
*& Report Y171996_UN10_BATCH_JOB
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN10_BATCH_JOB.
*----------------------------------------------------------------------*
* MAIN PROCESSING
*----------------------------------------------------------------------*
START-OF-SELECTION.

  " Update all records in the table - Simple version
  UPDATE Y171996_TST1
     SET DELIVERY_DATE = '20250623',
         AEDAT = '20250623',
         AEZET = '120000',
         AENAM = 'BATCH'.

  " Commit the transaction
  COMMIT WORK.

  " Write simple log
  WRITE: / 'Batch update completed',
         / 'All records updated with current date'.
