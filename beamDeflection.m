function [y, theta] = beamDeflection(x, M, E, I)
% Deflection and slope by double numerical integration of M/EI.
% Boundary conditions for a simply supported beam: y(0) = 0, y(L) = 0.
EI = E*I;
L = x(end);
theta0 = cumtrapz(x, M)/EI;     % slope before adding constant C1
y0 = cumtrapz(x, theta0);       % deflection before adding C1*x
C1 = -y0(end)/L;                % forces y(L) = 0
theta = theta0 + C1;
y = y0 + C1*x;
end