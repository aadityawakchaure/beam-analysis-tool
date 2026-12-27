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

The beam is simply supported (pin at A, roller at B) with span L, a point load P
at distance a from A, and a uniformly distributed load w over the full span.
Sagging moment is positive and downward deflection is negative.

**1. Reactions** (equilibrium, moments about each support):

    R_A = P(L − a)/L + wL/2
    R_B = P·a/L + wL/2

The code checks that R_A + R_B = P + wL.

**2. Shear force and bending moment** (cutting the beam at x and taking the left side):

    x < a:   V = R_A − w·x            M = R_A·x − w·x²/2
    x ≥ a:   V = R_A − P − w·x        M = R_A·x − P(x − a) − w·x²/2

These are evaluated at once over a vector of points along the beam, using a
logical mask for the x ≥ a region instead of a loop.

**3. Deflection** (Euler-Bernoulli beam theory):

    EI · d²y/dx² = M(x)

M/EI is integrated twice with `cumtrapz` (cumulative trapezoidal integration).
The integration constants come from the boundary conditions y(0) = 0 and
y(L) = 0, which fix the deflected shape.

**4. Design checks:**

    Max bending stress = M_max / Z   (compared with the allowable stress)
    Max deflection                   (compared with L / 360)

**Assumptions:** constant EI, linear elastic material, small deflections, and
no shear deformation. The stress and deflection limits are simplified checks
and not a full code-compliant design.


## Testing
`run_tests.m` compares the tool against closed-form solutions and stops with an
error if any result is off by more than 1%.

| Case | Quantity | Exact | Computed | Error |
|---|---|---|---|---|
| UDL only (L=6, w=10) | Max deflection | 9.923 mm | 9.923 mm | 0.0003% |
| Central load (L=6, P=20) | Max deflection | 5.292 mm | 5.292 mm | 0.0004% |

## Validation

Results were compared against closed-form solutions for three load cases
(L = 6 m, E = 200 GPa, I = 8.503×10⁻⁵ m⁴). The remaining error comes from
sampling the beam at discrete points.

| Case | Quantity | Exact | Computed | Error (%) |
|---|---|---|---|---|
| UDL only | Max moment (kNm) | 45.000 | 45.000 | 0.0001 |
| UDL only | Max deflection (mm) | 9.923 | 9.923 | 0.0003 |
| Central point load | Max moment (kNm) | 30.000 | 29.970 | 0.1001 |
| Central point load | Max deflection (mm) | 5.292 | 5.292 | 0.0004 |
| Off-centre point load | Max moment (kNm) | 26.667 | 26.667 | 0.0000 |
| Off-centre point load | Max deflection (mm) | 4.552 | 4.552 | 0.0001 |

The deflection results agree with the analytical formulas to within 0.001%.
Peak moments agree to within about 0.1%, limited by the spacing of the points.

## Example scenarios

Each scenario uses E = 200 GPa and the same checks as the main tool (deflection ≤ L/360, stress ≤ 165 MPa). The default section is I = 8.503×10⁻⁵ m⁴, Z = 5.61×10⁻⁴ m³; the undersized section is I = 2.34×10⁻⁵ m⁴, Z = 2.35×10⁻⁴ m³.

| Scenario | Inputs (L, P, a, w) | R_A / R_B (kN) | M_max (kNm) | Deflection (mm) | Stress (MPa) | Deflection check | Stress check |
|---|---|---|---|---|---|---|---|
| Default (combined) | 6, 20, 2, 10 | 43.33 / 36.67 | 67.22 | 14.45 (limit 16.67) | 119.8 | PASS | PASS |
| Load at support A | 6, 20, 0, 10 | 50.00 / 30.00 | 45.00 | 9.92 (limit 16.67) | 80.2 | PASS | PASS |
| Load at support B | 6, 20, 6, 10 | 30.00 / 50.00 | 45.00 | 9.92 (limit 16.67) | 80.2 | PASS | PASS |
| Undersized section | 6, 20, 2, 10 | 43.33 / 36.67 | 67.22 | 52.49 (limit 16.67) | 286.1 | FAIL | FAIL |
| Long span | 12, 20, 4, 10 | 73.33 / 66.67 | 222.22 | 194.90 (limit 33.33) | 396.1 | FAIL | FAIL |
| Deflection governs | 10, 0, 0, 5 | 25.00 / 25.00 | 62.50 | 38.28 (limit 27.78) | 111.4 | FAIL | PASS |

## Example output
![Default case](results/beam_diagrams.png)
Default case: L = 6 m, P = 20 kN at 2 m, w = 10 kN/m. R_A = 43.33 kN, R_B = 36.67 kN, M_max = 67.22 kNm, max deflection 14.4 mm, stress 119.8 MPa. Both checks pass.

## Assumptions and limitations
- Simply supported beam, constant EI, linear elastic, small deflections
- Allowable stress (165 MPa) and L/360 are simplified checks, not a
  code-compliant design (no shear, buckling or load factors)

## Files

| File | Purpose |
|---|---|
| `main_beam.m` | Main script: takes inputs (with defaults), runs the analysis, prints results and saves plots |
| `getInput.m` | Helper that prompts for a number and returns a default if Enter is pressed |
| `beamReactions.m` | Calculates the support reactions R_A and R_B |
| `beamDiagrams.m` | Calculates shear force and bending moment along the beam |
| `beamDeflection.m` | Calculates slope and deflection by numerical double integration |
| `run_tests.m` | Automated tests comparing results to closed-form solutions |
| `validation_table.m` | Prints the expected vs computed table used in the Validation section |
| `results/` | Example output figures |
