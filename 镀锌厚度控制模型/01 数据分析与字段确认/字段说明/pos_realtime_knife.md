# pos_realtime_knife 气刀跟踪记录

记录带钢各纵向位置对应的气刀设定值和反馈值。上下刀参数保存在同一行。

## 采样记录

| 北京时间 | length（mm） | 上刀实际压力（mbar） |
|---|---:|---:|
| 13:48:47 | 842198 | 556.1 |
| 13:48:48 | 844449 | 556.1 |
| 13:48:49 | 846656 | 556.0 |

测厚位置为 844157 mm 时，最近的气刀记录位于 844449 mm，位置偏差为 292 mm。

`top`、`bot` 分别表示上刀、下刀，`set`、`act` 分别表示设定值、实际值。气刀压力单位为 mbar，风机转速量程待确认。

## 字段说明

28 列，含采集时间、2 个标签及 25 个数据字段。样例取自 2026-10-14，原始时间为 UTC。

| 字段                            | 含义                  | 样例值                  | 类型  |
| ----------------------------- | ------------------- | -------------------- | --- |
| `time`                        | 采集时间（UTC）           | 2026-10-14T05:48:48Z | 时间  |
| `deviceName`                  | 数据来源标识              | Knife                | 标签  |
| `coil_no_tag`                 | 钢卷编号，对应产品表的 coil_no | A610371600           | 标签  |
| `length`                      | 卷内纵向位置 mm，与测厚仪计长基准相同     | 844449               | 数值  |
| `top_knife_set_pressure`      | 上刀设定压力（mbar）        | 551.9                | 数值  |
| `top_knife_act_pressure`      | 上刀实际压力（mbar）        | 556.1                | 数值  |
| `top_knife_dis_set_pos`       | 上刀设定刀距 mm           | 7.2                  | 数值  |
| `top_knife_dis_act_pos`       | 上刀实际刀距 mm           | 7.2                  | 数值  |
| `top_knife_ang_set_pos`       | 上刀设定角度 °            | -0.5                 | 数值  |
| `top_knife_ang_act_pos`       | 上刀实际角度 °            | -0.5                 | 数值  |
| `top_knife_inlet_medium_temp` | 上刀入口气体温度 ℃          | 27.3                 | 数值  |
| `bot_knife_set_pressure`      | 下刀设定压力（mbar）        | 551.9                | 数值  |
| `bot_knife_act_pressure`      | 下刀实际压力（mbar）        | 553.2                | 数值  |
| `bot_knife_dis_set_pos`       | 下刀设定刀距 mm           | 7.2                  | 数值  |
| `bot_knife_dis_act_pos`       | 下刀实际刀距 mm           | 7.2                  | 数值  |
| `bot_knife_ang_set_pos`       | 下刀设定角度 °            | -0.45                | 数值  |
| `bot_knife_ang_act_pos`       | 下刀实际角度 °            | -0.45                | 数值  |
| `bot_knife_inlet_medium_temp` | 下刀入口气体温度 ℃          | 27.3                 | 数值  |
| `knife_height_set_pos`        | 气刀设定高度 mm           | 585                  | 数值  |
| `knife_height_act_pos`        | 气刀实际高度 mm           | 585                  | 数值  |
| `skwe_ds_act_pos`             | 框架传动侧扭转位置 mm        | -3                   | 数值  |
| `skwe_os_act_pos`             | 框架操作侧扭转位置 mm        | 11.3                 | 数值  |
| `correct_roll_act_pos_`       | 校正辊实际位置 mm          | 19                   | 数值  |
| `scan_act_pos`                | 气刀左右扫描实际位置 mm       | 8.9                  | 数值  |
| `blower1_set_speed`           | 1 号风机设定转速（单位待核）     | 8                    | 数值  |
| `blower1_act_speed`           | 1 号风机实际转速（单位待核）     | 523                  | 数值  |
| `blower2_set_speed`           | 2 号风机设定转速（单位待核）     | 0                    | 数值  |
| `blower2_act_speed`           | 2 号风机实际转速（单位待核）     | 0                    | 数值  |

[[镀锌生产数据表及关联关系]]
