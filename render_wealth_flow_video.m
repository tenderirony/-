function render_wealth_flow_video(history, agents, network, params, output_file)
%RENDER_WEALTH_FLOW_VIDEO Render class-colored network with wealth-flow arrows.

if nargin < 5 || isempty(output_file)
    output_file = 'wealth_flow_video.mp4';
end

max_nodes = min(params.N, get_param_or_default(params, 'max_video_agents', 180));
max_arrows = get_param_or_default(params, 'max_flow_arrows', 80);
frame_rate = get_param_or_default(params, 'wealth_flow_video_fps', 12);
ids = (1:max_nodes)';

network_links = (network.A(ids, ids) > 0) | (network.A(ids, ids)' > 0);
G = graph(network_links);

fig = figure('Name', '阶级社会链接与财富流向', 'Color', 'w', ...
    'Position', [100 80 1280 900]);
base_plot = plot(G, 'Layout', 'force', 'Iterations', 120);
x = base_plot.XData(:);
y = base_plot.YData(:);
delete(base_plot);

writer = VideoWriter(output_file, 'MPEG-4');
writer.FrameRate = frame_rate;
open(writer);

wealth_min = min(history.person_wealth(:, ids), [], 'all');
wealth_max = max(history.person_wealth(:, ids), [], 'all');

class_colors = [
    0.72 0.12 0.12
    0.90 0.60 0.10
    0.15 0.38 0.78
];

for t = 1:params.T
    clf(fig);
    hold on;

    [edge_i, edge_j] = find(triu(network_links, 1));
    for e = 1:numel(edge_i)
        plot([x(edge_i(e)), x(edge_j(e))], [y(edge_i(e)), y(edge_j(e))], ...
            'Color', [0.86 0.86 0.86], 'LineWidth', 0.35);
    end

    flow = history.flows{t};
    if ~isempty(flow) && isfield(flow, 'amount') && ~isempty(flow.amount)
        visible = flow.from <= max_nodes & flow.to <= max_nodes & flow.amount > 0;
        from = flow.from(visible);
        to = flow.to(visible);
        amount = flow.amount(visible);
        type = flow.type(visible);

        if numel(amount) > max_arrows
            [~, order] = sort(amount, 'descend');
            keep = order(1:max_arrows);
            from = from(keep);
            to = to(keep);
            amount = amount(keep);
            type = type(keep);
        end

        amount_max = max(amount);
        for k = 1:numel(amount)
            line_width = 0.6 + 4.2 .* amount(k) ./ max(amount_max, eps);
            if strcmp(type{k}, 'wage')
                arrow_color = [0.10 0.42 0.85];
            else
                arrow_color = [0.82 0.12 0.12];
            end
            draw_arrow(x(from(k)), y(from(k)), x(to(k)), y(to(k)), arrow_color, line_width);
        end
    end

    current_wealth = history.person_wealth(t, ids)';
    marker_size = 25 + 180 .* (current_wealth - wealth_min) ./ max(wealth_max - wealth_min, eps);
    node_colors = class_colors(agents.class_position(ids), :);
    scatter(x, y, marker_size, node_colors, 'filled', ...
        'MarkerEdgeColor', [0.12 0.12 0.12], 'LineWidth', 0.35);

    title(sprintf('第 %d / %d 期：阶级社会链接与财富流向', t, params.T), 'FontSize', 16);
    subtitle('蓝色箭头：雇主向劳动者支付工资；红色箭头：劳动者创造的剩余价值流向雇主；箭头越粗表示流量越大');
    axis equal off;

    add_legend();
    frame = getframe(fig);
    writeVideo(writer, frame);
end

close(writer);
end

function draw_arrow(x1, y1, x2, y2, color, line_width)
dx = x2 - x1;
dy = y2 - y1;
shrink = 0.08;
quiver(x1 + shrink .* dx, y1 + shrink .* dy, ...
    (1 - 2 .* shrink) .* dx, (1 - 2 .* shrink) .* dy, ...
    0, 'Color', color, 'LineWidth', line_width, 'MaxHeadSize', 0.42);
end

function add_legend()
scatter(nan, nan, 70, [0.72 0.12 0.12], 'filled');
scatter(nan, nan, 70, [0.90 0.60 0.10], 'filled');
scatter(nan, nan, 70, [0.15 0.38 0.78], 'filled');
plot(nan, nan, 'Color', [0.10 0.42 0.85], 'LineWidth', 2.4);
plot(nan, nan, 'Color', [0.82 0.12 0.12], 'LineWidth', 2.4);
legend({'资产阶级', '小资产阶级', '无产阶级', '工资流', '剩余价值流'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal');
end

function value = get_param_or_default(params, field_name, default_value)
if isfield(params, field_name)
    value = params.(field_name);
else
    value = default_value;
end
end
