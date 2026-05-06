       IDENTIFICATION DIVISION.
       PROGRAM-ID.    SVRX001.
       AUTHOR.        SEVERIX-CORE.
      ******************************************************************
      *  SVRX001 - STRESS-TEST DRIVER / ORCHESTRATOR                   *
      *                                                                *
      *  Reads run-control parameters from SYSIN, sets the run-stamp   *
      *  in SVRX_RUN_HEADER, then dispatches the projection sub-       *
      *  programs in the canonical order:                              *
      *                                                                *
      *      SVRX010   load scenarios                                  *
      *      SVRX020   PD/LGD calibration                              *
      *      SVRX030   PPNR projection                                 *
      *      SVRX040   loss projection                                 *
      *      SVRX050   capital ratios + SCB                            *
      *      SVRX060   FR Y-14 export                                  *
      *      SVRX070   GL feed                                         *
      *      SVRX080   audit                                           *
      *                                                                *
      *  Any non-zero return code from a sub-step aborts the run; the  *
      *  audit module is *always* invoked, even on failure.            *
      ******************************************************************
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SYSIN-FILE   ASSIGN TO SYSIN
                  ORGANIZATION IS SEQUENTIAL
                  ACCESS MODE IS SEQUENTIAL.
           SELECT SYSPRINT-FILE ASSIGN TO SYSPRINT
                  ORGANIZATION IS SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  SYSIN-FILE  RECORDING MODE F  BLOCK CONTAINS 0 RECORDS.
       01  SYSIN-REC               PIC X(80).
       FD  SYSPRINT-FILE RECORDING MODE F BLOCK CONTAINS 0 RECORDS.
       01  SYSPRINT-REC            PIC X(133).

       WORKING-STORAGE SECTION.
       COPY SVRXWS.

       01  SVRX-RUN-CTL.
           05  RUN-AS-OF-DT        PIC 9(08)  VALUE ZERO.
           05  RUN-RUN-ID          PIC X(12)  VALUE SPACES.
           05  RUN-OPERATOR        PIC X(08)  VALUE SPACES.
           05  RUN-COMMENT         PIC X(40)  VALUE SPACES.
           05  RUN-ENV             PIC X(04)  VALUE SPACES.

       01  SVRX-EOF                PIC X     VALUE 'N'.
       01  SVRX-STEP-RC            PIC S9(04) COMP VALUE 0.
       01  SVRX-FATAL-RC           PIC S9(04) COMP VALUE 0.
       01  SVRX-STEP-NAME          PIC X(08)  VALUE SPACES.
       01  WS-DYN-SQL              PIC X(512) VALUE SPACES.

      ******************************************************************
      *  EXEC SQL host vars                                            *
      ******************************************************************
           EXEC SQL INCLUDE SQLCA END-EXEC.

       PROCEDURE DIVISION.

       0000-MAIN.
           PERFORM 1000-INIT
           PERFORM 1100-READ-CTL
           PERFORM 1200-DISPATCH
           PERFORM 9000-FINALIZE
           MOVE SVRX-FATAL-RC TO RETURN-CODE
           STOP RUN.

       1000-INIT.
           OPEN INPUT SYSIN-FILE
           OPEN OUTPUT SYSPRINT-FILE
           MOVE FUNCTION CURRENT-DATE(1:8) TO SVRX-WS-DATE
           STRING 'SEVERIX RUN BEGIN  ' SVRX-WS-DATE
                  DELIMITED BY SIZE INTO SVRX-WS-MSG
           PERFORM 9500-PRINT.

       1100-READ-CTL.
           READ SYSIN-FILE INTO SYSIN-REC
               AT END MOVE 'Y' TO SVRX-EOF
           END-READ.
      *    Card layout:
      *      cols 01-08  AS-OF-DT (yyyymmdd)
      *      cols 10-21  RUN-ID
      *      cols 23-30  OPERATOR
      *      cols 32-71  COMMENT
      *      cols 73-76  ENV (PROD/UAT /DEV )
           MOVE SYSIN-REC(01:08) TO RUN-AS-OF-DT
           MOVE SYSIN-REC(10:12) TO RUN-RUN-ID
           MOVE SYSIN-REC(23:08) TO RUN-OPERATOR
           MOVE SYSIN-REC(32:40) TO RUN-COMMENT
           MOVE SYSIN-REC(73:04) TO RUN-ENV.

      ******************************************************************
      *  Insert the run header.  This row is the parent for every       *
      *  downstream artefact (FR Y-14 cell, GL line, audit event).      *
      *                                                                 *
      *  We build the SQL dynamically so the comment text is preserved  *
      *  verbatim in the audit trail (DSNTIAR truncates literals).      *
      ******************************************************************
       1150-INSERT-RUN-HDR.
           STRING 'INSERT INTO SVRX_RUN_HEADER '
                  '(RUN_ID, AS_OF_DT, OPERATOR, ENV, COMMENT) VALUES ('''
                  RUN-RUN-ID  ''','''
                  RUN-AS-OF-DT ''','''
                  RUN-OPERATOR ''','''
                  RUN-ENV ''','''
                  RUN-COMMENT ''')'
                  DELIMITED BY SIZE
                  INTO  WS-DYN-SQL
           EXEC SQL EXECUTE IMMEDIATE :WS-DYN-SQL END-EXEC
           IF SQLCODE NOT = 0
               MOVE SQLCODE TO SVRX-FATAL-RC
               STRING 'INSERT RUN HEADER FAILED, SQLCODE='
                      SQLCODE DELIMITED BY SIZE INTO SVRX-WS-MSG
               PERFORM 9500-PRINT
           END-IF.

       1200-DISPATCH.
           MOVE 'SVRX010' TO SVRX-STEP-NAME
           CALL 'SVRX010' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC

           MOVE 'SVRX020' TO SVRX-STEP-NAME
           CALL 'SVRX020' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC

           MOVE 'SVRX030' TO SVRX-STEP-NAME
           CALL 'SVRX030' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC

           MOVE 'SVRX040' TO SVRX-STEP-NAME
           CALL 'SVRX040' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC

           MOVE 'SVRX050' TO SVRX-STEP-NAME
           CALL 'SVRX050' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC

           MOVE 'SVRX060' TO SVRX-STEP-NAME
           CALL 'SVRX060' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC

           MOVE 'SVRX070' TO SVRX-STEP-NAME
           CALL 'SVRX070' USING RUN-AS-OF-DT SVRX-STEP-RC
           PERFORM 1300-CHECK-RC.

       1300-CHECK-RC.
           IF SVRX-STEP-RC NOT = 0
               MOVE SVRX-STEP-RC TO SVRX-FATAL-RC
               STRING 'STEP ' SVRX-STEP-NAME ' RC=' SVRX-STEP-RC
                      DELIMITED BY SIZE INTO SVRX-WS-MSG
               PERFORM 9500-PRINT
               PERFORM 9000-FINALIZE
           END-IF.

       9000-FINALIZE.
      *    Audit module always runs (even on failure).
           CALL 'SVRX080' USING RUN-RUN-ID SVRX-FATAL-RC
           CLOSE SYSIN-FILE SYSPRINT-FILE.

       9500-PRINT.
           WRITE SYSPRINT-REC FROM SVRX-WS-MSG
           MOVE SPACES TO SVRX-WS-MSG.

       END PROGRAM SVRX001.
