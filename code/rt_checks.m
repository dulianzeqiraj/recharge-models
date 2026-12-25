function C = rt_checks(T, nb)
% The main test and its checks on one table (half-degree cells or single places).
% "planned" is false for the checks that were added after the first results were seen.
if nargin < 2, nb = 2000; end
w = {'WTF'};  c = {'CMB'};  C = [];
isplace = isfield(T, 'nraw');
C = add(C, 'main fit', true, rt_contrast(T, w, c, struct('nb', 2 * nb)));
C = add(C, 'depth to water averaged over the cell', true, rt_contrast(T, w, c, struct('nb', nb, 'depth', 'cell')));
C = add(C, 'recharge divided by precipitation', true, rt_contrast(T, w, c, struct('nb', nb, 'ratio', true)));
C = add(C, 'offset 0.1 mm/yr', true, rt_contrast(T, w, c, struct('nb', nb, 'offset', 0.1)));
C = add(C, 'offset 5 mm/yr', true, rt_contrast(T, w, c, struct('nb', nb, 'offset', 5)));
C = add(C, 'no limit on P/PET', true, rt_contrast(T, w, c, struct('nb', nb, 'support', false)));
C = add(C, 'blocks of 10 degrees', true, rt_contrast(T, w, c, struct('nb', nb, 'deg', 10)));
if isplace
  U = T;  U.use = T.use & ~strcmp(T.set, 'MacDonald');
  C = add(C, 'without the African list', true, rt_contrast(U, w, c, struct('nb', nb)));
  U = T;  U.use = true(size(T.use));
  C = add(C, 'recharge above precipitation kept', false, rt_contrast(U, w, c, struct('nb', nb)));
else
  C = add(C, 'without Africa', true, rt_contrast(T, w, c, struct('nb', nb, 'skip', 'Africa')));
end
U = T;  U.use = T.use & T.wtd <= 50;
C = add(C, 'depth to water at most 50 m', false, rt_contrast(U, w, c, struct('nb', nb)));
U = T;  U.use = T.use & T.wtd <= 30;
C = add(C, 'depth to water at most 30 m', false, rt_contrast(U, w, c, struct('nb', nb)));
S = rt_contrast(T, w, c, struct('nb', nb, 'step', 8));
C = add(C, 'water within 8 m against deeper water', false, S);
for k = 1:10
  C = add(C, sprintf('fold %d', k), true, rt_contrast(T, w, c, struct('nb', nb / 2, 'fold', k)));
end
for i = 1:numel(C)
  fprintf('%-38s n %2d/%2d (within 8 m %d/%d)  F %.2f [%.2f %.2f]  level %.2f [%.2f %.2f]\n', C(i).name, C(i).n1, C(i).n2, C(i).near, C(i).F, C(i).Fci, C(i).level, C(i).levelci);
end
end

function C = add(C, name, planned, S)
r = struct('name', name, 'planned', planned, 'n1', S.n1, 'n2', S.n2, 'blocks', S.blocks, 'F', S.F, 'Fci', S.Fci, ...
  'F1', S.F1, 'F1ci', S.F1ci, 'F2', S.F2, 'F2ci', S.F2ci, 'level', S.level, 'levelci', S.levelci, 'se', S.sd, ...
  'near', S.near, 'scatter', S.scatter, 'aridity', S.ai, 'depth', S.depth, 'prob', S.prob);
if isempty(C), C = r; else, C(end + 1) = r; end
end
