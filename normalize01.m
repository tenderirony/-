function y = normalize01(x)
%NORMALIZE01 Scale vector to [0, 1].

xmin = min(x);
xmax = max(x);
if xmax - xmin <= eps
    y = zeros(size(x));
else
    y = (x - xmin) ./ (xmax - xmin);
end
end
