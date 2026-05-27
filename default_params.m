function params = default_params()
%DEFAULT_PARAMS Central parameter block for the whole simulation.

params.N = 1200;
params.T = 240;
params.num_classes = 3;
params.time_step_label = '模型期';
params.max_visual_agents = 180;
params.make_person_plots = true;
params.animate_person_wealth = true;
params.pause_animation = false;
params.make_wealth_flow_video = true;
params.max_video_agents = 180;
params.max_flow_arrows = 80;
params.wealth_flow_video_fps = 12;
params.wealth_flow_video_file = 'wealth_flow_video.mp4';

% Marxian class and department structure.
params.capitalist_share = 0.08;
params.pet_bourgeois_share = 0.17;
params.proletariat_share = 0.75;
params.department1_share = 0.45;
params.initial_means_of_production = 24.0;
params.initial_worker_means = 0.15;
params.constant_capital_rate = 0.42;
params.variable_capital_rate = 0.36;
params.surplus_value_rate = 0.85;
params.self_employed_surplus_rate = 0.24;
params.wage_floor = 0.42;
params.reserve_army_pressure = 0.26;
params.accumulation_rate = 0.42;
params.capital_depreciation = 0.018;
params.department1_productivity = 1.08;
params.department2_productivity = 0.95;
params.department_balance_sensitivity = 0.20;
params.worker_bargaining_weight = 0.16;

% Initial human heterogeneity.
params.init_wealth_mean = 10.0;
params.init_wealth_sigma = 0.75;
params.base_skill_mean = 0.0;
params.base_skill_sigma = 0.45;
params.cognitive_noise_min = 0.03;
params.cognitive_noise_max = 0.35;
params.effort_min = 0.25;
params.effort_max = 0.95;
params.luck_sigma = 0.16;

% Preferences and psychological dynamics.
params.consumption_propensity = 0.58;
params.precautionary_saving = 0.10;
params.sentiment_persistence = 0.72;
params.sentiment_income_weight = 0.13;
params.sentiment_media_weight = 0.18;
params.sentiment_peer_weight = 0.16;
params.sentiment_policy_weight = 0.08;
params.sentiment_noise = 0.08;
params.aspiration_growth = 0.003;

% Learning and human capital.
params.learning_base = 0.010;
params.learning_effort_weight = 0.025;
params.learning_sentiment_weight = 0.012;
params.learning_cost = 0.10;
params.skill_depreciation = 0.001;

% Production and labor market.
params.base_wage = 1.2;
params.productivity_scale = 1.0;
params.demand_to_jobs = 0.42;
params.job_matching_noise = 0.25;
params.unemployment_benefit = 0.35;

% Social network.
params.avg_degree = 10;
params.homophily = 0.72;
params.cross_class_links = 2;

% Media and public opinion.
params.media_persistence = 0.78;
params.media_gdp_weight = 0.18;
params.media_unemployment_weight = -0.24;
params.media_policy_weight = 0.10;
params.media_shock_sigma = 0.12;
params.media_sensationalism = 0.35;

% Policy.
params.tax_progressivity = 0.18;
params.base_tax_rate = 0.08;
params.transfer_share = 0.86;
params.stimulus_unemployment_threshold = 0.12;
params.stimulus_intensity = 0.22;
params.education_subsidy = 0.04;

% Scenario shocks. Try changing these values.
params.policy_shock_time = 80;
params.media_shock_time = 120;
params.media_shock_size = -0.9;
params.technology_shock_time = 160;
params.technology_shock_size = 0.18;
end
