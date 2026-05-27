function history = initialize_history(params)
%INITIALIZE_HISTORY Allocate macro and person-level history arrays.

fields = {'gdp', 'unemployment', 'avg_income', 'avg_wealth', 'consumption', ...
    'avg_sentiment', 'avg_expectation', 'avg_skill', 'gini_wealth', ...
    'gini_income', 'media_tone', 'policy_stimulus', 'education_subsidy', ...
    'total_constant_capital', 'total_variable_capital', 'total_surplus_value', ...
    'avg_exploitation_rate', 'total_means_of_production', ...
    'capitalist_wealth_share', 'department1_output', 'department2_output', ...
    'department_imbalance'};

for i = 1:numel(fields)
    history.(fields{i}) = zeros(params.T, 1);
end

history.person_wealth = zeros(params.T, params.N);
history.person_means_of_production = zeros(params.T, params.N);
history.person_constant_capital = zeros(params.T, params.N);
history.person_variable_capital = zeros(params.T, params.N);
history.person_surplus_value = zeros(params.T, params.N);
history.person_exploitation_rate = zeros(params.T, params.N);
history.person_gross_income = zeros(params.T, params.N);
history.person_tax = zeros(params.T, params.N);
history.person_transfer = zeros(params.T, params.N);
history.person_income = zeros(params.T, params.N);
history.person_consumption = zeros(params.T, params.N);
history.person_net_wealth_change = zeros(params.T, params.N);
history.person_net_capital_change = zeros(params.T, params.N);
history.person_employed = false(params.T, params.N);
history.flows = cell(params.T, 1);
end
