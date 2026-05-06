      ******************************************************************
      *  SVRXGL - GENERAL LEDGER FEED RECORD                           *
      *                                                                *
      *  Schedule-RC chart of accounts.  All amounts in USD, signed    *
      *  packed.  CR/DR is implied by sign:                            *
      *      negative = credit                                         *
      *      positive = debit                                          *
      *  GL-AMT must net to zero across each batch (BATCH-ID).         *
      ******************************************************************
       01  SVRX-GL-REC.
           05  SVRX-GL-BATCH-ID        PIC X(12).
           05  SVRX-GL-SEQ             PIC 9(09).
           05  SVRX-GL-EFFECTIVE-DT    PIC 9(08).
           05  SVRX-GL-LEGAL-ENT       PIC X(04).
           05  SVRX-GL-COA             PIC X(10).
           05  SVRX-GL-COST-CENTER     PIC X(06).
           05  SVRX-GL-CCY             PIC X(03).
           05  SVRX-GL-AMT             PIC S9(13)V99 COMP-3.
           05  SVRX-GL-SCEN-ID         PIC X(03).
           05  SVRX-GL-MEMO            PIC X(40).
           05  SVRX-GL-FILLER          PIC X(13).
