function y = clamp(x, lo, hi)
%CLAMP Bound values elementwise.

y = min(max(x, lo), hi);
end
