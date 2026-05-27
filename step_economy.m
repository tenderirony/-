function [agents, macro, media, policy, flows] = step_economy(agents, network, params, t)
%STEP_ECONOMY Advance the economy by one Marxian reproduction period.

persistent last_gdp last_unemployment last_media_tone
if isempty(last_gdp)
    last_gdp = params.N * params.base_wage;
    last_unemployment = mean(~agents.employed);
    last_media_tone = 0;
end

policy = policy_rule(last_unemployment, last_gdp, params, t);
media = media_process(last_gdp, last_unemployment, policy, params, t, last_media_tone);

peer_sentiment = network.A * agents.sentiment;
relative_income_gap = (agents.income - agents.aspiration) ./ (1 + abs(agents.aspiration));

agents.sentiment = params.sentiment_persistence .* agents.sentiment ...
    + params.sentiment_income_weight .* relative_income_gap ...
    + params.sentiment_media_weight .* agents.media_exposure .* media.tone ...
    + params.sentiment_peer_weight .* peer_sentiment ...
    + params.sentiment_policy_weight .* agents.policy_trust .* policy.confidence_effect ...
    + params.sentiment_noise .* randn(params.N, 1);
agents.sentiment = clamp(agents.sentiment, -2, 2);

agents.future_expectation = 0.62 .* agents.future_expectation ...
    + 0.24 .* agents.sentiment ...
    + 0.14 .* media.tone ...
    - 0.35 .* last_unemployment ...
    + 0.08 .* randn(params.N, 1);
agents.future_expectation = clamp(agents.future_expectation, -2, 2);

effort = clamp(agents.effort_trait + 0.16 .* agents.sentiment + ...
    0.10 .* agents.future_expectation + 0.06 .* randn(params.N, 1), 0.05, 1.10);

agents.learning = max(0, params.learning_base ...
    + params.learning_effort_weight .* effort ...
    + params.learning_sentiment_weight .* max(agents.sentiment, -0.5) ...
    + policy.education_subsidy ...
    - params.learning_cost ./ (1 + agents.wealth));
agents.skill = max(0.05, agents.skill .* (1 - params.skill_depreciation) + agents.learning);

N = params.N;
technology = params.productivity_scale;
if t >= params.technology_shock_time
    technology = technology * (1 + params.technology_shock_size);
end

department_productivity = ones(N, 1);
department_productivity(agents.department == 1) = params.department1_productivity;
department_productivity(agents.department == 2) = params.department2_productivity;
reserve_army_gap = last_unemployment - params.stimulus_unemployment_threshold;
department_balance = 1 - params.department_balance_sensitivity .* abs(reserve_army_gap);
potential_productivity = technology .* department_productivity .* agents.skill .* effort ...
    .* max(0.55, department_balance) ...
    .* (1 + agents.luck_trait + params.luck_sigma .* randn(N, 1));
potential_productivity = max(0.05, potential_productivity);

owners = find(agents.class_position <= 2 & agents.means_of_production > 0.05);
workers = find(agents.class_position == 3);

capital_power = agents.means_of_production(owners) .* (1 + 0.10 .* agents.skill(owners));
desired_labor = max(0, round(params.demand_to_jobs .* capital_power ./ ...
    max(mean(capital_power), eps)));
desired_labor(agents.class_position(owners) == 2) = min(desired_labor(agents.class_position(owners) == 2), 2);
total_jobs = min(numel(workers), sum(desired_labor));

worker_score = potential_productivity(workers) + ...
    params.job_matching_noise .* randn(numel(workers), 1) + ...
    0.05 .* agents.origin_resource(workers);
[~, worker_order] = sort(worker_score, 'descend');
employed_workers = workers(worker_order(1:min(total_jobs, numel(worker_order))));

agents.employed = false(N, 1);
agents.employed(employed_workers) = true;
agents.employer_id = zeros(N, 1);

gross_income = zeros(N, 1);
constant_capital = zeros(N, 1);
variable_capital = zeros(N, 1);
surplus_value = zeros(N, 1);
flow_from = [];
flow_to = [];
flow_amount = [];
flow_type = {};

unemployment_rate = 1 - total_jobs ./ max(numel(workers), 1);
if isempty(workers)
    avg_worker_sentiment = 0;
else
    avg_worker_sentiment = mean(agents.sentiment(workers));
end
wage_pressure = 1 - params.reserve_army_pressure .* unemployment_rate + ...
    params.worker_bargaining_weight .* avg_worker_sentiment;
wage_rate = max(params.wage_floor, params.base_wage .* wage_pressure);

remaining_workers = employed_workers;
for owner_idx = 1:numel(owners)
    owner = owners(owner_idx);
    hired_count = min(desired_labor(owner_idx), numel(remaining_workers));
    if hired_count <= 0
        continue;
    end

    hired = remaining_workers(1:hired_count);
    remaining_workers(1:hired_count) = [];
    agents.employer_id(hired) = owner;

    labor_value = sum(wage_rate .* potential_productivity(hired));
    c = params.constant_capital_rate .* agents.means_of_production(owner);
    v = params.variable_capital_rate .* labor_value;
    m = params.surplus_value_rate .* v .* (1 + 0.10 .* agents.skill(owner));

    if agents.class_position(owner) == 2
        own_labor = wage_rate .* potential_productivity(owner);
        m = m + params.self_employed_surplus_rate .* own_labor;
        gross_income(owner) = gross_income(owner) + own_labor;
    end

    constant_capital(owner) = c;
    variable_capital(owner) = v;
    surplus_value(owner) = max(0, m);
    gross_income(owner) = gross_income(owner) + surplus_value(owner);
    hired_wage = max(params.wage_floor, wage_rate .* potential_productivity(hired));
    gross_income(hired) = hired_wage;

    flow_from = [flow_from; repmat(owner, numel(hired), 1); hired(:)]; %#ok<AGROW>
    flow_to = [flow_to; hired(:); repmat(owner, numel(hired), 1)]; %#ok<AGROW>
    flow_amount = [flow_amount; hired_wage(:); repmat(surplus_value(owner) ./ max(numel(hired), 1), numel(hired), 1)]; %#ok<AGROW>
    flow_type = [flow_type; repmat({'wage'}, numel(hired), 1); repmat({'surplus'}, numel(hired), 1)]; %#ok<AGROW>
end

gross_income(workers(~agents.employed(workers))) = params.unemployment_benefit;
petty_without_hired = agents.class_position == 2 & gross_income == 0;
self_labor_value = wage_rate .* potential_productivity(petty_without_hired);
self_surplus = params.self_employed_surplus_rate .* self_labor_value;
constant_capital(petty_without_hired) = params.constant_capital_rate .* ...
    agents.means_of_production(petty_without_hired);
variable_capital(petty_without_hired) = params.variable_capital_rate .* self_labor_value;
surplus_value(petty_without_hired) = self_surplus;
gross_income(petty_without_hired) = self_labor_value + self_surplus;

tax = progressive_tax(gross_income, params);
transfer = policy.transfer_per_person;
wealth_before = agents.wealth;
means_before = agents.means_of_production;

agents.gross_income = gross_income;
agents.constant_capital = constant_capital;
agents.variable_capital = variable_capital;
agents.surplus_value = surplus_value;
agents.exploitation_rate = surplus_value ./ max(variable_capital, eps);
agents.tax = tax;
agents.transfer = transfer .* ones(N, 1);
agents.income = max(0, gross_income - tax + transfer);

desired_consumption = params.consumption_propensity .* agents.income ...
    .* (1 + 0.10 .* agents.sentiment) ...
    - params.precautionary_saving .* max(0, -agents.future_expectation) .* agents.income;
agents.consumption = clamp(desired_consumption, 0.02, agents.wealth + agents.income);
agents.wealth = max(0, agents.wealth + agents.income - agents.consumption);
investment = params.accumulation_rate .* max(0, surplus_value);
agents.means_of_production = max(0, agents.means_of_production .* ...
    (1 - params.capital_depreciation) + investment);
agents.net_wealth_change = agents.wealth - wealth_before;
agents.net_capital_change = agents.means_of_production - means_before;
agents.aspiration = agents.aspiration .* (1 + params.aspiration_growth) ...
    + 0.05 .* agents.income;

macro.gdp = sum(constant_capital + variable_capital + surplus_value);
macro.unemployment = unemployment_rate;
macro.avg_income = mean(agents.income);
macro.avg_wealth = mean(agents.wealth);
macro.consumption = sum(agents.consumption);
macro.avg_sentiment = mean(agents.sentiment);
macro.avg_expectation = mean(agents.future_expectation);
macro.avg_skill = mean(agents.skill);
macro.gini_wealth = gini_coefficient(agents.wealth);
macro.gini_income = gini_coefficient(agents.income);
macro.total_constant_capital = sum(constant_capital);
macro.total_variable_capital = sum(variable_capital);
macro.total_surplus_value = sum(surplus_value);
macro.avg_exploitation_rate = sum(surplus_value) ./ max(sum(variable_capital), eps);
macro.total_means_of_production = sum(agents.means_of_production);
macro.capitalist_wealth_share = sum(agents.wealth(agents.class_position == 1)) ./ ...
    max(sum(agents.wealth), eps);
macro.department1_output = sum(constant_capital(agents.department == 1) + ...
    variable_capital(agents.department == 1) + surplus_value(agents.department == 1));
macro.department2_output = sum(constant_capital(agents.department == 2) + ...
    variable_capital(agents.department == 2) + surplus_value(agents.department == 2));
macro.department_imbalance = (macro.department1_output - macro.department2_output) ./ ...
    max(macro.department1_output + macro.department2_output, eps);

flows.from = flow_from;
flows.to = flow_to;
flows.amount = flow_amount;
flows.type = flow_type;

last_gdp = macro.gdp;
last_unemployment = macro.unemployment;
last_media_tone = media.tone;
end
