% validation_table.m
% Compares computed results with closed-form solutions and prints a table
% that can be pasted straight into the README.

E = 200e6; I = 8.503e-5; EI = E*I;   % kN/m^2, m^4
L = 6;

names = {'UDL only', 'Central point load', 'Off-centre point load'};
P = [0 20 20];
a = [0 3 2];
w = [10 0 0];

% Exact solutions
bs = min(a(3), L - a(3));            % shorter segment for the off-centre formula
Mexact = [w(1)*L^2/8, P(2)*L/4, P(3)*a(3)*(L - a(3))/L];                  % kNm
yexact = [5*w(1)*L^4/(384*EI), ...
          P(2)*L^3/(48*EI), ...
          P(3)*bs*(L^2 - bs^2)^1.5/(9*sqrt(3)*L*EI)] * 1000;              % mm

fprintf('| Case | Quantity | Exact | Computed | Error (%%) |\n');
fprintf('|---|---|---|---|---|\n');
for k = 1:3
    [RA, ~] = beamReactions(L, P(k), a(k), w(k));
    [x, ~, M] = beamDiagrams(L, P(k), a(k), w(k), RA);
    y = beamDeflection(x, M, E, I);
    Mc = max(abs(M));
    yc = max(abs(y))*1000;
    fprintf('| %s | Max moment (kNm) | %.3f | %.3f | %.4f |\n', ...
            names{k}, Mexact(k), Mc, abs(Mc - Mexact(k))/Mexact(k)*100);
    fprintf('| %s | Max deflection (mm) | %.3f | %.3f | %.4f |\n', ...
            names{k}, yexact(k), yc, abs(yc - yexact(k))/yexact(k)*100);
end
