# Tension 机组各段张力

每行记录机组各段的张力实测值、设定值和状态。模型取 `pv_tension_zn`（镀锌段张力，kN）。表中无卷号和纵向位置，按 [[pos_realtime_knife]] 确定的双面过气刀时间段取均值，写入 `tension_kn`。

## 采样记录

| 北京时间 | pv_tension_zn（kN） |
|---|---:|
| 13:48:48.579 | 20.044 |
| 13:48:49.576 | 19.961 |
| 13:48:50.576 | 20.025 |

2026-10-14，卷号 `A610371600` 第 20 段的合并区间为 13:48:48～13:49:08。共 20 条记录，镀锌段张力均值为 20.000 kN。

## 字段说明

59 列，含采集时间、1 个标签及 57 个数据字段。样例取自 2026-10-14，原始时间为 UTC。

除镀锌段张力外，其余测点按源字段名释义，单位和状态位含义待现场点表确认。布尔值 `true`、`false` 分别表示状态位置位和复位。

| 字段 | 含义 | 样例值 | 类型 |
|---|---|---|---|
| `time` | 采集时间（UTC） | 2026-10-14T05:48:48.579Z | 时间 |
| `deviceName` | 设备标识 | Tension | 标签 |
| `pv_grate` | 带钢入锅温度 ℃ | undefined | 数值 |
| `sv_temp_zn` | 锌液温度 ℃，接口 ZINC_TEMP | undefined | 数值 |
| `preOxidation_air_status` | 预氧化段空气状态，具体含义待核 | undefined | 数值 |
| `pv_tension_zn` | 镀锌段张力实测值 kN | 20.044 | 数值 |
| `sv_ref_tension_zn` | 镀锌段张力参考设定值 | 20 | 数值 |
| `status_tension_zn` | 镀锌段状态 | true | 布尔 |
| `pv_tension_preheat` | 预热段张力实测值 | 5.523 | 数值 |
| `sv_ref_tension_preheat` | 预热段张力参考设定值 | 5.5 | 数值 |
| `status_tension_preheat` | 预热段状态 | true | 布尔 |
| `pv_tension_heating1` | 加热一段张力实测值 | 5.007 | 数值 |
| `sv_ref_tension_heating1` | 加热一段张力参考设定值 | 5 | 数值 |
| `status_tension_heating1` | 加热一段状态 | true | 布尔 |
| `pv_tension_heating2` | 加热二段张力实测值 | 4.488 | 数值 |
| `sv_ref_tension_heating2` | 加热二段张力参考设定值 | 4.5 | 数值 |
| `status_tension_heating2` | 加热二段状态 | true | 布尔 |
| `pv_tension_soaking` | 均热段张力实测值 | 4.012 | 数值 |
| `sv_ref_tension_soaking` | 均热段张力参考设定值 | 4 | 数值 |
| `status_tension_soaking` | 均热段状态 | true | 布尔 |
| `pv_tension_cooling` | 冷却段张力实测值 | 5.549 | 数值 |
| `sv_ref_tension_cooling` | 冷却段张力参考设定值 | 5.5 | 数值 |
| `status_tension_cooling` | 冷却段状态 | true | 布尔 |
| `pv_tension_tower` | 塔段张力实测值 | 14.714 | 数值 |
| `sv_ref_tension_tower` | 塔段张力参考设定值 | 14.767 | 数值 |
| `status_tension_tower` | 塔段状态 | true | 布尔 |
| `pv_tension_tm_entry` | TM 入口张力实测值 | 30.418 | 数值 |
| `sv_ref_tension_tm_entry` | TM 入口张力参考设定值 | 30 | 数值 |
| `status_tension_tm_entry` | TM 入口状态 | true | 布尔 |
| `pv_tension_tm_exit` | TM 出口张力实测值 | 34.823 | 数值 |
| `sv_ref_tension_tm_exit` | TM 出口张力参考设定值 | 35 | 数值 |
| `status_tension_tm_exit` | TM 出口状态 | true | 布尔 |
| `pv_tension_leveler` | 拉矫段张力实测值 | 33.724 | 数值 |
| `sv_ref_tension_leveler` | 拉矫段张力参考设定值 | 24.611 | 数值 |
| `status_tension_leveler` | 拉矫段状态 | true | 布尔 |
| `pv_tension_lye` | 碱洗段张力实测值 | 5.982 | 数值 |
| `sv_ref_tension_lye` | 碱洗段张力参考设定值 | 5.923 | 数值 |
| `status_tension_lye` | 碱洗段状态 | true | 布尔 |
| `pv_tension_checking` | 检查段张力实测值 | 13.256 | 数值 |
| `sv_tension_checking` | 检查段张力设定值 | 13.306 | 数值 |
| `status_checking` | 检查段状态 | true | 布尔 |
| `pv_middle_loop` | 中间活套张力实测值 | 17.208 | 数值 |
| `sv_ref_middle_loop` | 中间活套张力参考设定值 | 17.228 | 数值 |
| `status_middle_loop` | 中间活套状态 | true | 布尔 |
| `pv_tension_exit_loop` | 出口活套张力实测值 | 12.276 | 数值 |
| `sv_tension_exit_loop` | 出口活套张力设定值 | 12.306 | 数值 |
| `status_exit_loop` | 出口活套状态 | true | 布尔 |
| `pv_tension_entry_loop` | 入口活套张力实测值 | 6.897 | 数值 |
| `sv_tension_entry_loop` | 入口活套张力设定值 | 6.891 | 数值 |
| `status_entry_loop` | 入口活套状态 | true | 布尔 |
| `pv_tension_por_1` | 1 号开卷机张力实测值 | 0 | 数值 |
| `sv_tension_por_1` | 1 号开卷机张力设定值 | 0 | 数值 |
| `status_por_1` | 1 号开卷机状态 | false | 布尔 |
| `pv_tension_por_2` | 2 号开卷机张力实测值 | 5.911 | 数值 |
| `sv_tension_por_2` | 2 号开卷机张力设定值 | 5.907 | 数值 |
| `status_por_2` | 2 号开卷机状态 | true | 布尔 |
| `pv_tension_tr_1` | 1 号卷取机张力实测值 | 12.742 | 数值 |
| `sv_tension_tr_1` | 1 号卷取机张力设定值 | 12.798 | 数值 |
| `status_tr_1` | 1 号卷取机状态 | true | 布尔 |
| `pv_tension_tr_2` | 2 号卷取机张力实测值 | 0 | 数值 |
| `sv_tension_tr_2` | 2 号卷取机张力设定值 | 0 | 数值 |
| `status_tr_2` | 2 号卷取机状态 | false | 布尔 |

[[镀锌生产数据表及关联关系]]
