function picked = sample_without_replacement(values, n)
%SAMPLE_WITHOUT_REPLACEMENT Small helper avoiding toolbox-specific randsample.

if n <= 0 || isempty(values)
    picked = [];
    return;
end

order = randperm(numel(values), n);
picked = values(order);
picked = picked(:);
end
