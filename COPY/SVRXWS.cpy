      ******************************************************************
      *  SVRXWS - SHARED WORKING-STORAGE CONSTANTS                     *
      ******************************************************************
       01  SVRX-CONSTANTS.
      *    Nine-quarter projection horizon (Q1..Q9 inclusive).
           05  SVRX-MAX-QTR            PIC 9(02) VALUE 9.
      *    Confidence level for IRB capital (0.999).
           05  SVRX-IRB-CL             PIC 9V9(6) VALUE 0.999000.
      *    Asymptotic correlation bounds for corporate (Basel).
           05  SVRX-RHO-MIN            PIC 9V9(4) VALUE 0.1200.
           05  SVRX-RHO-MAX            PIC 9V9(4) VALUE 0.2400.
      *    Regulatory LGD floors (percent).
           05  SVRX-LGD-FLR-MTG        PIC 9(03)V99 VALUE 010.00.
           05  SVRX-LGD-FLR-CORP       PIC 9(03)V99 VALUE 045.00.
      *    PPNR factor sensitivities.  See methodology SEVERIX-METH-07.
           05  SVRX-NIM-BETA-T10Y      PIC S9V9(4) VALUE +0.4200.
           05  SVRX-NIM-BETA-T3M       PIC S9V9(4) VALUE -0.3100.
           05  SVRX-FEE-BETA-EQ        PIC S9V9(4) VALUE +0.0600.
      *    Capital action assumptions under stress.
           05  SVRX-DIV-PAYOUT         PIC 9V99    VALUE 0.30.
           05  SVRX-BUYBACK-FLG        PIC X(01)   VALUE 'N'.

       01  SVRX-RETCODE                PIC S9(04) COMP VALUE ZERO.
       01  SVRX-SQLCODE                PIC S9(09) COMP VALUE ZERO.
       01  SVRX-WS-DATE                PIC 9(08)  VALUE ZERO.
       01  SVRX-WS-TIMESTAMP           PIC X(26)  VALUE SPACES.
       01  SVRX-WS-MSG                 PIC X(132) VALUE SPACES.
