# beam-analysis-tool

# Beam Analysis Tool (MATLAB)

Computes shear force, bending moment and deflection for a simply supported beam
under a point load and a UDL, with simple stress and deflection checks.

## Features
- Shear force and bending moment diagrams
- Deflection by numerical double integration of M/EI (cumtrapz)
- Design checks: deflection limit (L/360) and bending stress limit
- Automated tests against analytical solutions

## How to run
1. Open MATLAB and set the current folder to this repository.
2. Run `main_beam.m` and enter the inputs (units: kN, m, kN/m², m⁴).
3. Run `run_tests.m` to check the code against hand calculations.

## Method
(2-3 lines: equilibrium for reactions, V and M by sections, EI·y'' = M,
boundary conditions y(0) = y(L) = 0.)

## Testing
`run_tests.m` compares the tool against closed-form solutions and stops with an
error if any result is off by more than 1%.

| Case | Quantity | Exact | Computed | Error |
|---|---|---|---|---|
| UDL only (L=6, w=10) | Max deflection | 9.923 mm | 9.923 mm | 0.0003% |
| Central load (L=6, P=20) | Max deflection | 5.292 mm | 5.292 mm | 0.0004% |

## Validation
(Table of cases 1-3 with expected vs. computed values and % error.)

## Example output
![Default case](results/beam_diagrams.png)

## Assumptions and limitations
- Simply supported beam, constant EI, linear elastic, small deflections
- Allowable stress (165 MPa) and L/360 are simplified checks, not a
  code-compliant design (no shear, buckling or load factors)

## Files
(List of .m files and what each does.)
