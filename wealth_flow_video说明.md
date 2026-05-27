# 财富流向视频说明

## 流向定义

当前模型没有显式的人与人之间商品交易矩阵，所以视频中的财富流向采用生产关系中的两类流：

- 蓝色箭头：工资流，方向为雇主到劳动者。
- 红色箭头：剩余价值流，方向为劳动者到雇主。

箭头越粗，表示该期该边的流量越大。

税收和转移支付通过国家中介发生，当前不画成人与人之间的箭头。

## 生成方式

在 `default_params.m` 中设置：

```matlab
params.make_wealth_flow_video = true;
params.wealth_flow_video_file = 'wealth_flow_video.mp4';
params.max_video_agents = 180;
params.max_flow_arrows = 80;
params.wealth_flow_video_fps = 12;
```

然后运行：

```matlab
main_simulation
```

或手动调用：

```matlab
params = default_params();
[history, agents, network, person_data] = run_simulation(params);
render_wealth_flow_video(history, agents, network, params, 'wealth_flow_video.mp4');
```

## 视频内容

- 每一帧对应一个迭代期。
- 默认 `T = 240`，因此视频包含 240 帧。
- 节点颜色表示阶级：
  - 红色：资产阶级。
  - 橙色：小资产阶级。
  - 蓝色：无产阶级。
- 节点大小表示该期个人财富。
- 灰色线表示社会链接。
- 蓝色箭头表示工资支付。
- 红色箭头表示剩余价值流向。

## 注意

MATLAB 当前运行环境在 `matlab -batch` 下仍会触发自身 `Access violation`。代码已完成静态检查；如果在 MATLAB 图形界面中运行正常，视频会生成到项目目录。
