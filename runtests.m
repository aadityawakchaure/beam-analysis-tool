% run_tests.m  -- checks results against hand calculations
E = 200e6; I = 8.503e-5; tol = 0.01;   % 1% tolerance

% Case 1: UDL only, L = 6, w = 10
[RA, RB] = beamReactions(6, 0, 0, 10);
assert(abs(RA - 30) < 1e-9 && abs(RB - 30) < 1e-9, 'Case 1 reactions');
[x, V, M] = beamDiagrams(6, 0, 0, 10, RA);
assert(abs(max(M) - 45)/45 < tol, 'Case 1 max moment');
y = beamDeflection(x, M, E, I);
yExact = 5*10*6^4/(384*E*I);
assert(abs(max(abs(y)) - yExact)/yExact < tol, 'Case 1 deflection');
errM = abs(max(M) - 45)/45*100;  
errY = abs(max(abs(y)) - yExact)/yExact*100;    % case 1 deflection error, %
fprintf('Case 1: moment error = %.4f %%, deflection error = %.4f %%\n', errM, errY);

% Case 2: central point load, L = 6, P = 20, a = 3
[RA, RB] = beamReactions(6, 20, 3, 0);
[x, V, M] = beamDiagrams(6, 20, 3, 0, RA);
assert(abs(max(M) - 30)/30 < tol, 'Case 2 max moment');
y = beamDeflection(x, M, E, I);
yExact = 20*6^3/(48*E*I);
assert(abs(max(abs(y)) - yExact)/yExact < tol, 'Case 2 deflection');
errM2 = abs(max(M) - 30)/30*100;                 % case 2 moment error, %
errY2 = abs(max(abs(y)) - yExact)/yExact*100;    % case 2 deflection error, %
fprintf('Case 2: moment error = %.4f %%, deflection error = %.4f %%\n', errM2, errY2);

disp('All tests passed');