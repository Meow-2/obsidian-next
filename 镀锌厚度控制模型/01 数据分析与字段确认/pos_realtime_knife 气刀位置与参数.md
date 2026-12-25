# pos_realtime_knife 气刀位置与参数

**查某一段带钢经过气刀时，设备设了多少、实际是多少。** 先按卷号筛选，再按长度找位置。

| 北京时间 | length（mm） | 上刀实际压力读数 |
|---|---:|---:|
| 13:48:47 | 842198 | 556.1 |
| 13:48:48 | 844449 | 556.1 |
| 13:48:49 | 846656 | 556.0 |

例如测厚位置 844157 mm，三行中第二行最近。

`top / bot` 表示上刀和下刀，`set / act` 表示设定和实际。接口写的是 kPa，库内压力读数的换算倍率待核。风机设定和反馈的量程也需核对。

## 一条实测记录 · 28 列

2026-10-14，含时间、2 个标签和 25 个数据字段。标签按文本读取。

| 字段 | 含义 | 样例值 | 类型 |
|---|---|---|---|
| `time` | 采集时间（UTC） | 2026-10-14T05:48:48Z | 时间 |
| `deviceName` | 数据来源标识 | Knife | 标签 |
| `coil_no_tag` | 卷号，用它关联产品表的 coil_no | A610371600 | 标签 |
| `length` | 卷头经过气刀后走过的长度 mm | 844449 | 数值 |
| `top_knife_set_pressure` | 上刀设定压力（倍率待核） | 551.9 | 数值 |
| `top_knife_act_pressure` | 上刀实际压力（倍率待核） | 556.1 | 数值 |
| `top_knife_dis_set_pos` | 上刀设定刀距 mm | 7.2 | 数值 |
| `top_knife_dis_act_pos` | 上刀实际刀距 mm | 7.2 | 数值 |
| `top_knife_ang_set_pos` | 上刀设定角度 ° | -0.5 | 数值 |
| `top_knife_ang_act_pos` | 上刀实际角度 ° | -0.5 | 数值 |
| `top_knife_inlet_medium_temp` | 上刀入口气体温度 ℃ | 27.3 | 数值 |
| `bot_knife_set_pressure` | 下刀设定压力（倍率待核） | 551.9 | 数值 |
| `bot_knife_act_pressure` | 下刀实际压力（倍率待核） | 553.2 | 数值 |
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
| `blower1_set_speed` | 1 号风机设定转速（单位待核） | 8 | 数值 |
| `blower1_act_speed` | 1 号风机实际转速（单位待核） | 523 | 数值 |
| `blower2_set_speed` | 2 号风机设定转速（单位待核） | 0 | 数值 |
| `blower2_act_speed` | 2 号风机实际转速（单位待核） | 0 | 数值 |

[[00 一卷钢怎么查三张表|返回三表总览]]

