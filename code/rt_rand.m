function u = rt_rand(m, n)
% Random numbers between 0 and 1 from the Mersenne Twister (Matsumoto and Nishimura, 1998).
%   rt_rand('start', k)   goes to the start of sequence k, k = 0, 1, 2, ...
%   rt_rand(m, n)         the next m x n numbers of the sequence, column by column
% The generator is written out so that every version of MATLAB draws the same blocks and gives the same intervals. The
% numbers of the last sequence are kept, because most programs start the same one many times.
persistent k0 s v i
if ischar(m)
  if isempty(k0) || k0 ~= n, k0 = n;  s = state(n);  v = zeros(0, 1); end
  i = 0;  return
end
if isempty(k0), error('rt_rand: start a sequence first'); end
if i + m * n > numel(v), [w, s] = numbers(s, max(ceil((i + m * n - numel(v)) / 312), 100));  v = [v; w]; end
u = reshape(v(i + 1:i + m * n), m, n);  i = i + m * n;
end

function [u, s] = numbers(s, b)
% The next 312 b numbers after the state s, each from two words of 32 bits.
one = uint32(1);  high = uint32(2 ^ 31);  low = uint32(2 ^ 31 - 1);  a = uint32(2567483615);  w = zeros(624, b, 'uint32');
for j = 1:b
  y = bitor(bitand(s(1:623), high), bitand(s(2:624), low));  y = bitxor(bitshift(y, -1), bitand(y, one) * a);
  s(1:227) = bitxor(s(398:624), y(1:227));  s(228:454) = bitxor(s(1:227), y(228:454));  s(455:623) = bitxor(s(228:396), y(455:623));
  y = bitor(bitand(s(624), high), bitand(s(1), low));  s(624) = bitxor(s(397), bitxor(bitshift(y, -1), bitand(y, one) * a));
  w(:, j) = s;
end
w = bitxor(w, bitshift(w, -11));  w = bitxor(w, bitand(bitshift(w, 7), uint32(2636928640)));
w = bitxor(w, bitand(bitshift(w, 15), uint32(4022730752)));  w = bitxor(w, bitshift(w, -18));
u = (double(bitshift(w(1:2:end), -5)) * 2 ^ 26 + double(bitshift(w(2:2:end), -6))) / 2 ^ 53;  u = u(:);
end

function s = state(k)
% The 624 words at the start of sequence k.
s = zeros(624, 1);  s(1) = 19650218;
for i = 2:624, s(i) = mod(product(1812433253, s(i - 1)) + i - 1, 2 ^ 32); end
i = 2;
for j = 1:1247
  if j <= 624, x = bitxor(s(i), product(1664525, s(i - 1))) + k; else, x = bitxor(s(i), product(1566083941, s(i - 1))) - i + 1; end
  s(i) = mod(x, 2 ^ 32);  i = i + 1;
  if i > 624, s(1) = s(624);  i = 2; end
end
s(1) = 2 ^ 31;  s = uint32(s);
end

function p = product(c, x)
% c (x xor x / 2^30), the last 32 bits; in two parts, so that no digit is lost.
x = bitxor(x, floor(x / 2 ^ 30));  p = mod(mod(c * floor(x / 65536), 65536) * 65536 + c * mod(x, 65536), 2 ^ 32);
end
