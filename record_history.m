function history = record_history(history, macro, media, policy, agents, flows, t)
%RECORD_HISTORY Save one period of macro, media, and policy variables.

history.gdp(t) = macro.gdp;
history.unemployment(t) = macro.unemployment;
history.avg_income(t) = macro.avg_income;
history.avg_wealth(t) = macro.avg_wealth;
history.consumption(t) = macro.consumption;
history.avg_sentiment(t) = macro.avg_sentiment;
history.avg_expectation(t) = macro.avg_expectation;
history.avg_skill(t) = macro.avg_skill;
history.gini_wealth(t) = macro.gini_wealth;
history.gini_income(t) = macro.gini_income;
history.media_tone(t) = media.tone;
history.policy_stimulus(t) = policy.stimulus;
history.education_subsidy(t) = policy.education_subsidy;
history.total_constant_capital(t) = macro.total_constant_capital;
history.total_variable_capital(t) = macro.total_variable_capital;
history.total_surplus_value(t) = macro.total_surplus_value;
history.avg_exploitation_rate(t) = macro.avg_exploitation_rate;
history.total_means_of_production(t) = macro.total_means_of_production;
history.capitalist_wealth_share(t) = macro.capitalist_wealth_share;
history.department1_output(t) = macro.department1_output;
history.department2_output(t) = macro.department2_output;
history.department_imbalance(t) = macro.department_imbalance;

history.person_wealth(t, :) = agents.wealth';
history.person_means_of_production(t, :) = agents.means_of_production';
history.person_constant_capital(t, :) = agents.constant_capital';
history.person_variable_capital(t, :) = agents.variable_capital';
history.person_surplus_value(t, :) = agents.surplus_value';
history.person_exploitation_rate(t, :) = agents.exploitation_rate';
history.person_gross_income(t, :) = agents.gross_income';
history.person_tax(t, :) = agents.tax';
history.person_transfer(t, :) = agents.transfer';
history.person_income(t, :) = agents.income';
history.person_consumption(t, :) = agents.consumption';
history.person_net_wealth_change(t, :) = agents.net_wealth_change';
history.person_net_capital_change(t, :) = agents.net_capital_change';
history.person_employed(t, :) = agents.employed';
history.flows{t} = flows;
end
