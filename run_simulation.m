function [history, agents, network, person_data] = run_simulation(params)
%RUN_SIMULATION Execute the agent-based model without plotting.

agents = initialize_agents(params);
network = create_social_network(params, agents);
history = initialize_history(params);

for t = 1:params.T
    [agents, macro, media, policy, flows] = step_economy(agents, network, params, t);
    history = record_history(history, macro, media, policy, agents, flows, t);
end

person_data = agents_to_table(agents);
end
