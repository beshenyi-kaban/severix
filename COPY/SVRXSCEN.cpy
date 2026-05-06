      ******************************************************************
      *  SVRXSCEN - MACRO SCENARIO RECORD                              *
      *                                                                *
      *  One row per (scenario, quarter).  The supervisory horizon is  *
      *  nine quarters from the as-of date (Q0 .. Q9 inclusive).       *
      *                                                                *
      *  SVRX-SCEN-ID:  'BSL' baseline                                 *
      *                 'ADV' adverse                                  *
      *                 'SEV' severely adverse                         *
      *                                                                *
      *  Shocks are *level* values (not deltas) for path variables and *
      *  *delta-from-baseline* for spread variables.  See methodology  *
      *  note SEVERIX-METH-04 for the exact convention.                *
      ******************************************************************
       01  SVRX-SCEN-REC.
           05  SVRX-SCEN-ID            PIC X(03).
           05  SVRX-QTR-IDX            PIC 9(02).
           05  SVRX-QTR-END-DT         PIC 9(08).
      *    Real GDP growth, annualized %.
           05  SVRX-GDP-PCT            PIC S9(03)V99 COMP-3.
      *    Unemployment rate, %.
           05  SVRX-UNEMP-PCT          PIC 9(03)V99  COMP-3.
      *    HPI level (index, 100 = baseline Q0).
           05  SVRX-HPI-IDX            PIC 9(05)V99  COMP-3.
      *    CRE price level (index, 100 = baseline Q0).
           05  SVRX-CRE-IDX            PIC 9(05)V99  COMP-3.
      *    BBB corporate spread, bps.
           05  SVRX-BBB-SPRD-BPS       PIC 9(05)     COMP-3.
      *    3M T-bill, %.
           05  SVRX-T3M-PCT            PIC S9(03)V99 COMP-3.
      *    10Y Treasury, %.
           05  SVRX-T10Y-PCT           PIC S9(03)V99 COMP-3.
      *    Equity index level (Wilshire 5000-style, level).
           05  SVRX-EQ-IDX             PIC 9(07)V99  COMP-3.
      *    VIX, points.
           05  SVRX-VIX                PIC 9(03)V99  COMP-3.
      *    USD index (broad nominal).
           05  SVRX-USD-IDX            PIC 9(05)V99  COMP-3.
           05  SVRX-FILLER             PIC X(48).
