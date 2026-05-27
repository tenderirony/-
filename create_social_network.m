function network = create_social_network(params, agents)
%CREATE_SOCIAL_NETWORK Weighted undirected network with class homophily.

N = params.N;
k = params.avg_degree;
rows = [];
cols = [];
weights = [];

for i = 1:N
    same = find(agents.social_class == agents.social_class(i));
    same(same == i) = [];
    other = find(agents.social_class ~= agents.social_class(i));

    same_count = max(1, round(k * params.homophily));
    other_count = max(1, params.cross_class_links);

    same_pick = sample_without_replacement(same, min(same_count, numel(same)));
    other_pick = sample_without_replacement(other, min(other_count, numel(other)));
    nbrs = [same_pick; other_pick];

    rows = [rows; repmat(i, numel(nbrs), 1)]; %#ok<AGROW>
    cols = [cols; nbrs]; %#ok<AGROW>
    weights = [weights; 0.5 + rand(numel(nbrs), 1)]; %#ok<AGROW>
end

A = sparse(rows, cols, weights, N, N);
A = max(A, A');
A = A ./ max(sum(A, 2), 1);

network.A = A;
network.degree = full(sum(A > 0, 2));
end
