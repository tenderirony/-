% 马克思政治经济学主体仿真。可在 MATLAB 中直接运行本文件。

clear; clc;

rng(7);

params = default_params();
params.make_plots = true;
agents_initial = initialize_agents(params);
person_data_initial = agents_to_table(agents_initial);
[history, agents, network, person_data] = run_simulation(params); %#ok<ASGLU>

if params.make_plots
    close all;
    plot_results(history, params);
end

if params.make_person_plots
    plot_person_dynamics(history, agents, network, params);
end

if params.make_wealth_flow_video
    render_wealth_flow_video(history, agents, network, params, params.wealth_flow_video_file);
    disp(['财富流向视频已生成：', params.wealth_flow_video_file]);
end

disp('仿真完成。');
disp(['时间迭代长度：', num2str(params.T), ' 个', params.time_step_label, '。']);
disp('前几条个人层面数据：');
disp(person_data(1:min(5, height(person_data)), :));
disp('最终宏观指标：');
macro_summary = table( ...
    {'总价值产出'; '失业率'; '平均收入'; '财富基尼系数'; '剩余价值总量'; ...
     '剩余价值率'; '资产阶级财富占比'; '两大部类失衡'; '平均情绪'; '媒体舆论'}, ...
    [history.gdp(end); history.unemployment(end); history.avg_income(end); ...
     history.gini_wealth(end); history.total_surplus_value(end); ...
     history.avg_exploitation_rate(end); history.capitalist_wealth_share(end); ...
     history.department_imbalance(end); history.avg_sentiment(end); history.media_tone(end)], ...
    'VariableNames', {'指标', '数值'});
disp(macro_summary);
