      ******************************************************************
      *  SVRXFCST - PROJECTION OUTPUT (PER ACCT, PER SCEN, PER QTR)    *
      *                                                                *
      *  Produced by SVRX040.  One row per (acct, scenario, qtr).      *
      *  Used downstream by SVRX050 (capital ratios) and SVRX060       *
      *  (Y-14 export).                                                *
      ******************************************************************
       01  SVRX-FCST-REC.
           05  SVRX-FCST-KEY.
               10 SVRX-F-LEGAL-ENT     PIC X(04).
               10 SVRX-F-OBLIGOR-ID    PIC X(12).
               10 SVRX-F-FACILITY-ID   PIC X(16).
               10 SVRX-F-SCEN-ID       PIC X(03).
               10 SVRX-F-QTR-IDX       PIC 9(02).
      *    Stressed PD over the quarter (not annualized).
           05  SVRX-F-PD-Q             PIC 9(05)V9(6) COMP-3.
      *    Stressed LGD applied (after floor).
           05  SVRX-F-LGD              PIC 9(03)V99   COMP-3.
      *    EAD projected (drawn + ccf * undrawn).
           05  SVRX-F-EAD              PIC S9(11)V99  COMP-3.
      *    Expected loss this quarter (PD * LGD * EAD).
           05  SVRX-F-EL               PIC S9(11)V99  COMP-3.
      *    Net charge-offs this quarter.
           05  SVRX-F-NCO              PIC S9(11)V99  COMP-3.
      *    PPNR contribution allocated to this acct (NIM share).
           05  SVRX-F-PPNR             PIC S9(11)V99  COMP-3.
      *    RWA (SA, post-stress) for this acct/qtr.
           05  SVRX-F-RWA-SA           PIC S9(13)V99  COMP-3.
      *    RWA (IRB advanced).
           05  SVRX-F-RWA-IRB          PIC S9(13)V99  COMP-3.
      *    Stage flag (CECL): '1' performing, '2' SICR, '3' impaired.
           05  SVRX-F-STAGE            PIC X(01).
           05  SVRX-F-FILLER           PIC X(31).
