# Zn_thickness_statistics_L2 锌层测厚分段统计

每行记录同一钢卷一个表面在指定长度区间内的锌重和锌耗。横向分为操作侧、中部和传动侧。

## 采样记录

卷号 `A610371600`，纵向位置单位为 mm，锌重单位为 g/m²。

| 北京时间 | surface | 起点 | 终点 | 平均锌重 | 最小锌重 | 最大锌重 |
|---|---|---:|---:|---:|---:|---:|
| 13:50:15 | 0 下 | 843765 | 886027 | 40.910 | 36.821 | 48.810 |
| 13:50:18 | 1 上 | 843745 | 886000 | 41.396 | 34.130 | 46.261 |

本卷抽查的 228 条记录中，每行 `up_*` 与 `down_*` 两组对应字段的值均相同。**面别以 `surface` 为准**，同一行的两组锌耗不能重复累计。

关联 [[Zn_thickness_L2]] 时，按卷号、面别和纵向区间筛选测点。统计表的 `surface` 为数值，明细表为文本标签，比较前需统一类型。

## 字段说明

22 列，含采集时间、2 个标签及 19 个数据字段。样例取自 2026-10-14，原始时间为 UTC。以下为 13:50:15 的下表面记录，锌重原值除以 1000 后换算为 g/m²。

| 字段 | 含义 | 样例值 | 类型 |
|---|---|---|---|
| `time` | 采集时间（UTC） | 2026-10-14T05:50:15Z | 时间 |
| `deviceName` | 数据来源标识 | Zn_thickness_static | 标签 |
| `coil_no_tag` | 钢卷编号，对应产品表的 coil_no | A610371600 | 标签 |
| `surface` | 测量面，1 上表面，0 下表面 | 0 | 数值 |
| `up_length_start_position` | 区间起点 mm | 843765 | 数值 |
| `up_length_end_position` | 区间终点 mm | 886027 | 数值 |
| `up_thickness_average` | 平均锌重 mg/m² | 40910 | 数值 |
| `up_thickness_minimum` | 最小锌重 mg/m² | 36821 | 数值 |
| `up_thickness_maximum` | 最大锌重 mg/m² | 48810 | 数值 |
| `up_thickness_average_operate` | 操作侧平均锌重 mg/m² | 40385 | 数值 |
| `up_thickness_average_middle` | 中部平均锌重 mg/m² | 40869 | 数值 |
| `up_thickness_average_transfer` | 传动侧平均锌重 mg/m² | 39762 | 数值 |
| `up_weight_total` | 区间锌耗 mg | 1758336 | 数值 |
| `down_length_start_position` | 区间起点 mm | 843765 | 数值 |
| `down_length_end_position` | 区间终点 mm | 886027 | 数值 |
| `down_thickness_average` | 平均锌重 mg/m² | 40910 | 数值 |
| `down_thickness_minimum` | 最小锌重 mg/m² | 36821 | 数值 |
| `down_thickness_maximum` | 最大锌重 mg/m² | 48810 | 数值 |
| `down_thickness_average_operate` | 操作侧平均锌重 mg/m² | 40385 | 数值 |
| `down_thickness_average_middle` | 中部平均锌重 mg/m² | 40869 | 数值 |
| `down_thickness_average_transfer` | 传动侧平均锌重 mg/m² | 39762 | 数值 |
| `down_weight_total` | 区间锌耗 mg | 1758336 | 数值 |

[[镀锌生产数据表及关联关系]]
