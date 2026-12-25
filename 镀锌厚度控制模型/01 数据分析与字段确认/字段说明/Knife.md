# Knife 气刀设备记录

按时间记录气刀运行参数，与 [[pos_realtime_knife]] 共有 24 个设备字段。缺少卷号和卷内位置，仅用于核对设备状态变化。

## 同秒记录对比

| 数据表 | 北京时间 | 上刀设定压力（原始读数） |
|---|---|---:|
| pos_realtime_knife | 13:48:48.000 | 551.9 |
| Knife | 13:48:48.877 | 552.2 |

两路采集时间及设定值均有差异。时钟同步情况确认前，两表数据分别统计。

`top`、`bot` 分别表示上刀、下刀，`set`、`act` 分别表示设定值、实际值。压力换算倍率及风机转速量程待确认。

## 字段说明

26 列，含采集时间、1 个标签及 24 个数据字段。样例取自 2026-10-14，原始时间为 UTC。

| 字段 | 含义 | 样例值 | 类型 |
|---|---|---|---|
| `time` | 采集时间（UTC） | 2026-10-14T05:48:48.877Z | 时间 |
| `deviceName` | 数据来源标识 | Knife | 标签 |
| `top_knife_set_pressure` | 上刀设定压力（倍率待核） | 552.2 | 数值 |
| `top_knife_act_pressure` | 上刀实际压力（倍率待核） | 556.1 | 数值 |
| `top_knife_dis_set_pos` | 上刀设定刀距 mm | 7.2 | 数值 |
| `top_knife_dis_act_pos` | 上刀实际刀距 mm | 7.2 | 数值 |
| `top_knife_ang_set_pos` | 上刀设定角度 ° | -0.5 | 数值 |
| `top_knife_ang_act_pos` | 上刀实际角度 ° | -0.5 | 数值 |
| `top_knife_inlet_medium_temp` | 上刀入口气体温度 ℃ | 27.3 | 数值 |
| `bot_knife_set_pressure` | 下刀设定压力（倍率待核） | 552.2 | 数值 |
| `bot_knife_act_pressure` | 下刀实际压力（倍率待核） | 553.1 | 数值 |
| `bot_knife_dis_set_pos` | 下刀设定刀距 mm | 7.2 | 数值 |
| `bot_knife_dis_act_pos` | 下刀实际刀距 mm | 7.2 | 数值 |
| `bot_knife_ang_set_pos` | 下刀设定角度 ° | -0.45 | 数值 |
| `bot_knife_ang_act_pos` | 下刀实际角度 ° | -0.45 | 数值 |
| `bot_knife_inlet_medium_temp` | 下刀入口气体温度 ℃ | 27.3 | 数值 |
| `knife_height_set_pos` | 气刀设定高度 mm | 585 | 数值 |
| `knife_height_act_pos` | 气刀实际高度 mm | 585 | 数值 |
| `skwe_ds_act_pos` | 框架传动侧扭转位置 mm | -3 | 数值 |
| `skwe_os_act_pos` | 框架操作侧扭转位置 mm | 11.3 | 数值 |
| `correct_roll_act_pos_` | 校正辊实际位置 mm | 19 | 数值 |
| `scan_act_pos` | 气刀 SCAN 实际位置 mm | 8.9 | 数值 |
| `blower1_set_speed` | 1 号风机设定转速（单位待核） | 7.8 | 数值 |
| `blower1_act_speed` | 1 号风机实际转速（单位待核） | 520 | 数值 |
| `blower2_set_speed` | 2 号风机设定转速（单位待核） | 0 | 数值 |
| `blower2_act_speed` | 2 号风机实际转速（单位待核） | 0 | 数值 |

[[镀锌生产数据表及关联关系]]
