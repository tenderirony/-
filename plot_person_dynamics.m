function plot_person_dynamics(history, agents, network, params)
%PLOT_PERSON_DYNAMICS Visualize links and person-level wealth dynamics.

max_nodes = min(params.N, get_param_or_default(params, 'max_visual_agents', 180));
ids = (1:max_nodes)';
wealth_path = history.person_wealth(:, ids);
network_links = (network.A(ids, ids) > 0) | (network.A(ids, ids)' > 0);

figure('Name', '个人社会链接', 'Color', 'w');
G = graph(network_links);
p = plot(G, 'Layout', 'force', 'Iterations', 80);
p.NodeCData = agents.class_position(ids);
p.MarkerSize = 4 + 8 .* normalize01(agents.wealth(ids));
p.EdgeAlpha = 0.12;
p.LineWidth = 0.4;
title(['前 ', num2str(max_nodes), ' 个人的阶级着色社会链接']);
c = colorbar;
c.Label.String = '阶级位置';
c.Ticks = [1 2 3];
c.TickLabels = {'资产阶级', '小资产阶级', '无产阶级'};

figure('Name', '个人财富动态', 'Color', 'w');
t = (1:params.T)';

subplot(2, 1, 1);
sample_count = min(max_nodes, 60);
sample_ids = round(linspace(1, max_nodes, sample_count));
plot(t, wealth_path(:, sample_ids), 'Color', [0.70 0.70 0.70]);
hold on;
plot(t, mean(history.person_wealth, 2), 'k', 'LineWidth', 1.8);
xlabel('时间步');
ylabel('财富');
title('个人财富路径');
grid on;

subplot(2, 1, 2);
wealth_change = history.person_net_wealth_change(:, ids);
imagesc(t, ids, wealth_change');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('每期财富净变化');
colorbar;

figure('Name', '个人财富流动', 'Color', 'w');

subplot(2, 3, 1);
imagesc(t, ids, history.person_gross_income(:, ids)');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('税前收入');
colorbar;

subplot(2, 3, 2);
imagesc(t, ids, history.person_tax(:, ids)');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('缴纳税收');
colorbar;

subplot(2, 3, 3);
imagesc(t, ids, history.person_transfer(:, ids)');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('获得转移支付');
colorbar;

subplot(2, 3, 4);
imagesc(t, ids, history.person_consumption(:, ids)');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('消费支出');
colorbar;

subplot(2, 3, 5);
imagesc(t, ids, history.person_surplus_value(:, ids)');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('占有剩余价值');
colorbar;

subplot(2, 3, 6);
imagesc(t, ids, history.person_means_of_production(:, ids)');
axis xy;
xlabel('时间步');
ylabel('个人编号');
title('占有生产资料');
colorbar;

if get_param_or_default(params, 'animate_person_wealth', false)
    animate_person_wealth(history, agents, network, params, ids);
end
end

function animate_person_wealth(history, agents, network, params, ids)
%ANIMATE_PERSON_WEALTH Play a network animation of person wealth.

network_links = (network.A(ids, ids) > 0) | (network.A(ids, ids)' > 0);
G = graph(network_links);
figure('Name', '个人财富动态动画', 'Color', 'w');
p = plot(G, 'Layout', 'force', 'Iterations', 80);
p.EdgeAlpha = 0.08;
p.LineWidth = 0.35;

wealth_min = min(history.person_wealth(:, ids), [], 'all');
wealth_max = max(history.person_wealth(:, ids), [], 'all');
colormap(parula);
colorbar;

for t = 1:params.T
    current_wealth = history.person_wealth(t, ids)';
    p.NodeCData = current_wealth;
    p.MarkerSize = 4 + 12 .* (current_wealth - wealth_min) ./ max(wealth_max - wealth_min, eps);
    p.NodeColor = 'flat';
    title(['第 ', num2str(t), ' 期个人财富状态']);
    drawnow;

    if t == 1
        p.NodeLabel = cellstr(num2str(ids));
    elseif t > 10
        p.NodeLabel = repmat({''}, numel(ids), 1);
    end

    if get_param_or_default(params, 'pause_animation', false)
        pause(0.03);
    end
end
end

function value = get_param_or_default(params, field_name, default_value)
%GET_PARAM_OR_DEFAULT Read an optional scalar parameter.

if isfield(params, field_name)
    value = params.(field_name);
else
    value = default_value;
end
end
