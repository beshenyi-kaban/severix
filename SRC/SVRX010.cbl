       IDENTIFICATION DIVISION.
       PROGRAM-ID.    SVRX010.
       AUTHOR.        SEVERIX-CORE.
      ******************************************************************
      *  SVRX010 - SCENARIO LOAD                                       *
      *                                                                *
      *  Reads the supervisory scenario CSV (BSL/ADV/SEV * Q1..Q9)     *
      *  delivered by the FRB.  Each scenario file is a flat CSV with  *
      *  one header line plus 9 data lines.  All three files are       *
      *  loaded into the SVRX_SCEN table for the current run.          *
      *                                                                *
      *  Returns RC=0 on success, RC=12 on parse failure, RC=08 if a   *
      *  required scenario is missing.                                 *
      ******************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCEN-FILE  ASSIGN TO SCENIN
                  ORGANIZATION IS SEQUENTIAL
                  FILE STATUS IS WS-FS.

       DATA DIVISION.
       FILE SECTION.
       FD  SCEN-FILE  RECORDING MODE F.
       01  SCEN-CSV-REC            PIC X(256).

       WORKING-STORAGE SECTION.
       COPY SVRXWS.
       COPY SVRXSCEN.

       01  WS-FS                   PIC XX VALUE '00'.
       01  WS-EOF                  PIC X  VALUE 'N'.
       01  WS-LINE-NO              PIC 9(05) VALUE 0.
       01  WS-FIELD                PIC X(20) VALUE SPACES.
       01  WS-IDX                  PIC 9(03) VALUE 0.
       01  WS-COL                  PIC 9(03) VALUE 0.
       01  WS-START                PIC 9(03) VALUE 0.
       01  WS-RC                   PIC S9(04) COMP VALUE 0.

       01  WS-LOADED-COUNT         PIC 9(05) VALUE 0.

       LINKAGE SECTION.
       01  LK-AS-OF-DT             PIC 9(08).
       01  LK-RC                   PIC S9(04) COMP.

           EXEC SQL INCLUDE SQLCA END-EXEC.

       PROCEDURE DIVISION USING LK-AS-OF-DT LK-RC.
       0000-MAIN.
           MOVE 0 TO LK-RC
           PERFORM 1000-DELETE-PRIOR
           PERFORM 2000-LOAD-FILE
           IF WS-LOADED-COUNT < 27
      *      we expect 3 scenarios * 9 quarters = 27 rows
               MOVE 8 TO LK-RC
           END-IF
           GOBACK.

       1000-DELETE-PRIOR.
      *    Wipe any prior load for this as-of date so re-runs are idem-
      *    potent.  The DELETE is keyed on AS_OF_DT only; older history
      *    is preserved in the SVRX_SCEN_HIST archive.
           EXEC SQL
               DELETE FROM SVRX_SCEN
                WHERE AS_OF_DT = :LK-AS-OF-DT
           END-EXEC.

       2000-LOAD-FILE.
           OPEN INPUT SCEN-FILE
           IF WS-FS NOT = '00'
               MOVE 12 TO LK-RC
               GOBACK
           END-IF
           PERFORM UNTIL WS-EOF = 'Y'
               READ SCEN-FILE INTO SCEN-CSV-REC
                   AT END MOVE 'Y' TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-LINE-NO
                       IF WS-LINE-NO > 1
                           PERFORM 2100-PARSE-LINE
                           PERFORM 2200-INSERT-ROW
                           ADD 1 TO WS-LOADED-COUNT
                       END-IF
               END-READ
           END-PERFORM
           CLOSE SCEN-FILE.

      ******************************************************************
      *  Parse one CSV row.  Field order:                              *
      *    SCEN_ID, QTR_IDX, QTR_END_DT, GDP, UNEMP, HPI, CRE,         *
      *    BBB_SPRD, T3M, T10Y, EQ_IDX, VIX, USD_IDX                   *
      *                                                                *
      *  All numerics are decimal, no thousands separators, optional   *
      *  leading minus.  Empty fields are not permitted.               *
      ******************************************************************
       2100-PARSE-LINE.
           MOVE 1 TO WS-START
           MOVE 0 TO WS-IDX
           PERFORM VARYING WS-COL FROM 1 BY 1 UNTIL WS-COL > 256
               IF SCEN-CSV-REC(WS-COL:1) = ',' OR
                  SCEN-CSV-REC(WS-COL:1) = X'00'
                   ADD 1 TO WS-IDX
                   COMPUTE WS-FIELD =
                       SCEN-CSV-REC(WS-START:WS-COL - WS-START)
                   PERFORM 2150-ASSIGN
                   COMPUTE WS-START = WS-COL + 1
               END-IF
           END-PERFORM.

       2150-ASSIGN.
           EVALUATE WS-IDX
               WHEN 1  MOVE WS-FIELD(1:3)         TO SVRX-SCEN-ID
               WHEN 2  MOVE WS-FIELD              TO SVRX-QTR-IDX
               WHEN 3  MOVE WS-FIELD              TO SVRX-QTR-END-DT
               WHEN 4  MOVE WS-FIELD              TO SVRX-GDP-PCT
               WHEN 5  MOVE WS-FIELD              TO SVRX-UNEMP-PCT
               WHEN 6  MOVE WS-FIELD              TO SVRX-HPI-IDX
               WHEN 7  MOVE WS-FIELD              TO SVRX-CRE-IDX
               WHEN 8  MOVE WS-FIELD              TO SVRX-BBB-SPRD-BPS
               WHEN 9  MOVE WS-FIELD              TO SVRX-T3M-PCT
               WHEN 10 MOVE WS-FIELD              TO SVRX-T10Y-PCT
               WHEN 11 MOVE WS-FIELD              TO SVRX-EQ-IDX
               WHEN 12 MOVE WS-FIELD              TO SVRX-VIX
               WHEN 13 MOVE WS-FIELD              TO SVRX-USD-IDX
           END-EVALUATE.

       2200-INSERT-ROW.
           EXEC SQL
               INSERT INTO SVRX_SCEN
                  (AS_OF_DT, SCEN_ID, QTR_IDX, QTR_END_DT,
                   GDP_PCT, UNEMP_PCT, HPI_IDX, CRE_IDX,
                   BBB_SPRD_BPS, T3M_PCT, T10Y_PCT,
                   EQ_IDX, VIX, USD_IDX)
               VALUES
                  (:LK-AS-OF-DT, :SVRX-SCEN-ID, :SVRX-QTR-IDX,
                   :SVRX-QTR-END-DT, :SVRX-GDP-PCT, :SVRX-UNEMP-PCT,
                   :SVRX-HPI-IDX, :SVRX-CRE-IDX, :SVRX-BBB-SPRD-BPS,
                   :SVRX-T3M-PCT, :SVRX-T10Y-PCT, :SVRX-EQ-IDX,
                   :SVRX-VIX, :SVRX-USD-IDX)
           END-EXEC.

       END PROGRAM SVRX010.
