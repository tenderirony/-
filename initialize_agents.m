function agents = initialize_agents(params)
%INITIALIZE_AGENTS Create heterogeneous people with resources and traits.

N = params.N;

wealth = exp(log(params.init_wealth_mean) + params.init_wealth_sigma .* randn(N, 1));
base_skill = exp(params.base_skill_mean + params.base_skill_sigma .* randn(N, 1));
origin_resource = normalize01(wealth + 2 .* base_skill + randn(N, 1));

class_edges = quantile(origin_resource, linspace(0, 1, params.num_classes + 1));
social_class = discretize(origin_resource, class_edges);
social_class(isnan(social_class)) = params.num_classes;

agents.id = (1:N)';
agents.wealth = wealth;
agents.skill = base_skill;
agents.origin_resource = origin_resource;

class_draw = rand(N, 1);
capitalist_cutoff = params.capitalist_share;
petty_cutoff = params.capitalist_share + params.pet_bourgeois_share;
class_position = 3 .* ones(N, 1);
class_position(class_draw <= petty_cutoff) = 2;
class_position(class_draw <= capitalist_cutoff) = 1;

department = 2 .* ones(N, 1);
department(rand(N, 1) <= params.department1_share) = 1;

means_of_production = params.initial_worker_means .* rand(N, 1);
capitalist = class_position == 1;
petty_bourgeois = class_position == 2;
means_of_production(capitalist) = params.initial_means_of_production .* ...
    exp(0.45 .* randn(sum(capitalist), 1));
means_of_production(petty_bourgeois) = 0.18 .* params.initial_means_of_production .* ...
    exp(0.35 .* randn(sum(petty_bourgeois), 1));

agents.social_class = social_class;
agents.class_position = class_position;
agents.department = department;
agents.means_of_production = max(0, means_of_production);

agents.cognition = 1 - (params.cognitive_noise_min + ...
    (params.cognitive_noise_max - params.cognitive_noise_min) .* rand(N, 1));
agents.effort_trait = params.effort_min + ...
    (params.effort_max - params.effort_min) .* rand(N, 1);
agents.luck_trait = params.luck_sigma .* randn(N, 1);

agents.sentiment = 0.15 .* randn(N, 1);
agents.future_expectation = 0.10 .* randn(N, 1);
agents.aspiration = 0.8 + 0.8 .* origin_resource + 0.2 .* randn(N, 1);

agents.employed = rand(N, 1) > 0.08;
agents.employer_id = zeros(N, 1);
agents.constant_capital = zeros(N, 1);
agents.variable_capital = zeros(N, 1);
agents.surplus_value = zeros(N, 1);
agents.exploitation_rate = zeros(N, 1);
agents.gross_income = zeros(N, 1);
agents.tax = zeros(N, 1);
agents.transfer = zeros(N, 1);
agents.income = zeros(N, 1);
agents.consumption = zeros(N, 1);
agents.net_wealth_change = zeros(N, 1);
agents.net_capital_change = zeros(N, 1);
agents.learning = zeros(N, 1);
agents.media_exposure = 0.25 + 0.70 .* rand(N, 1);
agents.policy_trust = 0.15 + 0.70 .* rand(N, 1);
end
