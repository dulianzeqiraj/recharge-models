function B = rt_index_all(p, G)
% Index by four separations, one row for each river of the table; NaN without daily flow.
B = NaN(numel(G.lon), 4);  D = load(fullfile(p.res, 'index_methods.mat'));  B(D.k, :) = D.B(:, 1:4);
for t = [1 3 4 5], b = rt_flows(t);  B(G.table == t, :) = b(:, 1:4); end
end
