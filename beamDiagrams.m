function [x, V, M] = beamDiagrams(L, P, a, w, RA)
% Shear force and bending moment along the beam.
    x = linspace(0, L, 1000);
    afterLoad = (x >= a);                       % logical mask: 1 where x >= a
    V = RA - w*x - P*afterLoad;
    M = RA*x - w*x.^2/2 - P*(x - a).*afterLoad;
end