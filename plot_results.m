function plot_results(history, params)
%PLOT_RESULTS Visualize macroeconomic dynamics.

t = (1:params.T)';

figure('Name', '主体宏观仿真', 'Color', 'w');

subplot(3, 2, 1);
plot(t, history.gdp, 'LineWidth', 1.5);
xlabel('时间'); ylabel('价值量'); title('总价值产出');
grid on;

subplot(3, 2, 2);
plot(t, history.unemployment, 'LineWidth', 1.5);
xlabel('时间'); ylabel('比率'); title('失业率');
grid on;

subplot(3, 2, 3);
plot(t, history.avg_sentiment, 'LineWidth', 1.5); hold on;
plot(t, history.media_tone, 'LineWidth', 1.2);
xlabel('时间'); ylabel('指数'); title('情绪与媒体舆论');
legend('平均情绪', '媒体舆论', 'Location', 'best');
grid on;

subplot(3, 2, 4);
plot(t, history.total_constant_capital, 'LineWidth', 1.3); hold on;
plot(t, history.total_variable_capital, 'LineWidth', 1.3);
plot(t, history.total_surplus_value, 'LineWidth', 1.3);
xlabel('时间'); ylabel('价值量'); title('不变资本 + 可变资本 + 剩余价值');
legend('不变资本 c', '可变资本 v', '剩余价值 m', 'Location', 'best');
grid on;

subplot(3, 2, 5);
plot(t, history.gini_wealth, 'LineWidth', 1.5); hold on;
plot(t, history.gini_income, 'LineWidth', 1.2);
xlabel('时间'); ylabel('基尼系数'); title('不平等');
legend('财富', '收入', 'Location', 'best');
grid on;

subplot(3, 2, 6);
plot(t, history.avg_exploitation_rate, 'LineWidth', 1.5); hold on;
plot(t, history.capitalist_wealth_share, 'LineWidth', 1.2);
plot(t, history.department_imbalance, 'LineWidth', 1.2);
xlabel('时间'); title('阶级与部类结构');
legend('剩余价值率 m/v', '资产阶级财富占比', '两大部类失衡', 'Location', 'best');
grid on;
end
