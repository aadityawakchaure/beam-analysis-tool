% Runs several beam scenarios and prints a README-ready table with pass/fail.

E = 200e6;                 % kN/m^2
sigmaAllow = 165e3;        % kN/m^2 (165 MPa)
deflRatio = 360;           % deflection limit = L/360

names = {'Default (combined)', 'Load at support A', 'Load at support B', ...
         'Undersized section', 'Long span', 'Deflection governs'};

%       L    P   a   w    I          Z
S = [   6   20   2  10   8.503e-5   5.61e-4;
        6   20   0  10   8.503e-5   5.61e-4;
        6   20   6  10   8.503e-5   5.61e-4;
        6   20   2  10   2.34e-5    2.35e-4;
       12   20   4  10   8.503e-5   5.61e-4;
       10    0   0   5   8.503e-5   5.61e-4];

fprintf('| Scenario | Inputs (L, P, a, w) | R_A / R_B (kN) | M_max (kNm) | Deflection (mm) | Stress (MPa) | Deflection check | Stress check |\n');
fprintf('|---|---|---|---|---|---|---|---|\n');

for k = 1:size(S, 1)
    L = S(k,1); P = S(k,2); a = S(k,3); w = S(k,4); I = S(k,5); Z = S(k,6);

    [RA, RB] = beamReactions(L, P, a, w);
    [x, ~, M] = beamDiagrams(L, P, a, w, RA);
    y = beamDeflection(x, M, E, I);

    Mmax   = max(abs(M));               % kNm
    ymax   = max(abs(y))*1000;          % mm
    limit  = L/deflRatio*1000;          % mm
    stress = Mmax/Z/1e3;                % MPa

    deflStatus = 'PASS';  if ymax > limit,             deflStatus = 'FAIL'; end
    stressStatus = 'PASS'; if stress > sigmaAllow/1e3, stressStatus = 'FAIL'; end

    fprintf('| %s | %g, %g, %g, %g | %.2f / %.2f | %.2f | %.2f (limit %.2f) | %.1f | %s | %s |\n', ...
            names{k}, L, P, a, w, RA, RB, Mmax, ymax, limit, stress, ...
            deflStatus, stressStatus);
end
