# DISCONTO

Commercial Paper (CP) issuance, lifecycle and administration subsystem
for a money-center bank issuer-agent / IPA (Issuing & Paying Agent) shop.

DISCONTO covers the daily and intra-day batch operations that an
IPA performs on behalf of CP issuers: program enrolment, dealer
placement intake, discount-basis pricing, DTC eligibility settlement,
daily discount accrual, dealer-commission accrual, rollover and
maturity processing, position and holder reporting, dealer settlement
recon (Fed/DTC), and downstream General-Ledger feed.

## Scope

| Area | Programs |
|------|----------|
| Master maintenance         | `CP000MST` |
| Issuance / pricing         | `CP100ISS`, `CP110ROL` |
| Daily accrual              | `CP200ACR` |
| Maturity & redemption      | `CP300MAT` |
| Dealer commissions         | `CP400DLR` |
| GL feed                    | `CP500GLP` |
| Position / aging           | `CP600RPT` |
| Investor / holder advices  | `CP700INT` |
| DTC settlement recon       | `CP800REC` |
| Audit / SOX log            | `CP900AUD` |

## Conventions

* Source: IBM Enterprise COBOL for z/OS V6+, free-form is **not** used;
  fixed format columns 8-72 throughout.
* DB2 SQL via embedded EXEC SQL precompiler.
* VSAM KSDS for the issuance master and the dealer master.
* QSAM flat files for daily extracts and GL feeds.
* All monetary amounts are USD packed-decimal (COMP-3) with two
  implied decimals unless flagged `*-DEC4` (four decimals, used for
  unit prices and discount rates).
* Day-count for U.S. domestic CP is ACT/360 (money-market basis).
* Business-day calendar: U.S. Federal Reserve calendar plus DTC
  early-close days; weekends are non-business.
* All dates are CCYYMMDD packed where stored, and `S9(8) COMP` in
  working storage.

## Daily flow

```
            CPDAILY.JCL
                |
   +------------+------------+--------------+----------------+
   |            |            |              |                |
CP000MST    CP100ISS     CP200ACR       CP300MAT         CP400DLR
   |            |            |              |                |
   +-------+----+------------+----+---------+----------------+
           |                      |
        CP500GLP              CP600RPT
                                   |
                               CP700INT
                                   |
                               CP800REC
```

## File layouts

See `src/copy/*.cpy`. The canonical record layout is `CPMSTR.cpy`
(issuance master). Transaction (placement / rollover / maturity)
records use `CPTRAN.cpy`. GL postings use `CPGLREC.cpy`.

## Build

The `scripts/build.sh` driver invokes the IBM `IGYCRCTL` precompiler
for each program in `src/cobol/`. JCL is parameterised through
`SYMBOLS.JCL` and the standard mainframe library concatenation
order: PROCLIB, COPYLIB, LOADLIB.

## Operational notes

* `CP200ACR` must run **after** `CP100ISS` and **before** `CP500GLP`
  on the daily cycle, otherwise discount amortisation for newly
  issued paper will be missed in the day's GL feed.
* `CP800REC` reads the prior-day DTC settlement file in IPA
  Match-Tolerance form (DTC participant 901, internal IPA cabinet).
* The `JCL/CPMONTH.JCL` job stream produces the monthly
  Reg-2a-7 maturity-bucket report and the dealer 1099-INT extract.

## License

Internal IPA operations library. Not distributed.
