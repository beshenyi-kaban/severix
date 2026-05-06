      ******************************************************************
      *  SVRXACCT - LOAN / EXPOSURE RECORD (WHOLESALE + RETAIL)        *
      *                                                                *
      *  One row per exposure as of the as-of date.  Retail pools are  *
      *  represented as a single synthetic record with POOL-FLG = 'Y'  *
      *  and the EAD/PD/LGD already pool-weighted.                     *
      *                                                                *
      *  Length: 512 bytes (fixed).  Block is 8 records (4096).        *
      ******************************************************************
       01  SVRX-ACCT-REC.
           05  SVRX-ACCT-KEY.
               10 SVRX-LEGAL-ENT       PIC X(04).
               10 SVRX-PORTFOLIO       PIC X(02).
               10 SVRX-OBLIGOR-ID      PIC X(12).
               10 SVRX-FACILITY-ID     PIC X(16).
           05  SVRX-AS-OF-DATE         PIC 9(08).
           05  SVRX-PRODUCT            PIC X(04).
           05  SVRX-CCY                PIC X(03).
      *    EAD is in reporting currency (USD), 11.2 fixed-point.
           05  SVRX-EAD                PIC S9(11)V99 COMP-3.
           05  SVRX-DRAWN              PIC S9(11)V99 COMP-3.
           05  SVRX-UNDRAWN            PIC S9(11)V99 COMP-3.
      *    Through-the-cycle annual PD, expressed as basis points.
      *    A 25 here means 0.25% PD.
           05  SVRX-PD-BPS             PIC 9(05)V99 COMP-3.
      *    Downturn LGD as percent (0 - 100).  Reg floor is applied
      *    later in SVRX020 (28% retail mortgage, 45% senior unsec).
           05  SVRX-LGD-PCT            PIC 9(03)V99 COMP-3.
           05  SVRX-MATURITY-DT        PIC 9(08).
           05  SVRX-ORIG-DT            PIC 9(08).
      *    Risk grade on the firm's 21-point master scale (1=AAA).
           05  SVRX-RISK-GRADE         PIC 9(02).
      *    LTV / DTI / FICO for retail; zero for wholesale.
           05  SVRX-LTV-PCT            PIC 9(03)V99 COMP-3.
           05  SVRX-DTI-PCT            PIC 9(03)V99 COMP-3.
           05  SVRX-FICO               PIC 9(03).
           05  SVRX-DELQ-BUCKET        PIC 9(01).
           05  SVRX-NACCRUAL-FLG       PIC X(01).
           05  SVRX-POOL-FLG           PIC X(01).
      *    Reserved for IRB params (PD/LGD overrides, M, K-factor).
           05  SVRX-IRB-AREA           PIC X(64).
           05  SVRX-FILLER             PIC X(312).
