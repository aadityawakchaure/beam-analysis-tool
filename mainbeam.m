clear; clc; close all;
% ---- Default values (edit them here, in one place) ----
L = 6;                  % span (m)
P = 20;                 % point load (kN)
a = 2;                  % position of point load from support A (m)
w = 10;                 % UDL (kN/m)
E = 200e6;              % Young's modulus (kN/m^2), 200 GPa steel
I = 8.503e-5;           % second moment of area (m^4), UB 305x165x40
Z = 5.61e-4;            % elastic section modulus (m^3)
sigmaAllow = 165e3;     % allowable bending stress (kN/m^2), 165 MPa
deflRatio = 360;        % deflection limit = L / deflRatio

% ---- Ask whether to change them ----
answer = strtrim(input('Change any inputs? (y/n) [n]: ', 's'));
if strcmpi(answer, 'y')
    disp('Press Enter to keep the value shown in brackets.');
    L = getInput('Span L (m)', L);
    P = getInput('Point load P (kN)', P);
    a = getInput('Position of P from support A (m)', min(a, L));
    w = getInput('UDL w (kN/m)', w);
    E = getInput('Young''s modulus E (kN/m^2)', E);
    I = getInput('Second moment of area I (m^4)', I);
    Z = getInput('Elastic section modulus Z (m^3)', Z);
    sigmaAllow = getInput('Allowable bending stress (kN/m^2)', sigmaAllow);
    deflRatio = getInput('Deflection limit ratio (limit = L / ratio)', deflRatio);
end
deflLimit = L/deflRatio;

% ---- Input checks ----
assert(L > 0, 'Length must be positive/greater than 0');
assert(E > 0, "Young's Modulus must be positive/greater than 0");
assert(I > 0, 'Second moment of area must be positive/greater than 0');
assert(Z > 0, 'Elastic section modulus must be positive/greater than 0');
assert(P >= 0, 'Point load value must be greater than/equal to 0');
assert(w >= 0, 'Uniformly distributed load value must be greater than/equal to 0');
assert(a >= 0 && a <= L, 'Load position a must be between 0 and L');
if I > 1
    warning('I looks too large. Did you enter m^4?'); 
end
% ---- Calculations ----
[RA, RB] = beamReactions(L, P, a, w);
assert(abs((RA + RB) - (P + w*L)) < 1e-9, 'Equilibrium check failed');
[x, V, M] = beamDiagrams(L, P, a, w, RA);
[y, theta] = beamDeflection(x, M, E, I); 

[Vmax, iV] = max(abs(V));
[Mmax, iM] = max(abs(M));
[ymax, iy] = max(abs(y));                
sigmaMax = Mmax/Z;         

% ---- Design check ----
if ymax <= deflLimit, deflStatus = 'PASS'; else, deflStatus = 'FAIL'; end
if sigmaMax <= sigmaAllow, stressStatus = 'PASS'; else, stressStatus = 'FAIL'; end

% ---- Output ----
fprintf('RA = %.2f kN, RB = %.2f kN\n', RA, RB);
fprintf('Max |V| = %.2f kN at x = %.2f m\n', Vmax, x(iV));
fprintf('Max |M| = %.2f kNm at x = %.2f m\n', Mmax, x(iM));
fprintf('Max deflection = %.2f mm at x = %.2f m (limit %.2f mm): %s\n', ...
    ymax*1000, x(iy), deflLimit*1000, deflStatus);
fprintf('Max bending stress = %.1f MPa (allowable %.0f MPa): %s\n', ...
    sigmaMax/1e3, sigmaAllow/1e3, stressStatus);

% ---- Plots ----
fig = figure('Position', [100 100 700 800]);    % NEW: create the figure explicitly

subplot(3,1,1);
area(x, V, 'FaceAlpha', 0.3); grid on;
xlabel('x (m)'); ylabel('V (kN)'); title('Shear force diagram');

subplot(3,1,2);
area(x, M, 'FaceAlpha', 0.3); grid on;
set(gca, 'YDir', 'reverse');
xlabel('x (m)'); ylabel('M (kNm)'); title('Bending moment diagram');

subplot(3,1,3);
plot(x, y*1000, 'LineWidth', 1.5); grid on;
xlabel('x (m)'); ylabel('Deflection (mm)'); title('Deflected shape (negative = downward)');

drawnow;
if ~exist('results', 'dir')
    mkdir('results');
end
saveas(fig, 'results/beam_diagrams.png');