function Q = rt_curve_flow(P, E0, n)
% Runoff of the curve of Turc and Mezentsev, Q = P - P E0/(P^n + E0^n)^(1/n), written so that no power overflows.
s = min(P, E0);  r = s ./ max(P, E0);  Q = P - s ./ (1 + r .^ n) .^ (1 ./ n);
end
