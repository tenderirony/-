function policy = policy_rule(unemployment, gdp, params, t)
%POLICY_RULE Simple fiscal policy reacting to unemployment.

stimulus_switch = unemployment > params.stimulus_unemployment_threshold;
stimulus = stimulus_switch * params.stimulus_intensity * gdp;

if t >= params.policy_shock_time
    education_subsidy = params.education_subsidy * 1.8;
    confidence_effect = 0.12;
else
    education_subsidy = params.education_subsidy;
    confidence_effect = 0.03;
end

policy.stimulus = stimulus;
policy.education_subsidy = education_subsidy;
policy.confidence_effect = confidence_effect;
policy.transfer_per_person = params.transfer_share * stimulus / params.N;
policy.active_stimulus = stimulus_switch;
end
