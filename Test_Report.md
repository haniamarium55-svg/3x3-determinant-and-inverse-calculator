# 3x3 Determinant & Inverse Calculator (MASM x86) - Test Report

## A. Determinant Test Cases

| Test No. | Matrix as entered | Expected output | Actual output | Pass/Fail |
|---|---|---|---|---|
| D1 | 1 0 0 / 0 1 0 / 0 0 1 | Determinant = +1 |  |  |
| D2 | 2 0 1 / 1 3 2 / 1 1 1 | Determinant = +0 |  |  |
| D3 | -2 1 3 / 4 -5 6 / 7 8 -9 | Determinant = +285 |  |  |
| D4 | 1 2 3 / 0 0 0 / 4 5 6 | Determinant = +0 |  |  |
| D5 | 1 2 3 / 2 4 6 / 7 8 9 | Determinant = +0 |  |  |
| D6 | 2 3 4 / 0 5 6 / 0 0 7 | Determinant = +70 |  |  |
| D7 | -1 0 0 / 0 -2 0 / 0 0 -3 | Determinant = -6 |  |  |
| D8 | 100 200 300 / 400 500 600 / 700 800 1000 | Determinant = -3000000 |  |  |
| D9 | 2147483647 0 0 / 0 2147483647 0 / 0 0 1 | Overflow message (result exceeds 32-bit) |  |  |
| D10 | 0 0 1 / 0 1 0 / 1 0 0 | Determinant = -1 |  |  |

## B. Inverse Test Cases

| Test No. | Matrix as entered | Expected output | Actual output | Pass/Fail |
|---|---|---|---|---|
| I1 | 1 0 0 / 0 1 0 / 0 0 1 | det=+1; A^-1 = 1 0 0 / 0 1 0 / 0 0 1 |  |  |
| I2 | 2 0 0 / 0 4 0 / 0 0 5 | det=+40; A^-1 = 1/2 0 0 / 0 1/4 0 / 0 0 1/5 |  |  |
| I3 | 1 2 3 / 0 1 4 / 5 6 0 | det=+1; A^-1 = -24 18 5 / 20 -15 -4 / -5 4 1 |  |  |
| I4 | 2 -1 0 / -1 2 -1 / 0 -1 2 | det=+4; A^-1 = 3/4 1/2 1/4 / 1/2 1 1/2 / 1/4 1/2 3/4 |  |  |
| I5 | 1 2 3 / 0 0 0 / 4 5 6 | No inverse exists (matrix is singular) |  |  |
| I6 | 1 2 3 / 2 4 6 / 7 8 9 | No inverse exists (matrix is singular) |  |  |
| I7 | 0 1 0 / 1 0 0 / 0 0 1 | det=-1; A^-1 = 0 1 0 / 1 0 0 / 0 0 1 |  |  |
| I8 | -2 1 3 / 4 -5 6 / 7 8 -9 | det=+285; A^-1 = -1/95 11/95 7/95 / 26/95 -1/95 8/95 / 67/285 23/285 2/95 |  |  |
| I9 | 100 200 300 / 400 500 600 / 700 800 1000 | det=-3000000; A^-1 = -1/150 -1/75 1/100 / -1/150 11/300 -1/50 / 1/100 -1/50 1/100 |  |  |
| I10 | 3 0 2 / 2 0 -2 / 0 1 1 | det=+10; A^-1 = 1/5 1/5 0 / -1/5 3/10 1 / 1/5 -3/10 0 |  |  |

## C. Input Validation Checks (extra)

| Input typed | Expected |
|---|---|
| abc | Error, value re-requested |
| 12x | Error, value re-requested |
| (empty) | Error, value re-requested |
| 2147483648 | Error (out of 32-bit range) |
| -2147483648 | Accepted |
| +5 | Accepted as 5 |

## D. Team Roles & Contribution

| Member name | Assigned modules | Specific tasks | % contribution | Signature |
|---|---|---|---|---|
| | ReadMatrix, ValidateAndParse | Input, string to integer, validation | | |
| | Det2x2, Det3x3 | Cofactor expansion, overflow check | | |
| | CofactorMatrix, Adjugate, GCD, PrintFraction | Inverse logic, fraction reduction | | |
| | DisplayMatrix, ShowMenu, main, testing | Menu, display, 20 test cases, report | | |

Total contribution must add up to 100%. Every member signs.
