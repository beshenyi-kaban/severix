# SEVERIX

Batch supervisory stress-testing engine (CCAR / DFAST style) for large
bank holding companies.  Implements the standard FRB nine-quarter
projection horizon under three macro scenarios (Baseline, Adverse,
Severely Adverse), computing:

* Pre-Provision Net Revenue (PPNR) trajectories
* Credit-loss projections via through-the-cycle PD x downturn LGD x EAD
* Allowance / ACL roll-forward (CECL lifetime overlay)
* RWA (SA & IRB credit, market SA, op SMA) under each scenario
* Capital ratios (CET1, Tier-1, Total, SLR) including the Stress
  Capital Buffer (SCB) ingredient
* FR Y-14A schedules (A.1.A summary, A.1.B income statement,
  A.1.C balance sheet, A.5 retail, A.6 wholesale)
* General-ledger hand-off in the firm's Schedule-RC chart-of-accounts

## Layout

| Directory  | Contents                                                |
|------------|---------------------------------------------------------|
| `SRC/`     | COBOL programs (mainline + sub-modules)                 |
| `COPY/`    | Copybooks (record layouts, scenario, macro shocks, GL)  |
| `JCL/`     | z/OS JCL: load, project, report, post                   |
| `DDL/`     | DB2 z/OS DDL (tablespaces, tables, indexes)             |
| `CTL/`     | DFSORT/IDCAMS control cards                             |
| `DOC/`     | Operations & methodology notes                          |
| `TEST/`    | Unit-test harness (CICS-EXCI driver + golden files)     |

## Operational flow

```
                +----------+
                | SVRX001  |  driver / orchestration
                +----+-----+
                     |
   +---------+-------+--------+-----------+-----------+--------+
   v         v                v           v           v        v
SVRX010  SVRX020          SVRX030     SVRX040     SVRX050  SVRX060
 load     PD/LGD           PPNR        loss        ratios    Y-14
 mart     calibration      project     project     & SCB     export
```

After projection completes, `SVRX070` writes a balanced GL feed to the
firm's general-ledger interface and `SVRX080` writes the immutable audit
trail to the regulatory-evidence VSAM cluster.

## Build / Bind

```
//SVRXBIND JOB ...
// EXEC PGM=DSNHPC,PARM='HOST(IBMCOB),APOSTSQL,SOURCE'
// ...
// EXEC PGM=DSNTIAD,PARM='SYS(DSNX)'
```

See `JCL/SVRXBIND.JCL` for the full bind deck.  Plans are owned by
`SVRX_PLAN` and packages are bound `ISOLATION(CS) CURRENTDATA(NO)`.

## Compliance scope

This implementation is intended for *internal* CCAR/DFAST submissions.
The DFAST 14A schedules generated here are not a substitute for the
firm's official regulatory filing; refer to the Compliance Office before
relying on any output for an external submission.
