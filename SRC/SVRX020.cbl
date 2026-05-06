       IDENTIFICATION DIVISION.
       PROGRAM-ID.    SVRX020.
       AUTHOR.        SEVERIX-RISK.
      ******************************************************************
      *  SVRX020 - PD / LGD CALIBRATION                                *
      *                                                                *
      *  For each (account, scenario, quarter) combination this        *
      *  program produces a stressed PD and stressed LGD which the     *
      *  loss projection (SVRX040) consumes.                           *
      *                                                                *
      *  The PD model is a single-factor logit with macro-variable     *
      *  shocks layered on the through-the-cycle PD:                   *
      *                                                                *
      *      ln(PD_q / (1-PD_q)) = ln(PD_ttc/(1-PD_ttc))               *
      *                          + b_GDP   * GDP_shock                 *
      *                          + b_UNEMP * UNEMP_shock               *
      *                          + b_HPI   * HPI_shock     (retail)    *
      *                          + b_BBB   * BBB_shock     (wholesale) *
      *                                                                *
      *  LGD is shocked through a downturn beta against HPI for        *
      *  collateralised retail and a fixed downturn lift for whole-    *
      *  sale (capped at 100%, floored at the regulatory minimum).     *
      ******************************************************************
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY SVRXWS.
       COPY SVRXACCT.
       COPY SVRXSCEN.

       01  WS-RC                   PIC S9(04) COMP VALUE 0.
       01  WS-PD-Q                 PIC S9(03)V9(8) COMP-3 VALUE 0.
       01  WS-PD-TTC               PIC S9(03)V9(8) COMP-3 VALUE 0.
       01  WS-LOGIT                PIC S9(05)V9(6) COMP-3 VALUE 0.
       01  WS-EXP                  PIC S9(05)V9(6) COMP-3 VALUE 0.
       01  WS-LGD-S                PIC S9(03)V99   COMP-3 VALUE 0.

       01  WS-BETAS.
      *    Calibrated 2024Q4 - retail.  See SEVERIX-METH-12 §3.2.
           05  B-GDP-RT            PIC S9V9(4) VALUE -0.0850.
           05  B-UNEMP-RT          PIC S9V9(4) VALUE +0.1900.
           05  B-HPI-RT            PIC S9V9(4) VALUE -0.0270.
      *    Wholesale.
           05  B-GDP-WH            PIC S9V9(4) VALUE -0.1100.
           05  B-UNEMP-WH          PIC S9V9(4) VALUE +0.0900.
           05  B-BBB-WH            PIC S9V9(4) VALUE +0.0034.

       LINKAGE SECTION.
       01  LK-AS-OF-DT             PIC 9(08).
       01  LK-RC                   PIC S9(04) COMP.

           EXEC SQL INCLUDE SQLCA END-EXEC.
           EXEC SQL BEGIN DECLARE SECTION END-EXEC.
       01  H-AS-OF-DT              PIC 9(08).
       01  H-LEGAL-ENT             PIC X(04).
       01  H-OBLIGOR-ID            PIC X(12).
       01  H-FACILITY-ID           PIC X(16).
       01  H-PORTFOLIO             PIC X(02).
       01  H-PD-BPS                PIC 9(05)V99 COMP-3.
       01  H-LGD-PCT               PIC 9(03)V99 COMP-3.
       01  H-EAD                   PIC S9(11)V99 COMP-3.
       01  H-SCEN-ID               PIC X(03).
       01  H-QTR-IDX               PIC 9(02).
       01  H-GDP                   PIC S9(03)V99 COMP-3.
       01  H-UNEMP                 PIC 9(03)V99 COMP-3.
       01  H-HPI                   PIC 9(05)V99 COMP-3.
       01  H-BBB                   PIC 9(05)    COMP-3.
       01  H-PD-OUT                PIC 9(05)V9(6) COMP-3.
       01  H-LGD-OUT               PIC 9(03)V99   COMP-3.
           EXEC SQL END DECLARE SECTION END-EXEC.

       PROCEDURE DIVISION USING LK-AS-OF-DT LK-RC.
       0000-MAIN.
           MOVE LK-AS-OF-DT TO H-AS-OF-DT
           PERFORM 2000-CLEAR-OUTPUT
           PERFORM 3000-OPEN-CURSORS
           PERFORM 4000-DRIVE
           PERFORM 5000-CLOSE-CURSORS
           MOVE WS-RC TO LK-RC
           GOBACK.

       2000-CLEAR-OUTPUT.
           EXEC SQL
               DELETE FROM SVRX_PD_LGD
                WHERE AS_OF_DT = :H-AS-OF-DT
           END-EXEC.

       3000-OPEN-CURSORS.
           EXEC SQL
               DECLARE C_ACCT CURSOR FOR
                  SELECT LEGAL_ENT, OBLIGOR_ID, FACILITY_ID, PORTFOLIO,
                         PD_BPS, LGD_PCT, EAD
                    FROM SVRX_ACCT
                   WHERE AS_OF_DT = :H-AS-OF-DT
                     AND ACTIVE_FLG = 'Y'
                  FOR READ ONLY
           END-EXEC
           EXEC SQL OPEN C_ACCT END-EXEC
           IF SQLCODE NOT = 0
               MOVE 12 TO WS-RC
           END-IF.

       4000-DRIVE.
           PERFORM UNTIL WS-RC NOT = 0
               EXEC SQL
                   FETCH C_ACCT INTO :H-LEGAL-ENT, :H-OBLIGOR-ID,
                                     :H-FACILITY-ID, :H-PORTFOLIO,
                                     :H-PD-BPS, :H-LGD-PCT, :H-EAD
               END-EXEC
               IF SQLCODE = 100
                   MOVE 0 TO WS-RC
                   EXIT PERFORM
               END-IF
               IF SQLCODE NOT = 0
                   MOVE 12 TO WS-RC
                   EXIT PERFORM
               END-IF
               PERFORM 4100-PROJECT-ACCT
           END-PERFORM.

      ******************************************************************
      *  For one account, walk every (scenario, quarter) and compute   *
      *  the stressed PD and LGD.                                      *
      ******************************************************************
       4100-PROJECT-ACCT.
      *    PD_TTC = PD_BPS / 10000  -> annual probability.
           COMPUTE WS-PD-TTC = H-PD-BPS / 10000

           PERFORM VARYING H-SCEN-ID FROM 'BSL' BY 1
                   UNTIL H-SCEN-ID = 'XXX'
               EVALUATE H-SCEN-ID
                   WHEN 'BSL' CONTINUE
                   WHEN 'ADV' CONTINUE
                   WHEN 'SEV' CONTINUE
                   WHEN OTHER MOVE 'XXX' TO H-SCEN-ID EXIT PERFORM
               END-EVALUATE
               PERFORM VARYING H-QTR-IDX FROM 1 BY 1
                       UNTIL H-QTR-IDX > SVRX-MAX-QTR
                   PERFORM 4200-FETCH-MACRO
                   PERFORM 4300-CALC-PD
                   PERFORM 4400-CALC-LGD
                   PERFORM 4500-WRITE-ROW
               END-PERFORM
               EVALUATE H-SCEN-ID
                   WHEN 'BSL' MOVE 'ADV' TO H-SCEN-ID
                   WHEN 'ADV' MOVE 'SEV' TO H-SCEN-ID
                   WHEN 'SEV' MOVE 'XXX' TO H-SCEN-ID
               END-EVALUATE
           END-PERFORM.

       4200-FETCH-MACRO.
           EXEC SQL
               SELECT GDP_PCT, UNEMP_PCT, HPI_IDX, BBB_SPRD_BPS
                 INTO :H-GDP, :H-UNEMP, :H-HPI, :H-BBB
                 FROM SVRX_SCEN
                WHERE QTR_IDX = :H-QTR-IDX
                  AND AS_OF_DT = :H-AS-OF-DT
           END-EXEC.

      ******************************************************************
      *  Compute stressed quarterly PD via single-factor logit.        *
      *                                                                *
      *  Note: the supervisory shocks are *level* values for the macro *
      *  variables (e.g. UNEMP=10.4 means 10.4% unemployment in that   *
      *  quarter).  We feed them straight into the logit; the betas    *
      *  were calibrated against levels, not deltas.                   *
      ******************************************************************
       4300-CALC-PD.
           IF H-PORTFOLIO = 'RT' OR H-PORTFOLIO = 'MR'
               COMPUTE WS-LOGIT =
                       FUNCTION LOG (WS-PD-TTC / (1 - WS-PD-TTC))
                       + B-GDP-RT   * H-GDP
                       + B-UNEMP-RT * H-UNEMP
                       + B-HPI-RT   * H-HPI
           ELSE
               COMPUTE WS-LOGIT =
                       FUNCTION LOG (WS-PD-TTC / (1 - WS-PD-TTC))
                       + B-GDP-WH   * H-GDP
                       + B-UNEMP-WH * H-UNEMP
                       + B-BBB-WH   * H-BBB
           END-IF
           COMPUTE WS-EXP = FUNCTION EXP (WS-LOGIT)
           COMPUTE WS-PD-Q = WS-EXP / (1 + WS-EXP)
      *    Convert annual PD to quarterly probability.
           COMPUTE H-PD-OUT = WS-PD-Q / 4.

      ******************************************************************
      *  Apply the downturn LGD lift and floor.                        *
      *                                                                *
      *  Retail mortgage:                                              *
      *      LGD_q = LGD_ttc * (1 + 0.30 * (100 - HPI_idx) / 100)      *
      *  Wholesale (corporate):                                        *
      *      LGD_q = LGD_ttc * 1.20                                    *
      *  Floors:                                                       *
      *      mortgage:        10%                                      *
      *      senior unsec:    45%                                      *
      ******************************************************************
       4400-CALC-LGD.
           IF H-PORTFOLIO = 'MR'
               COMPUTE WS-LGD-S = H-LGD-PCT *
                       (1 + 0.30 * (100 - H-HPI) / 100)
               IF WS-LGD-S < SVRX-LGD-FLR-MTG
                   MOVE SVRX-LGD-FLR-MTG TO WS-LGD-S
               END-IF
           ELSE
               COMPUTE WS-LGD-S = H-LGD-PCT * 1.20
               IF WS-LGD-S < SVRX-LGD-FLR-CORP
                   MOVE SVRX-LGD-FLR-CORP TO WS-LGD-S
               END-IF
           END-IF
           IF WS-LGD-S > 100
               MOVE 100 TO WS-LGD-S
           END-IF
           MOVE WS-LGD-S TO H-LGD-OUT.

       4500-WRITE-ROW.
           EXEC SQL
               INSERT INTO SVRX_PD_LGD
                  (AS_OF_DT, LEGAL_ENT, OBLIGOR_ID, FACILITY_ID,
                   SCEN_ID, QTR_IDX, PD_Q, LGD_PCT)
               VALUES
                  (:H-AS-OF-DT, :H-LEGAL-ENT, :H-OBLIGOR-ID,
                   :H-FACILITY-ID, :H-SCEN-ID, :H-QTR-IDX,
                   :H-PD-OUT, :H-LGD-OUT)
           END-EXEC.

       5000-CLOSE-CURSORS.
           EXEC SQL CLOSE C_ACCT END-EXEC.

       END PROGRAM SVRX020.
