      ******************************************************************
      *  SVRXCAPI - CAPITAL POSITION (PER LEGAL ENTITY, PER SCEN/QTR)  *
      ******************************************************************
       01  SVRX-CAP-REC.
           05  SVRX-C-LEGAL-ENT        PIC X(04).
           05  SVRX-C-SCEN-ID          PIC X(03).
           05  SVRX-C-QTR-IDX          PIC 9(02).
           05  SVRX-C-CET1             PIC S9(13)V99 COMP-3.
           05  SVRX-C-AT1               PIC S9(13)V99 COMP-3.
           05  SVRX-C-T2               PIC S9(13)V99 COMP-3.
           05  SVRX-C-RWA              PIC S9(13)V99 COMP-3.
           05  SVRX-C-LEV-EXP          PIC S9(13)V99 COMP-3.
           05  SVRX-C-CET1-RATIO       PIC S9(03)V9(6) COMP-3.
           05  SVRX-C-T1-RATIO         PIC S9(03)V9(6) COMP-3.
           05  SVRX-C-TOT-RATIO        PIC S9(03)V9(6) COMP-3.
           05  SVRX-C-SLR              PIC S9(03)V9(6) COMP-3.
           05  SVRX-C-FILLER           PIC X(32).
