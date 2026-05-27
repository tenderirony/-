function g = gini_coefficient(x)
%GINI_COEFFICIENT Compute Gini coefficient for a nonnegative vector.

x = x(:);
x = x(~isnan(x));
x = max(x, 0);

if isempty(x) || sum(x) <= eps
    g = 0;
    return;
end

x = sort(x);
n = numel(x);
g = (2 * (1:n) * x) / (n * sum(x)) - (n + 1) / n;
end
