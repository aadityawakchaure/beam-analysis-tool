function [RA, RB] = beamReactions(L, P, a, w)
    RA = P*(L - a)/L + w*L/2;
    RB = P*a/L + w*L/2;
end