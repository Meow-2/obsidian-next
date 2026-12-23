# 涟钢镀锌接口与 InfluxDB 字段对照

[[镀锌测厚曲线时序库字段字典]] · [[镀锌模型数据形状]]

> [!info] 实库核验 · 2026-12-23
> 通过 InfluxDB HTTP 只读查询核对 `LZJK_CGL2.autogen`。全库 63 张时序表，按表分别计 1,239 个 Field 和 88 个 Tag，不含内置时间列。抽查 22 张相关表的记录。**实测** 表示实库键名、类型和样本已核对，**未定位** 表示未找到能确认用途的对应项。协议单位、PLC 倍率和 Topic 转发关系不能仅凭字段名确认。

## 核验结论

- **气刀模型有独立发布表。** `Model_zn_knife` 包含锌层页全部 10 个发布变量，另有 `knife_length`。按时间倒序查得末条为 2023-02-02 06:31:37 UTC，上下表面预测约 57.36 和 35.57，四项刀距和压力设定均为 0。设备表 `Knife` 有 2026 年记录。不能将历史预测当成当前在线结果，也不能由发布值推断设备已执行。
- **两路气刀计长不能直接替换。** 2026-10-14 05:43:27 UTC，同卷的 `CGL2_L1TrackingImage.knife_length` 为 104905，`pos_realtime_knife.length` 为 141820，相差 36915 mm。复现接口取前者，材料配准另查后者并校时。
- **统计表确实存在。** `Zn_thickness_statistics_L2` 的 `surface` 是数值 Field，实时表 `Zn_thickness_L2` 的 `surface` 是字符串 Tag。统计样本中同一行上下两组值重复，详见统计报文节。

### 未定位项

模型接口的 22 行包括镀层类型 1 行、挤干辊电流 8 行、清洁度预测 1 行、辊涂离线实测和预测 4 行、表面缺陷 8 行。发布字段和报文另行统计。未找到完整的步进梁小车、二级 59 位和一级 175 位原始数组。下文逐行保留缺项、备用位和可参考的局部数据。需从集控平台的写入配置排查是否改名、另库存储或未采集。

## 取数入口

库名 `LZJK_CGL2`。先按下表找业务对象，再按 Excel 页名和行号回查。字段名保留大小写、拼写及尾部下划线。Excel 的类型和单位仅描述源接口。

| 要回答的问题      | 表与字段                                                                                          | 使用条件                                                            |
| ----------- | --------------------------------------------------------------------------------------------- | --------------------------------------------------------------- |
| 生产哪一卷，目标是多少 | `Coil_product_info.coil_no`、`width`、`thickness`、`thickness_zn`                                | 卷号加生产时间窗。目标单面或双面合计待核                                            |
| 某段带钢何时经过气刀  | `pos_realtime_knife.coil_no_tag`、`length`、`time`                                              | 限定 `deviceName='Knife'`，在同卷连续计长段内匹配                             |
| 当时如何喷吹      | `Knife` 中的 `act` 反馈和 `set` 指令                                                                 | 按过气刀时间取数，相同名称在跟踪表也有记录。压力倍率待核                                    |
| 当时带速多少      | `Whole_overview.pv`                                                                           | 气刀取 `deviceName='Whole_overview_furnace'`，单位 m/min              |
| 最终镀了多少锌     | `Zn_thickness_L2.pv`                                                                          | `deviceName='Zn_thickness'`，按 `surface` 分面，mg/m² 除以 1000 转 g/m² |
| 一级读数如何复核    | `Zn_thickness_L1` 的 `pv_coat_upper/lower`、`position_head_upper/lower`、`pv_offset_upper/lower` | upper、lower 为两个字段后缀，单位待核，仅核趋势                                   |

**对齐限制**　先用产品卷号匹配两处的 `coil_no_tag`，再核实计长零点和时钟。项目字典记载样卷两处末点计长差约 71.76 m，两路压力约错开 63 s。不能把该差值作为全线固定补偿，也不能把测厚时刻直接当作气刀时刻。

### 已有样卷的取数证据

[单卷导入文件第 4 行](<D:/project/work/lysteel/zn/curve_import/A610371600.sql>) 保留了 2026-10-14 05:43:27 UTC 的下表面测点，`length=1279`、`direction=0`、`offset_center=1471`、`pv=0`。该段标为 `nonpositive`，不能用作有效锌重。导入脚本按卷号和面别分组，因此导出点内未重复写入这两个字段。此样本只证明历史取数结果。

## 2022 接口索引

`Influxdb` 页第 3–9 行明列 `Whole_overview`、`Coil_product_info`、`Lye_cleaning`、`Knife`、`Zn_pot`、`Zn_thickness_L1`、`Coat`。项目脚本另使用 L2 测点。下表用于定位业务数据，Topic 到库的转发配置仍需单独验证。


| topics 行 | Topic | 用途 | 周期 | 对应表或范围 |
|---|---|---|---|---|
| 3 | `CGL2_L1TrackingImage_standard` | 位置跟踪钢卷号 | 每秒发送一次 | `CGL2_L1TrackingImage` 部分工位 |
| 4 | `CGL2_coil_product_info` | 钢卷生产信息 | 每秒发送一次 | `Coil_product_info` |
| 5 | `Whole_overview` | 全线速度 | 每秒发送一次 | `Whole_overview` |
| 6 | `CGL2_lye_cleaning` | 碱洗工艺模型 | 每秒发送一次 | `Lye_cleaning` |
| 7 | `CGL2_brush_backup_roll` | 刷洗辊电机电流 | 每秒发送一次 | `Brush_backup_roll` |
| 8 | `CGL2_knife` | 气刀 | 每秒发送一次 | `Knife` |
| 9 | `CGL2_zn_pot` | 锌锅 | 每秒发送一次 | `Zn_pot` |
| 10 | `CGL2_energy_measurement` | 能源计量 | 每秒发送一次 | `Energy_measurement` |
| 11 | `CGL2_ZnThickness_standard` | 锌层测厚 | 每秒发送两次（一个上表面surface = 1，一个下表面surface = 0） | `Zn_thickness_L2` 测点结构对应 |
| 12 | `CGL2_coat` | 辊涂机 | 每秒发送一次 | `Coat` |
| 13 | `CGL2_tension` | 张力 | 每秒发送一次 | `Tension` |
| 14 | `CGL2_pyrometer` | 板温 | 每秒发送一次 | `Pyrometer` |
| 15 | `CGL2_L1CoilsInLine_standard` | 钢卷头部距离2#焊缝检测仪距离 | 每秒发送一次 | `L1_coil_is_in_line` |

**消息格式**　“规范约束”第 2、32 行规定 ClientID 固定且唯一。顶层 `timestamp` 应沿用订阅消息时间。数组 `values[]` 中 `id` 是变量标识，`v` 为值，`q` 为质量标志，`t` 为点时间。需查写入程序确认哪个时间写入 `time`、质量是否保留。“集控环境”页为部署信息，不列账号、口令和地址。

## 2022 模型输入输出

各行的 T 数字引用上表 topics 页行号。沿用合并单元格的 Topic，未填项保留空缺。末列给出取数条件、替代量或发布行。
样值取自 2026-10-14 05:43:27 至 05:44:27 UTC 内各设备前两条记录，模型发布值取自 2023 年末条记录。浮点数最多展示五位小数。各行独立取样，不组成一条训练样本。
### 锌层厚度控制系统


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 状态 | 表.字段及实库类型 | 原始样值 | 说明 |
|---|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE` 输入 | 气刀位置带钢编码 | STRING | T3 `knife_coil_no` | 实测 | `CGL2_L1TrackingImage.knife_coil_no` Field·string | A610371600 | 直接取跟踪表，勿混用 pos_realtime_knife |
| 3 | `STRIP_WIDTH` 输入 | 气刀位置带钢宽度 | REAL mm | T4 `width` | 实测 | `Coil_product_info.width` Field·float | 1016.99994 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 4 | `STRIP_THICKNESS` 输入 | 气刀位置带钢厚度 | REAL mm | T4 `thickness` | 实测 | `Coil_product_info.thickness` Field·float | 0.484 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 5 | `STRIP_SPEED` 输入 | 气刀位置带钢速度 | REAL m/min | T5 `Whole_overview_furnace.pv` | 实测 | `Whole_overview.pv` Field·float | 129.90335 | deviceName=Whole_overview_furnace |
| 6 | `COAT_TYPE` 输入 | 镀层类型 | REAL | — | 未定位 | — | — | 无明确镀层类型，coil_type 为钢种 |
| 7 | `COAT_SETTING` 输入 | 镀层厚度设定值 | REAL g/㎡ | T4 `thickness_zn` | 实测 | `Coil_product_info.thickness_zn` Field·float | 80 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 8 | `WELD_DISTANCE` 输入 | 焊缝距离（气刀处当前卷带头焊缝与气刀距离） | REAL mm | T3 `knife_length` | 实测 | `CGL2_L1TrackingImage.knife_length` Field·float | 104905 | 直接取跟踪表，勿混用 pos_realtime_knife |
| 9 | `STRIP_TENSION` 输入 | 气刀位置处带钢张力 | REAL kN | T13 `pv_tension_zn` | 实测 | `Tension.pv_tension_zn` Field·float | 19.91261 | — |
| 10 | `STRIP_TEMP` 输入 | 带钢入锅温度 | REAL ℃ | T14 `pv_grate` | 实测 | `Pyrometer.pv_grate` Field·float | 466.17694 | — |
| 11 | `ZINC_TEMP` 输入 | 锌液温度 | REAL ℃ | T9 `sv_temp_zn` | 实测 | `Zn_pot.sv_temp_zn` Field·float | 456.22665 | 接口指定 sv；另有 pv_temp_zn，实测口径待核 |
| 12 | `AL_CONTENT` 输入 | 锌液铝含量Al | REAL % | T9 `pv_Al` | 实测 | `Zn_pot.pv_Al` Field·float | 0.20001 | — |
| 13 | `COR_ROLL_ACT_POS` 输入 | 校正辊实际位置 | REAL mm | T8 `correct_roll_act_pos_` | 实测 | `Knife.correct_roll_act_pos_` Field·float | 19 | — |
| 14 | `KNIFE_HEIGHT_ACT_POS` 输入 | 气刀高度实际位置 | REAL mm | T8 `knife_height_act_pos` | 实测 | `Knife.knife_height_act_pos` Field·float | 585 | — |
| 15 | `SKEW_DS_ACT_POS` 输入 | 气刀传动侧扭转实际值 | REAL mm | T8 `skwe_ds_act_pos` | 实测 | `Knife.skwe_ds_act_pos` Field·float | -3 | — |
| 16 | `SKEW_OS_ACT_POS` 输入 | 气刀操作侧扭转实际值 | REAL mm | T8 `skwe_os_act_pos` | 实测 | `Knife.skwe_os_act_pos` Field·float | 11.3 | — |
| 17 | `SCAN_ACT_POS` 输入 | 气刀SCAN实际值 | REAL mm | T8 `scan_act_pos` | 实测 | `Knife.scan_act_pos` Field·float | 8.9 | — |
| 18 | `TOP_KNIFE_DIS_ACT_POS` 输入 | 上刀实际刀距 | REAL mm | T8 `top_knife_dis_act_pos` | 实测 | `Knife.top_knife_dis_act_pos` Field·float | 7.2 | — |
| 19 | `BOT_KNIFE_DIS_ACT_POS` 输入 | 下刀实际刀距 | REAL mm | T8 `bot_knife_dis_act_pos` | 实测 | `Knife.bot_knife_dis_act_pos` Field·float | 7.2 | — |
| 20 | `TOP_KNIFE_ANG_ACT_POS` 输入 | 上刀实际角度 | REAL ° | T8 `top_knife_ang_act_pos` | 实测 | `Knife.top_knife_ang_act_pos` Field·float | -0.5 | — |
| 21 | `BOT_KNIFE_ANG_ACT_POS` 输入 | 下刀实际角度 | REAL ° | T8 `bot_knife_ang_act_pos` | 实测 | `Knife.bot_knife_ang_act_pos` Field·float | -0.45 | — |
| 22 | `TOP_KNIFE_ACT_PRESSURE` 输入 | 上刀实际压力 | REAL kpa | T8 `top_knife_act_pressure` | 实测 | `Knife.top_knife_act_pressure` Field·float | 540.70001 | — |
| 23 | `BOT_KNIFE_ACT_PRESSURE` 输入 | 下刀实际压力 | REAL kpa | T8 `bot_knife_act_pressure` | 实测 | `Knife.bot_knife_act_pressure` Field·float | 542 | — |
| 24 | `TOP_KNIFE_MEDIUM_TEMP_ACT` 输入 | 上刀气体温度 | REAL ℃ | T8 `top_knife_inlet_medium_temp` | 实测 | `Knife.top_knife_inlet_medium_temp` Field·float | 27.4 | — |
| 25 | `BOT_KNIFE_MEDIUM_TEMP_ACT` 输入 | 下刀气体温度 | REAL ℃ | T8 `bot_knife_inlet_medium_temp` | 实测 | `Knife.bot_knife_inlet_medium_temp` Field·float | 27.3 | — |
| 26 | `N2_ACT_FLOW` 输入 | 氮气实际流量 | REAL mm | T10 `n2_lp_flow_realtime` | 实测 | `Energy_measurement.n2_lp_flow_realtime` Field·float | 2775 | 原表流量标 mm，单位待核 |
| 27 | `STRIP_CODE_ZG` 输入 | 锌层测厚仪处带钢编码 | STRING m³/h | T11 `coil_no` | 实测 | `Zn_thickness_L2.coil_no_tag` Tag | A610371500 | 另有 coil_no Field，样窗无值。原表单位错位 |
| 28 |  辅助 | 上表面 传动侧:direction = 1  操作侧：direction = 0 | — | T11 `surface = 1  direction` | 实测 | `Zn_thickness_L2.direction` Field·float | 0 | surface='1' |
| 29 | `TOP_WIDTH_POSITION` 输入 | 上表面锌层厚度测点宽度方向位置 | REAL mm | T11 `surface = 1  offset_center` | 实测 | `Zn_thickness_L2.offset_center` Field·float | 1474 | surface='1' |
| 30 | `TOP_LENGTH_POSITION` 输入 | 上表面锌层厚度测点长度方向位置 | REAL mm | T11 `surface = 1  length` | 实测 | `Zn_thickness_L2.length` Field·float | 5207568 | surface='1' |
| 31 | `TOP_COATING_WEIGHT` 输入 | 上表面锌层厚度实际值 | REAL g/㎡ | T11 `surface = 1  pv` | 实测 | `Zn_thickness_L2.pv` Field·float | 0 | surface='1'，mg/m² 除以 1000，零值不作有效标签 |
| 32 |  辅助 | 下表面 传动侧:direction = 1  操作侧：direction = 0 | — | T11 `surface = 0  direction` | 实测 | `Zn_thickness_L2.direction` Field·float | 0 | surface='0' |
| 33 | `BOT_WIDTH_POSITION` 输入 | 下表面锌层厚度测点宽度方向位置 | REAL mm | T11 `surface = 0  offset_center` | 实测 | `Zn_thickness_L2.offset_center` Field·float | 1471 | surface='0' |
| 34 | `BOT_LENGTH_POSITION` 输入 | 下表面锌层厚度测点长度方向位置 | REAL mm | T11 `surface = 0  length` | 实测 | `Zn_thickness_L2.length` Field·float | 1279 | surface='0' |
| 35 | `BOT_COATING_WEIGHT` 输入 | 下表面锌层厚度实际值 | REAL g/㎡ | T11 `surface = 0  pv` | 实测 | `Zn_thickness_L2.pv` Field·float | 0 | surface='0'，mg/m² 除以 1000，零值不作有效标签 |
| 36 | `TOP_KNIFE_DIS_SET_POS` 输出 | 上刀设定刀距 | REAL mm | — | 实测 | `Model_zn_knife.knife_top_dis_set_pos` Field·float | 0 | 发布行 54，设备对照 `Knife.top_knife_dis_set_pos` Field·float |
| 37 | `BOT_KNIFE_DIS_SET_POS` 输出 | 下刀设定刀距 | REAL mm | — | 实测 | `Model_zn_knife.knife_bot_dis_set_pos` Field·float | 0 | 发布行 55，设备对照 `Knife.bot_knife_dis_set_pos` Field·float |
| 38 | `TOP_KNIFE_SET_PRESSURE` 输出 | 上刀设定压力 | REAL kpa | — | 实测 | `Model_zn_knife.knife_top_set_pressure` Field·float | 0 | 发布行 56，设备对照 `Knife.top_knife_set_pressure` Field·float |
| 39 | `BOT_KNIFE_SET_PRESSURE` 输出 | 下刀设定压力 | REAL kpa | — | 实测 | `Model_zn_knife.knife_bot_set_pressure` Field·float | 0 | 发布行 57，设备对照 `Knife.bot_knife_set_pressure` Field·float |
| 40 | `PREDICT_TOP_COATING_WEIGHT` 输出 | 上表面锌层厚度预测值 | REAL g/㎡ | — | 实测 | `Model_zn_knife.predict_top_coating_weight` Field·float | 57.36 | 发布行 58 |
| 41 | `PREDICT_BOT_COATING_WEIGHT` 输出 | 下表面锌层厚度预测值 | REAL g/㎡ | — | 实测 | `Model_zn_knife.predict_bot_coating_weight` Field·float | 35.57 | 发布行 59 |
### 碱洗工艺模型


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 状态 | 表.字段及实库类型 | 原始样值 | 说明 |
|---|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-碱喷洗槽 | STRING | T3 `alkali_spray_coil_no` | 实测 | `CGL2_L1TrackingImage.alkali_spray_coil_no` Field·string | A610371600 | — |
| 3 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-碱刷洗槽 | STRING | T3 `alkali_brush_coil_no` | 实测 | `CGL2_L1TrackingImage.alkali_brush_coil_no` Field·string | A610371600 | — |
| 4 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-电解清洗槽 | STRING | T3 `electrolytic_cleaning_coil_no` | 实测 | `CGL2_L1TrackingImage.electrolytic_cleaning_coil_no` Field·string | A610371600 | — |
| 5 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-热水刷洗槽 | STRING | T3 `hotwater_brush_coil_no` | 实测 | `CGL2_L1TrackingImage.hotwater_brush_coil_no` Field·string | A610371600 | — |
| 6 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-三级漂洗槽 | STRING | T3 `tertiary_rinsing_coil_no` | 实测 | `CGL2_L1TrackingImage.tertiary_rinsing_coil_no` Field·string | A610371600 | — |
| 7 | `STRIP_CODE` 输入 | 碱洗工艺段各段带钢编码-热风干燥 | STRING | T3 `hot_air_drier_coil_no` | 实测 | `CGL2_L1TrackingImage.hot_air_drier_coil_no` Field·string | A610371600 | — |
| 8 | `STRIP_WIDTH` 输入 | 碱洗工艺段各段带钢宽度 | REAL mm | T4 `width` | 实测 | `Coil_product_info.width` Field·float | 1016.99994 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 9 | `STRIP_THICKNESS` 输入 | 碱洗工艺段各段带钢厚度 | REAL mm | T4 `thickness` | 实测 | `Coil_product_info.thickness` Field·float | 0.484 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 10 | `STRIP_SPEED` 输入 | 碱洗工艺段带钢速度 | REAL m/min | T5 `Whole_overview_furnace.pv` | 实测 | `Whole_overview.pv` Field·float | 129.90335 | deviceName=Whole_overview_furnace |
| 11 | `ALKALI_TANK_TEMP` 输入 | 碱液循环罐碱液温度 | REAL ℃ | T6 `lye_param_tank_temp_pv` | 实测 | `Lye_cleaning.lye_param_tank_temp_pv` Field·float | 27.5 | — |
| 12 | `ALKALI_TANK_COND` 输入 | 碱液循环罐碱液电导率 | REAL ms/cm | T6 `lye_param_tank_conductivity` | 实测 | `Lye_cleaning.lye_param_tank_conductivity` Field·float | 57.87037 | — |
| 13 | `ALKALI_TANK_FLOW` 输入 | 碱液循环罐碱刷洗碱液流量 | REAL m³/h | T6 `lye_spray_flow` | 实测 | `Lye_cleaning.lye_spray_flow` Field·float | 30.44705 | — |
| 14 | `ALKALI_SPRINKLE_LEVEL` 输入 | 碱喷洗槽液位 | REAL m | T6 `lye_spray_level` | 实测 | `Lye_cleaning.lye_spray_level` Field·float | 2.11556 | — |
| 15 | `ALKALI_BRUSH_NO1_MOTOR_ELE_CUR` 输入 | 碱刷洗1#支撑辊电机电流 | REAL A | T7 `Lye_brush_1_backup_roll_current` | 实测 | `Brush_backup_roll.Lye_brush_1_backup_roll_current` Field·float | 16.18197 | — |
| 16 | `ALKALI_BRUSH_NO2_MOTOR_ELE_CUR` 输入 | 碱刷洗2#支撑辊电机电流 | REAL A | T7 `Lye_brush_2_backup_roll_current` | 实测 | `Brush_backup_roll.Lye_brush_2_backup_roll_current` Field·float | 14.76228 | — |
| 17 | `ALKALI_BRUSH_NO3_MOTOR_ELE_CUR` 输入 | 碱刷洗3#支撑辊电机电流 | REAL A | T7 `Lye_brush_3_backup_roll_current` | 实测 | `Brush_backup_roll.Lye_brush_3_backup_roll_current` Field·float | 16.05866 | — |
| 18 | `ALKALI_BRUSH_NO4_MOTOR_ELE_CUR` 输入 | 碱刷洗4#支撑辊电机电流 | REAL A | T7 `Lye_brush_4_backup_roll_current` | 实测 | `Brush_backup_roll.Lye_brush_4_backup_roll_current` Field·float | 15.75294 | — |
| 19 | `ALKALI_BRUSH_NO5_MOTOR_ELE_CUR` 输入 | 碱刷洗5#支撑辊电机电流 | REAL A | T7 `Lye_brush_5_backup_roll_current` | 实测 | `Brush_backup_roll.Lye_brush_5_backup_roll_current` Field·float | 15.07558 | — |
| 20 | `ALKALI_BRUSH_NO6_MOTOR_ELE_CUR` 输入 | 碱刷洗6#支撑辊电机电流 | REAL A | T7 `Lye_brush_6_backup_roll_current` | 实测 | `Brush_backup_roll.Lye_brush_6_backup_roll_current` Field·float | 15.87136 | — |
| 21 | `ALKALI_BRUSH_SQUROLLER_MOTOR_ELE_CUR` 输入 | 碱刷出口挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 22 | `ELECTROLYSIS_TANK_TEMP` 输入 | 电解循环罐碱液温度 | REAL ℃ | T6 `electrolyte_loop_tank_temp_pv` | 实测 | `Lye_cleaning.electrolyte_loop_tank_temp_pv` Field·float | 65.7 | — |
| 23 | `ELECTROLYSIS_TANK_COND` 输入 | 电解循环罐碱液电导率 | REAL ms/cm | T6 `electrolyte_loop_tank_conductivity` | 实测 | `Lye_cleaning.electrolyte_loop_tank_conductivity` Field·float | 65.6684 | — |
| 24 | `ELECTROLYSIS_TANK_LEVEL` 输入 | 电解清洗槽液位 | REAL m | T6 `electrolyte_loop_tank_level` | 实测 | `Lye_cleaning.electrolyte_loop_tank_level` Field·float | 0.98655 | — |
| 25 | `ELECTROLYSIS_NO1SQUROLLER_MOTOR_ELE_CUR` 输入 | 电解出口NO1挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 26 | `ELECTROLYSIS_NO2SQUROLLER_MOTOR_ELE_CUR` 输入 | 电解出口NO2挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 27 | `ELECTROLYSIS_CURRENT_DENSITY` 输入 | 电解槽电极板电流密度 | REAL A/dm2 | T6 `electrolyte_current_density` | 实测 | `Lye_cleaning.electrolyte_current_density` Field·float | 11.71135 | — |
| 28 | `WATER_BRUSH_FLOW` 输入 | 刷洗水流量 | REAL m³/h | T6 `brush_slot_flow` | 实测 | `Lye_cleaning.brush_slot_flow` Field·float | 20.60185 | — |
| 29 | `WATER_BRUSH_NO1_MOTOR_ELE_CUR` 输入 | 水刷洗1#支撑辊电机电流 | REAL A | T6 `Water_brush_1_backup_roll_current` | 实测 | `Brush_backup_roll.Water_brush_1_backup_roll_current` Field·float | 15.49643 | Excel 合并格指 T6，实库同名键在 T7 对应表 |
| 30 | `WATER_BRUSH_NO2_MOTOR_ELE_CUR` 输入 | 水刷洗2#支撑辊电机电流 | REAL A | T6 `Water_brush_2_backup_roll_current` | 实测 | `Brush_backup_roll.Water_brush_2_backup_roll_current` Field·float | 16.05034 | Excel 合并格指 T6，实库同名键在 T7 对应表 |
| 31 | `WATER_BRUSH_NO3_MOTOR_ELE_CUR` 输入 | 水刷洗3#支撑辊电机电流 | REAL A | T6 `Water_brush_3_backup_roll_current` | 实测 | `Brush_backup_roll.Water_brush_3_backup_roll_current` Field·float | 0.32587 | Excel 合并格指 T6，实库同名键在 T7 对应表 |
| 32 | `WATER_BRUSH_NO4_MOTOR_ELE_CUR` 输入 | 水刷洗4#支撑辊电机电流 | REAL A | T6 `Water_brush_4_backup_roll_current` | 实测 | `Brush_backup_roll.Water_brush_4_backup_roll_current` Field·float | 15.80552 | Excel 合并格指 T6，实库同名键在 T7 对应表 |
| 33 | `WATER_BRUSH_SQUROLLER_MOTOR_ELE_CUR` 输入 | 水刷出口挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 34 | `RINSE_TANK_TEMP` 输入 | 漂洗水温度 | REAL ℃ | T6 `rinse_3_tank_temp_pv` | 实测 | `Lye_cleaning.rinse_3_tank_temp_pv` Field·float | 59.7 | — |
| 35 | `RINSE_TANK_COND` 输入 | 漂洗水电导率 | REAL μs/cm | T6 `rinse_3_tank_conductivity` | 实测 | `Lye_cleaning.rinse_3_tank_conductivity` Field·float | 0.11574 | — |
| 36 | `RINSE_TANK_NO1_LEVEL` 输入 | 1级漂洗液位 | REAL m | T6 `rinse_1_level` | 实测 | `Lye_cleaning.rinse_1_level` Field·float | 1.68598 | — |
| 37 | `RINSE_TANK_NO2_LEVEL` 输入 | 2级漂洗液位 | REAL m | T6 `rinse_2_level` | 实测 | `Lye_cleaning.rinse_2_level` Field·float | 1.72591 | — |
| 38 | `RINSE_TANK_NO3_LEVEL` 输入 | 3级漂洗液位 | REAL m | T6 `rinse_3_tank_level` | 实测 | `Lye_cleaning.rinse_3_tank_level` Field·float | 1.75564 | — |
| 39 | `RINSE_NO1SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO1挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 40 | `RINSE_NO2SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO2挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 41 | `RINSE_NO3SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO3挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 42 | `RINSE_NO4SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO4挤干辊下辊电机电流 | REAL A | — | 未定位 | — | — | 未见挤干辊电流对应项 |
| 43 |  输入 | 清洁度检测处带钢编码，3#张力辊1#辊-钢卷号 | STRING | T3 `tension_roll_3_1` | 实测 | `CGL2_L1TrackingImage.tension_roll_3_1` Field·string | A610371600 | — |
| 44 | `STRIP_CODE_CLEAN` 输入 | 清洁度检测处带钢编码，3#张力辊2#辊-钢卷号 | STRING | T3 `tension_roll_3_2` | 实测 | `CGL2_L1TrackingImage.tension_roll_3_2` Field·string | A610371600 | — |
| 45 | `CLEANLINESS` 输入 | 表面清洁度 | REAL % | T6 `Steel_cleaning_rate` | 实测 | `Lye_cleaning.Steel_cleaning_rate` Field·float | 83.23206 | — |
| 46 | `PREDICT_CLEANLINESS` 输出 | 预测表面清洁度 | REAL % | — | 未定位 | — | — | 未见清洁度预测，实测值不可代替 |
### 涂层厚度控制系统


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 状态 | 表.字段及实库类型 | 原始样值 | 说明 |
|---|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE` 输入 | 辊涂机位置带钢编码 | STRING | T3 `coat_coil_no` | 实测 | `CGL2_L1TrackingImage.coat_coil_no` Field·string | A610371500 | 离线测量 |
| 3 | `STRIP_WIDTH` 输入 | 辊涂机位置带钢宽度 | REAL mm | T4 `width` | 实测 | `Coil_product_info.width` Field·float | 1016.99994 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 4 | `STRIP_THICKNESS` 输入 | 辊涂机位置带钢厚度 | REAL mm | T4 `thickness` | 实测 | `Coil_product_info.thickness` Field·float | 0.484 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 5 | `STRIP_SPEED` 输入 | 辊涂机位置带钢速度 | REAL m/min | T5 `Whole_overview_tm.pv` | 实测 | `Whole_overview.pv` Field·float | 130.31404 | deviceName=Whole_overview_tm |
| 6 | `PASSIVATE_FINGERPRINT` 输入 | 钝化/耐指纹 | INT | T4 `mode_passivation/mode_anti_finger` | 实测 | `Coil_product_info.mode_passivation` Field·float / `Coil_product_info.mode_anti_finger` Field·float | 0 / 0 | 按工位卷号匹配 coil_no，示例取 2 号记录 |
| 7 | `NO1_BTM_LIQUID_RATIO` 输入 | 1#辊涂机下取液辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_liquid_down` | 实测 | `Coat.pv_rate_roll_liquid_down` Field·float | 0 | deviceName=Coat_1 |
| 8 | `NO1_BTM_LIQUID_SPEED` 输入 | 1#辊涂机下取液辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_liquid_down` | 实测 | `Coat.speed_roll_liquid_down` Field·float | 0 | deviceName=Coat_1 |
| 9 | `NO1_TOP_LIQUID_RATIO` 输入 | 1#辊涂机上取液辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_liquid_up` | 实测 | `Coat.pv_rate_roll_liquid_up` Field·float | 0 | deviceName=Coat_1 |
| 10 | `NO1_TOP_LIQUID_SPEED` 输入 | 1#辊涂机上取液辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_liquid_up` | 实测 | `Coat.speed_roll_liquid_up` Field·float | 0 | deviceName=Coat_1 |
| 11 | `NO1_BTM_COAT_RATIO` 输入 | 1#辊涂机下涂覆辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_touch_down` | 实测 | `Coat.pv_rate_roll_touch_down` Field·float | 0 | deviceName=Coat_1 |
| 12 | `NO1_BTM_COAT_SPEED` 输入 | 1#辊涂机下涂覆辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_touch_down` | 实测 | `Coat.speed_roll_touch_down` Field·float | 0 | deviceName=Coat_1 |
| 13 | `NO1_TOP_COAT_RATIO` 输入 | 1#辊涂机上涂覆辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_touch_up` | 实测 | `Coat.pv_rate_roll_touch_up` Field·float | 0 | deviceName=Coat_1 |
| 14 | `NO1_TOP_COAT_SPEED` 输入 | 1#辊涂机上涂覆辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_touch_up` | 实测 | `Coat.speed_roll_touch_up` Field·float | 0 | deviceName=Coat_1 |
| 15 | `NO1_BTM_COAT_PRESS1` 输入 | 1#辊涂机下涂覆辊压力检测1 | REAL kpa | T12 `Coat_1.pressure1_roll_touch_down` | 实测 | `Coat.pressure1_roll_touch_down` Field·float | 0 | deviceName=Coat_1 |
| 16 | `NO1_BTM_COAT_PRESS2` 输入 | 1#辊涂机下涂覆辊压力检测2 | REAL kpa | T12 `Coat_1.pressure2_roll_touch_down` | 实测 | `Coat.pressure2_roll_touch_down` Field·float | 0 | deviceName=Coat_1 |
| 17 | `NO1_TOP_COAT_PRESS1` 输入 | 1#辊涂机上涂覆辊压力检测1 | REAL kpa | T12 `Coat_1.pressure1_roll_touch_up` | 实测 | `Coat.pressure1_roll_touch_up` Field·float | 0 | deviceName=Coat_1 |
| 18 | `NO1_TOP_COAT_PRESS2` 输入 | 1#辊涂机上涂覆辊压力检测2 | REAL kpa | T12 `Coat_1.pressure2_roll_touch_up` | 实测 | `Coat.pressure2_roll_touch_up` Field·float | 0 | deviceName=Coat_1 |
| 19 | `NO2_BTM_LIQUID_RATIO` 输入 | 2#辊涂机下取液辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_liquid_down` | 实测 | `Coat.pv_rate_roll_liquid_down` Field·float | 0 | deviceName=Coat_2 |
| 20 | `NO2_BTM_LIQUID_SPEED` 输入 | 2#辊涂机下取液辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_liquid_down` | 实测 | `Coat.speed_roll_liquid_down` Field·float | 0 | deviceName=Coat_2 |
| 21 | `NO2_TOP_LIQUID_RATIO` 输入 | 2#辊涂机上取液辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_liquid_up` | 实测 | `Coat.pv_rate_roll_liquid_up` Field·float | 0 | deviceName=Coat_2 |
| 22 | `NO2_TOP_LIQUID_SPEED` 输入 | 2#辊涂机上取液辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_liquid_up` | 实测 | `Coat.speed_roll_liquid_up` Field·float | 0 | deviceName=Coat_2 |
| 23 | `NO2_BTM_COAT_RATIO` 输入 | 2#辊涂机下涂覆辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_touch_down` | 实测 | `Coat.pv_rate_roll_touch_down` Field·float | 0 | deviceName=Coat_2 |
| 24 | `NO2_BTM_COAT_SPEED` 输入 | 2#辊涂机下涂覆辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_touch_down` | 实测 | `Coat.speed_roll_touch_down` Field·float | 0 | deviceName=Coat_2 |
| 25 | `NO2_TOP_COAT_RATIO` 输入 | 2#辊涂机上涂覆辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_touch_up` | 实测 | `Coat.pv_rate_roll_touch_up` Field·float | 0 | deviceName=Coat_2 |
| 26 | `NO2_TOP_COAT_SPEED` 输入 | 2#辊涂机上涂覆辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_touch_up` | 实测 | `Coat.speed_roll_touch_up` Field·float | 0 | deviceName=Coat_2 |
| 27 | `NO2_BTM_COAT_PRESS1` 输入 | 2#辊涂机下涂覆辊压力检测1 | REAL kpa | T12 `Coat_2.pressure1_roll_touch_down` | 实测 | `Coat.pressure1_roll_touch_down` Field·float | 7.26997 | deviceName=Coat_2 |
| 28 | `NO2_BTM_COAT_PRESS2` 输入 | 2#辊涂机下涂覆辊压力检测2 | REAL kpa | T12 `Coat_2.pressure2_roll_touch_down` | 实测 | `Coat.pressure2_roll_touch_down` Field·float | -1.92998 | deviceName=Coat_2 |
| 29 | `NO2_TOP_COAT_PRESS1` 输入 | 2#辊涂机上涂覆辊压力检测1 | REAL kpa | T12 `Coat_2.pressure1_roll_touch_up` | 实测 | `Coat.pressure1_roll_touch_up` Field·float | 0 | deviceName=Coat_2 |
| 30 | `NO2_TOP_COAT_PRESS2` 输入 | 2#辊涂机上涂覆辊压力检测2 | REAL kpa | T12 `Coat_2.pressure2_roll_touch_up` | 实测 | `Coat.pressure2_roll_touch_up` Field·float | 6.4728 | deviceName=Coat_2 |
| 31 | `TOP_COATING_WEIGHT` 输入 | 上表面涂层厚度实际值（离线） | REAL g/㎡ | — | 未定位 | — | — | 离线测量 |
| 32 | `BTM_COATING_WEIGHT` 输入 | 下表面涂层厚度实际值（离线） | REAL g/㎡ | — | 未定位 | — | — | 离线测量 |
| 33 | `PREDICT_TOP_COATING_WEIGHT` 输出 | 上表面涂层厚度预测值 | REAL g/㎡ | — | 未定位 | — | — | 未发现辊涂预测表，勿套用锌层预测 |
| 34 | `PREDICT_BTM_COATING_WEIGHT` 输出 | 下表面涂层厚度预测值 | REAL g/㎡ | — | 未定位 | — | — | 未发现辊涂预测表，勿套用锌层预测 |
### 表面质量在线检测系统


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 状态 | 表.字段及实库类型 | 原始样值 | 说明 |
|---|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE`  | 钢卷编码 | STRING | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 3 | `DEFECT_NAME`  | 缺陷名称 | STRING | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 4 | `DEFECT_WIDTH_POSITION`  | 缺陷宽度方向位置 | REAL | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 5 | `DEFECT_LENGTH_POSITION`  | 缺陷长度方向位置 | REAL | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 6 | `DEFECT_WIDTH_POSITION`  | 缺陷宽度 | REAL | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 7 | `DEFECT_LENGTH_POSITION`  | 缺陷长度 | REAL | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 8 | `DEFECT_IMAGE_PATH`  | 缺陷图片路径 | REAL | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |
| 9 | `TIME`  | 缺陷记录时间点 | DATETIME | — | 未定位 | — | — | 无表检专属字段，通用卷号不足以关联缺陷 |

以上共 126 行（含两条测点方向说明），其中实测 104 行，未定位 22 行。表检第 4/6、5/7 行分别复用变量名，须按行号区分位置和尺寸。第 8 行图片路径标为 REAL，类型存疑。

## 2022 模型发布字段

发布 Topic 模板为 `CGL2_model_XXX`。锌层 10 项均查到同名发布字段。碱洗 20 项和辊涂 16 项未定位独立发布表，仅列可比的输入来源。
### 锌层厚度控制系统 · Model_knife

前缀 `LZ_CGL2_model_technology.Zn.Model_knife`

| 行 | 发布变量 | 含义 | 类型／单位 | 发布表.字段及类型 | 样值 | 对照来源 |
|---|---|---|---|---|---|---|
| 49 | `knife_coil_no` | 气刀位置带钢编码 | STRING  | `Model_zn_knife.knife_coil_no` Field·string | A212680200 | CGL2_L1TrackingImage.knife_coil_no |
| 50 | `knife_coil_width` | 气刀位置带钢宽度 | REAL mm | `Model_zn_knife.knife_coil_width` Field·float | 1218 | Coil_product_info.width（按工位卷号） |
| 51 | `knife_coil_thickness` | 气刀位置带钢厚度 | REAL mm | `Model_zn_knife.knife_coil_thickness` Field·float | 0.782 | Coil_product_info.thickness（按工位卷号） |
| 52 | `knife_speed` | 气刀位置带钢速度 | REAL m/min | `Model_zn_knife.knife_speed` Field·float | 124.8728 | Whole_overview.pv（见该模型带速行） |
| 54 | `knife_top_dis_set_pos` | 上刀设定刀距 | REAL mm | `Model_zn_knife.knife_top_dis_set_pos` Field·float | 0 | Knife.top_knife_dis_set_pos（历史指令） |
| 55 | `knife_bot_dis_set_pos` | 下刀设定刀距 | REAL mm | `Model_zn_knife.knife_bot_dis_set_pos` Field·float | 0 | Knife.bot_knife_dis_set_pos（历史指令） |
| 56 | `knife_top_set_pressure` | 上刀设定压力 | REAL kpa | `Model_zn_knife.knife_top_set_pressure` Field·float | 0 | Knife.top_knife_set_pressure（历史指令） |
| 57 | `knife_bot_set_pressure` | 下刀设定压力 | REAL kpa | `Model_zn_knife.knife_bot_set_pressure` Field·float | 0 | Knife.bot_knife_set_pressure（历史指令） |
| 58 | `predict_top_coating_weight` | 上表面锌层厚度预测值 | REAL g/㎡ | `Model_zn_knife.predict_top_coating_weight` Field·float | 57.36 | 模型预测，未定位 |
| 59 | `predict_bot_coating_weight` | 下表面锌层厚度预测值 | REAL g/㎡ | `Model_zn_knife.predict_bot_coating_weight` Field·float | 35.57 | 模型预测，未定位 |
### 碱洗工艺模型 · Model_lye_cleaning

前缀 `LZ_CGL2_model_technology.Cleaning.Model_lye_cleaning`

| 行 | 发布变量 | 含义 | 类型／单位 | 发布表.字段及类型 | 样值 | 对照来源 |
|---|---|---|---|---|---|---|
| 53 | `alkali_spray_coil_no` | 碱洗工艺段各段带钢编码-碱喷洗槽 | STRING  | 未定位 | — | CGL2_L1TrackingImage.alkali_spray_coil_no |
| 54 | `alkali_brush_coil_no` | 碱洗工艺段各段带钢编码-碱刷洗槽 | STRING  | 未定位 | — | CGL2_L1TrackingImage.alkali_brush_coil_no |
| 55 | `electrolytic_cleaning_coil_no` | 碱洗工艺段各段带钢编码-电解清洗槽 | STRING  | 未定位 | — | CGL2_L1TrackingImage.electrolytic_cleaning_coil_no |
| 56 | `hotwater_brush_coil_no` | 碱洗工艺段各段带钢编码-热水刷洗槽 | STRING  | 未定位 | — | CGL2_L1TrackingImage.hotwater_brush_coil_no |
| 57 | `tertiary_rinsing_coil_no` | 碱洗工艺段各段带钢编码-三级漂洗槽 | STRING  | 未定位 | — | CGL2_L1TrackingImage.tertiary_rinsing_coil_no |
| 58 | `hot_air_drier_coil_no` | 碱洗工艺段各段带钢编码-热风干燥 | STRING  | 未定位 | — | CGL2_L1TrackingImage.hot_air_drier_coil_no |
| 60 | `alkali_spray_coil_width` | 碱洗工艺段各段带钢宽度-碱喷洗槽 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 61 | `alkali_brush_coil_width` | 碱洗工艺段各段带钢宽度-碱刷洗槽 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 62 | `electrolytic_cleaning_coil_width` | 碱洗工艺段各段带钢宽度-电解清洗槽 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 63 | `hotwater_brush_coil_width` | 碱洗工艺段各段带钢宽度-热水刷洗槽 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 64 | `tertiary_rinsing_coil_width` | 碱洗工艺段各段带钢宽度-三级漂洗槽 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 65 | `hot_air_drier_coil_width` | 碱洗工艺段各段带钢宽度-热风干燥 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 67 | `alkali_spray_coil_thickness` | 碱洗工艺段各段带钢厚度-碱喷洗槽 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 68 | `alkali_brush_coil_thickness` | 碱洗工艺段各段带钢厚度-碱刷洗槽 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 69 | `electrolytic_cleaning_coil_thickness` | 碱洗工艺段各段带钢厚度-电解清洗槽 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 70 | `hotwater_brush_coil_thickness` | 碱洗工艺段各段带钢厚度-热水刷洗槽 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 71 | `tertiary_rinsing_coil_thickness` | 碱洗工艺段各段带钢厚度-三级漂洗槽 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 72 | `hot_air_drier_coil_thickness` | 碱洗工艺段各段带钢厚度-热风干燥 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 74 | `technology_speed` | 碱洗工艺段带钢速度 | REAL m/min | 未定位 | — | Whole_overview.pv（见该模型带速行） |
| 75 | `predict_cleanliness` | 预测表面清洁度 | REAL % | 未定位 | — | 模型预测，未定位 |
### 涂层厚度控制系统 · Model_coat1

前缀 `LZ_CGL2_model_technology.Coat.Model_coat1`

| 行 | 发布变量 | 含义 | 类型／单位 | 发布表.字段及类型 | 样值 | 对照来源 |
|---|---|---|---|---|---|---|
| 40 | `coat_coil_no` | 辊涂机位置带钢编码 | STRING  | 未定位 | — | CGL2_L1TrackingImage.coat_coil_no |
| 41 | `coat_coil_width` | 辊涂机位置带钢宽度 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 42 | `coat_coil_thickness` | 辊涂机位置带钢厚度 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 43 | `coat_speed` | 辊涂机位置带钢速度 | REAL m/min | 未定位 | — | Whole_overview.pv（见该模型带速行） |
| 44 | `mode_passivation` | 钝化 | INT  | 未定位 | — | Coil_product_info.mode_passivation |
| 45 | `mode_anti_finger` | 耐指纹 | INT  | 未定位 | — | Coil_product_info.mode_anti_finger |
| 47 | `predict_top_coating_weight` | 上表面涂层厚度预测值 | REAL g/㎡ | 未定位 | — | 模型预测，未定位 |
| 48 | `predict_btm_coating_weight` | 下表面涂层厚度预测值 | REAL g/㎡ | 未定位 | — | 模型预测，未定位 |
### 涂层厚度控制系统 · Model_coat2

前缀 `LZ_CGL2_model_technology.Coat.Model_coat2`

| 行 | 发布变量 | 含义 | 类型／单位 | 发布表.字段及类型 | 样值 | 对照来源 |
|---|---|---|---|---|---|---|
| 50 | `coat_coil_no` | 辊涂机位置带钢编码 | STRING  | 未定位 | — | CGL2_L1TrackingImage.coat_coil_no |
| 51 | `coat_coil_width` | 辊涂机位置带钢宽度 | REAL mm | 未定位 | — | Coil_product_info.width（按工位卷号） |
| 52 | `coat_coil_thickness` | 辊涂机位置带钢厚度 | REAL mm | 未定位 | — | Coil_product_info.thickness（按工位卷号） |
| 53 | `coat_speed` | 辊涂机位置带钢速度 | REAL m/min | 未定位 | — | Whole_overview.pv（见该模型带速行） |
| 54 | `mode_passivation` | 钝化 | INT  | 未定位 | — | Coil_product_info.mode_passivation |
| 55 | `mode_anti_finger` | 耐指纹 | INT  | 未定位 | — | Coil_product_info.mode_anti_finger |
| 57 | `predict_top_coating_weight` | 上表面涂层厚度预测值 | REAL g/㎡ | 未定位 | — | 模型预测，未定位 |
| 58 | `predict_btm_coating_weight` | 下表面涂层厚度预测值 | REAL g/㎡ | 未定位 | — | 模型预测，未定位 |

## 2021 二级与集控平台报文

目录长度与字段页首行均按字节记录。C、N 沿用报文字符和数字标识，不能据此推断 InfluxDB 存储类型。重复结构按字段列一次，循环次数由目录下方说明给出。

| 目录行 | 报文 | 内容 | 周期 | 目录长度 | 字段页长度 | 备注 |
|---|---|---|---|---|---|---|
| 2 | `CGL2_CarSaddle` | 步进梁和小车的状态 | 每秒发送一次 | 184 | 184 | 列存 |
| 3 | `CGL2_L2TrackingImage` | 全线二级物料跟踪信息(59个位置) | 每秒发送一次 | 3554 | 3554 | 列存 |
| 4 | `CGL2_L1TrackingImage` | 工艺段钢卷信息（一级跟踪信息，175个位置） | 每秒发一次 | 5264 | 5264 | 列存 |
| 5 | `CGL2_L1CoilsInLine` | 一级焊缝跟踪 | 每秒发送一次 | 714 | 714 | — |
| 6 | `CGL2_CoilThickness` | 钢卷测厚仪实时值 | 每秒发一次，设备未启用就不发 | 44 | 46 | 列存 |
| 7 | `CGL2_ZnThickness` | 锌层测厚仪实时值 | 每秒发2次，上下表面各一次，设备未启用就不发 | 56 | 58 | 先不处理，L1有 |
| 8 | `CGL2_ZnThicknessStatic` | 锌层测厚仪统计结果 | 锌层宽度方向走一个来回，设备未启用就不发 | 77 | 109 | 列存 |

**长度冲突**　钢卷实时厚度 44/46、锌层实时值 56/58、锌层统计 77/109。详细行的字节和分别为 46、58、109。协议版本未核实前，不按目录长度截断报文。

**重复结构**　二级 59 个位置各 60 字节，一级 175 个位置各 30 字节（0 焊机，174 出口剪），焊缝 10 卷各 70 字节。各自另有 14 字节发送时间。一级位置索引和二级位置编号属于不同体系。
### 步进梁和小车 · `CGL2_CarSaddle`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | — | 未定位整包时间戳 |
| 3 | 入口步进梁是否在上极限 | N | 1 | — | 未定位对应报文键 |
| 4 | 入口步进梁是否在下极限 | N | 1 | — | 未定位对应报文键 |
| 5 | 入口步进梁是否在前极限 | N | 1 | — | 未定位对应报文键 |
| 6 | 入口步进梁是否在后极限 | N | 1 | — | 未定位对应报文键 |
| 7 | 备用 | C | 10 | — | 协议占位 |
| 8 | 入口过渡小车是否在下极限 | N | 1 | — | 未定位对应报文键 |
| 9 | 入口过渡小车是否在上极限 | N | 1 | — | 未定位对应报文键 |
| 10 | 入口过渡小车是否载卷 | N | 1 | — | 未定位对应报文键 |
| 11 | 入口过渡小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 未定位对应报文键 |
| 12 | 入口过渡小车横向位移值,mm | N | 6 | — | 未定位对应报文键 |
| 13 | 备用 | C | 10 | — | 协议占位 |
| 14 | 入口1号上卷小车是否载卷 | N | 1 | — | 未定位对应报文键 |
| 15 | 入口1号上卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 未定位对应报文键 |
| 16 | 入口1号上卷小车横向位移值,mm | N | 6 | — | 未定位对应报文键 |
| 17 | 入口1号上卷小车高度位移值,mm | N | 6 | — | 未定位对应报文键 |
| 18 | 备用 | C | 10 | — | 协议占位 |
| 19 | 入口2号上卷小车是否载卷 | N | 1 | — | 未定位对应报文键 |
| 20 | 入口2号上卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 未定位对应报文键 |
| 21 | 入口2号上卷小车横向位移值,mm | N | 6 | — | 未定位对应报文键 |
| 22 | 入口2号上卷小车高度位移值,mm | N | 6 | — | 未定位对应报文键 |
| 23 | 备用 | C | 10 | — | 协议占位 |
| 24 | 出口1号卸卷小车是否载卷 | N | 1 | — | 未定位对应报文键 |
| 25 | 出口1号卸卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 未定位对应报文键 |
| 26 | 出口1号卸卷小车横向位移值,mm | N | 6 | — | 未定位对应报文键 |
| 27 | 出口1号卸卷小车高度位移值,mm | N | 6 | — | 未定位对应报文键 |
| 28 | 备用 | C | 10 | — | 协议占位 |
| 29 | 出口2号卸卷小车是否载卷 | N | 1 | — | 未定位对应报文键 |
| 30 | 出口2号卸卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 未定位对应报文键 |
| 31 | 出口2号卸卷小车横向位移值,mm | N | 6 | — | 未定位对应报文键 |
| 32 | 出口2号卸卷小车高度位移值,mm | N | 6 | — | 未定位对应报文键 |
| 33 | 备用 | C | 10 | — | 协议占位 |
| 34 | 出口过渡小车是否在下极限 | N | 1 | — | 未定位对应报文键 |
| 35 | 出口过渡小车是否在上极限 | N | 1 | — | 未定位对应报文键 |
| 36 | 出口过渡小车是否载卷 | N | 1 | — | 未定位对应报文键 |
| 37 | 出口过渡小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 未定位对应报文键 |
| 38 | 出口过渡小车横向位移值,mm | N | 6 | — | 未定位对应报文键 |
| 39 | 备用 | C | 10 | — | 协议占位 |
| 40 | 出口步进梁是否在上极限 | N | 1 | — | 未定位对应报文键 |
| 41 | 出口步进梁是否在下极限 | N | 1 | — | 未定位对应报文键 |
| 42 | 出口步进梁是否在前极限 | N | 1 | — | 未定位对应报文键 |
| 43 | 出口步进梁是否在后极限 | N | 1 | — | 未定位对应报文键 |
| 44 | 备用 | C | 10 | — | 协议占位 |
### 二级跟踪 · `CGL2_L2TrackingImage`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | — | 未定位整包时间戳 |
| 3 | 原料钢卷号，该位置没有钢卷则等于空 | C | 20 | `Entry_material_tracking` | 部分入口工位可对照，详见位置表 |
| 4 | 该位置是光栅占位检测有无（只针对那些是鞍座的位置才有效） | N | 1 | `Entry_material_tracking` | 部分入口工位可对照，详见位置表 |
| 5 | 对应一级点位Index(只有焊机到出口剪之间的位置才有效) | N | 3 | — | 未见二级到一级索引表 |
| 6 | 原料颜色号(0无效，1-10有效） | N | 2 | `Coil_product_info.color` Field·float | 仅产品颜色参考，非位置数组 |
| 7 | 分卷计数(0不分卷，1-10表示第几个分卷) | N | 2 | — | 未定位对应报文键 |
| 8 | 成品钢卷号(卷取机后面的位置上，卷子才有这个值) | C | 20 | — | 未定位对应报文键 |
| 9 | 备用 | C | 12 | — | 协议占位 |
### 一级跟踪 · `CGL2_L1TrackingImage`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | `CGL2_L1TrackingImage.time` | 内置 UTC 时间，是否取发送时间未证实 |
| 3 | 原料钢卷号 | C | 20 | `CGL2_L1TrackingImage.knife_coil_no` Field·string | 气刀示例，未见完整 175 组。其他工位见 T3 |
| 4 | 颜色号(0无效，1-10有效） | N | 2 | — | 跟踪表无逐位置颜色字段 |
| 5 | 原料卷头部越过这个位置的长度mm | N | 8 | `CGL2_L1TrackingImage.knife_length` Field·float | 气刀示例，未见完整 175 组。其他工位见 T3 |
### 一级焊缝跟踪 · `CGL2_L1CoilsInLine`
表中 n 取 1 至 10。已逐项检查 80 个键，均为 string。第 2 个槽位样本的 WSD2 计长为字符串 00799731，空槽可能为空串。先判空，再按十进制毫米解析。

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | `L1_coil_is_in_line.time` | 内置 UTC 时间，是否取发送时间未证实 |
| 3 | 原料钢卷号 | C | 20 | `L1_coil_is_in_line.n#_coil_no` Field·string | 第 2 槽 `A610371600` |
| 4 | 颜色号(1-10有效） | N | 2 | `L1_coil_is_in_line.n#_color_no` Field·string | 第 2 槽 `05` |
| 5 | 原料卷头部越过焊机的长度mm | N | 8 | `L1_coil_is_in_line.n#_length_coil_welder` Field·string | 第 2 槽 `01554637` |
| 6 | 原料卷头部越过WSD1置的长度mm | — | 8 | `L1_coil_is_in_line.n#_length_coil_wsd1` Field·string | 第 2 槽 `00914942` |
| 7 | 原料卷头部越过WSD2的长度mm | — | 8 | `L1_coil_is_in_line.n#_length_coil_wsd2` Field·string | 第 2 槽 `00799731` |
| 8 | 原料卷头部越过WSD3的长度mm | — | 8 | `L1_coil_is_in_line.n#_length_coil_wsd3` Field·string | 第 2 槽  |
| 9 | 原料卷头部越过WSD4的长度mm | — | 8 | `L1_coil_is_in_line.n#_length_coil_wsd4` Field·string | 第 2 槽  |
| 10 | 原料卷头部越过WSD5的长度mm | — | 8 | `L1_coil_is_in_line.n#_length_coil_wsd5` Field·string | 第 2 槽  |
### 钢卷测厚仪实时值 · `CGL2_CoilThickness`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间 | C | 14 | `Coil_thickness_L2.time` | 内置 UTC 时间，是否取发送时间未证实 |
| 3 | 当前位置原料卷号 | C | 20 | `Coil_thickness_L2.coil_no_tag` Tag | 样值 A610371500，另有 coil_no 字符串 Field，样窗未见值 |
| 4 | 钢卷实时厚度值,um | N | 4 | `Coil_thickness_L2.pv` Field·float | 样值 500，基板实测 μm |
| 5 | 原料卷长度越过设备长度值,mm | N | 8 | `Coil_thickness_L2.length` Field·float | 样值 4687500 |
### 锌层测厚仪实时值 · `CGL2_ZnThickness`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间 | C | 14 | `Zn_thickness_L2.time` | 内置 UTC 时间，是否取发送时间未证实 |
| 3 | 测哪一个表面，0下，1上 | N | 1 | `Zn_thickness_L2.surface` Tag | 样值 1 |
| 4 | 测量点往那边偏，0操作侧，1传动侧 | N | 1 | `Zn_thickness_L2.direction` Field·float | 样值 0 |
| 5 | 测量点距离带钢中心偏移量，mm | N | 6 | `Zn_thickness_L2.offset_center` Field·float | 样值 1474 |
| 6 | 当前位置原料卷号 | C | 20 | `Zn_thickness_L2.coil_no_tag` Tag | 样值 A610371500，另有 coil_no 字符串 Field，样窗未见值 |
| 7 | 原料卷长度越过设备长度值,mm | N | 8 | `Zn_thickness_L2.length` Field·float | 样值 5207568 |
| 8 | 锌层厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` Field·float | 样值 0，换卷零值剔除 |
### 锌层测厚仪统计结果 · `CGL2_ZnThicknessStatic`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间 | C | 14 | `Zn_thickness_statistics_L2.time` | 内置 UTC 时间，是否取发送时间未证实 |
| 3 | 测哪一个表面，0下，1上 | N | 1 | `Zn_thickness_statistics_L2.surface` Field·float | 样值 0 |
| 4 | 当前位置原料卷号 | C | 20 | `Zn_thickness_statistics_L2.coil_no_tag` Tag | 样值 A610371600 |
| 5 | 带钢开始位置长度,mm | N | 8 | `Zn_thickness_statistics_L2.up_length_start_position` Field·float<br>`Zn_thickness_statistics_L2.down_length_start_position` Field·float | 首条下表面 5082078 |
| 6 | 带钢结束位置长度,mm | N | 8 | `Zn_thickness_statistics_L2.up_length_end_position` Field·float<br>`Zn_thickness_statistics_L2.down_length_end_position` Field·float | 首条下表面 5124354 |
| 7 | 锌层平均厚度,mg/m2 | N | 8 | `Zn_thickness_statistics_L2.up_thickness_average` Field·float<br>`Zn_thickness_statistics_L2.down_thickness_average` Field·float | 首条下表面 41332 |
| 8 | 锌层最小厚度,mg/m2 | N | 8 | `Zn_thickness_statistics_L2.up_thickness_minimum` Field·float<br>`Zn_thickness_statistics_L2.down_thickness_minimum` Field·float | 首条下表面 37342 |
| 9 | 锌层最大厚度,mg/m2 | N | 8 | `Zn_thickness_statistics_L2.up_thickness_maximum` Field·float<br>`Zn_thickness_statistics_L2.down_thickness_maximum` Field·float | 首条下表面 47436 |
| 10 | 锌层操作侧平均厚度,mg/m2 | N | 8 | `Zn_thickness_statistics_L2.up_thickness_average_operate` Field·float<br>`Zn_thickness_statistics_L2.down_thickness_average_operate` Field·float | 首条下表面 40821 |
| 11 | 锌层中部平均厚度,mg/m2 | N | 8 | `Zn_thickness_statistics_L2.up_thickness_average_middle` Field·float<br>`Zn_thickness_statistics_L2.down_thickness_average_middle` Field·float | 首条下表面 41823 |
| 12 | 锌层传动侧平均厚度,mg/m2 | N | 8 | `Zn_thickness_statistics_L2.up_thickness_average_transfer` Field·float<br>`Zn_thickness_statistics_L2.down_thickness_average_transfer` Field·float | 首条下表面 40387 |
| 13 | 总计消耗锌重量,mg | N | 10 | `Zn_thickness_statistics_L2.up_weight_total` Field·float<br>`Zn_thickness_statistics_L2.down_weight_total` Field·float | 首条下表面 1777045 |

> 统计表筛选 `deviceName='Zn_thickness_static'`。在 2026-10-14 05:43:27 至 05:44:27 UTC 的 4 条记录中，逐行比较的 9 对 up/down 字段全部相等。首行 surface=0，两个平均值均为 41332。按报文面别 0 下、1 上取对应列，不把同一行计作两个独立表面。首行计长与该卷实时测点也不一致，换卷边界须另核。

### 机组59个位置定义

位置号为二级索引。下列工位按名称提供实库候选，未发现完整的二级索引对应表。入口表的 `groud` 保留数据库拼写。横线表示没有可靠定位。

| 行 | 位置号 | 名称 | 鞍座标志 | 可对照的卷号或占位字段（工位推断） |
|---|---|---|---|---|
| 2 | 0 | 入口1号鞍座 | 1 | `Entry_material_tracking.beam_entry_1` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_1` Field·boolean |
| 3 | 1 | 入口2号鞍座 | 1 | `Entry_material_tracking.beam_entry_2` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_2` Field·boolean |
| 4 | 2 | 入口3号鞍座 | 1 | `Entry_material_tracking.beam_entry_3` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_3` Field·boolean |
| 5 | 3 | 入口4号鞍座 | 1 | `Entry_material_tracking.beam_entry_4` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_4` Field·boolean |
| 6 | 4 | 入口5号鞍座 | 1 | `Entry_material_tracking.beam_entry_5` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_5` Field·boolean |
| 7 | 5 | 入口6号鞍座 | 1 | `Entry_material_tracking.beam_entry_6` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_6` Field·boolean |
| 8 | 6 | 入口7号鞍座 | 1 | `Entry_material_tracking.beam_entry_7` Field·string<br>`Entry_material_tracking.is_coil_beam_entry_7` Field·boolean |
| 9 | 7 | 入口1号十字鞍座 | 1 | `Entry_material_tracking.cross_saddle_1` Field·string<br>`Entry_material_tracking.is_coil_cross_saddle_1` Field·boolean |
| 10 | 8 | 入口十字鞍座等待位 | — | — |
| 11 | 9 | 入口2号十字鞍座 | 1 | `Entry_material_tracking.cross_saddle_2` Field·string<br>`Entry_material_tracking.is_coil_cross_saddle_2` Field·boolean |
| 12 | 10 | 入口1号地辊鞍座 | 1 | `Entry_material_tracking.groud_roller_1` Field·string<br>`Entry_material_tracking.is_coil_groud_roller_1` Field·boolean |
| 13 | 11 | 入口2号地辊鞍座 | 1 | `Entry_material_tracking.groud_roller_2` Field·string<br>`Entry_material_tracking.is_coil_groud_roller_2` Field·boolean |
| 14 | 12 | 开卷机1等待位 | — | — |
| 15 | 13 | 开卷机2等待位 | — | — |
| 16 | 14 | 开卷机1 | — | `Entry_material_tracking.por_1` Field·string |
| 17 | 15 | 开卷机2 | — | `Entry_material_tracking.por_2` Field·string |
| 18 | 16 | 焊机 | — | — |
| 19 | 17 | 入口活套入口 | — | — |
| 20 | 18 | 入口活套内部1 | — | — |
| 21 | 19 | 入口活套内部2 | — | — |
| 22 | 20 | 入口活套内部3 | — | — |
| 23 | 21 | 入口活套出口 | — | — |
| 24 | 22 | 清洗段 | — | `CGL2_L1TrackingImage.alkali_spray_coil_no` Field·string 等，见碱洗页 |
| 25 | 23 | 加热炉入口 | — | — |
| 26 | 24 | 加热一段 | — | `pos_realtime_heat1BeltTem.coil_no_tag` Tag |
| 27 | 25 | 预氧化段 | — | `pos_realtime_preOxiBeltTem.coil_no_tag` Tag |
| 28 | 26 | 加热二段 | — | `pos_realtime_heat2BeltTem.coil_no_tag` Tag |
| 29 | 27 | 均热段 | — | `pos_realtime_soakBeltTem.coil_no_tag` Tag |
| 30 | 28 | 冷却段 | — | `pos_realtime_coolBeltTem.coil_no_tag` Tag<br>`pos_realtime_slowCoolTem.coil_no_tag` Tag |
| 31 | 29 | 锌锅 | — | — |
| 32 | 30 | 水淬 | — | — |
| 33 | 31 | 中间活套入口 | — | — |
| 34 | 32 | 中间活套内部1 | — | — |
| 35 | 33 | 中间活套内部2 | — | — |
| 36 | 34 | 中间活套内部3 | — | — |
| 37 | 35 | 中间活套出口 | — | — |
| 38 | 36 | 平整机 | — | `pos_realtime_spmCent.coil_no_tag` Tag |
| 39 | 37 | 拉矫机 | — | `pos_realtime_tensLev.coil_no_tag` Tag |
| 40 | 38 | 后处理段 | — | `pos_realtime_Coater1.coil_no_tag` Tag<br>`pos_realtime_Coater2.coil_no_tag` Tag |
| 41 | 39 | 出口活套入口 | — | — |
| 42 | 40 | 出口活套内部1 | — | — |
| 43 | 41 | 出口活套内部2 | — | — |
| 44 | 42 | 出口活套内部3 | — | — |
| 45 | 43 | 出口活套出口 | — | — |
| 46 | 44 | 圆盘剪 | — | `pos_realtime_sidetrimmer.coil_no_tag` Tag |
| 47 | 45 | 测厚仪 | — | `pos_realtime_thickness.coil_no_tag` Tag |
| 48 | 46 | 涂油机 | — | `pos_realtime_oilBeltTem.coil_no_tag` Tag |
| 49 | 47 | 出口剪 | — | — |
| 50 | 48 | 卷取机1 | — | — |
| 51 | 49 | 卷取机2 | — | — |
| 52 | 50 | 卷取机1下卷 | — | — |
| 53 | 51 | 卷取机2下卷 | — | — |
| 54 | 52 | 出口1号十字鞍座 | 1 | — |
| 55 | 53 | 出口十字鞍座等待位 | — | — |
| 56 | 54 | 出口2号十字鞍座 | 1 | — |
| 57 | 55 | 称重鞍座 | 1 | — |
| 58 | 56 | 打捆鞍座 | 1 | — |
| 59 | 57 | 贴标鞍座 | 1 | — |
| 60 | 58 | 包装交接鞍座 | 1 | — |
## 相关表的设备筛选与核验范围

| Measurement | Field 数 | Tag 名 | 采样 deviceName |
|---|---|---|---|
| `Brush_backup_roll` | 10 | `deviceName` | `Brush_backup_roll` |
| `CGL2_L1TrackingImage` | 11 | `deviceName` | `CGL2_L1_pos_coil_no_1` |
| `Coat` | 13 | `deviceName` | `Coat_1`、`Coat_2` |
| `Coil_product_info` | 13 | `deviceName` | `Coil_product_info_1`、`Coil_product_info_2`、`Coil_product_info_3`、`Coil_product_info_4`、`Coil_product_info_5`、`Coil_product_info_6` |
| `Coil_thickness_L2` | 3 | `coil_no_tag`、`deviceName` | `Coil_thickness` |
| `Energy_measurement` | 16 | `deviceName` | `Energy_measurement` |
| `Entry_material_tracking` | 102 | `deviceName` | `Entry_material_tracking` |
| `Knife` | 24 | `deviceName` | `Knife` |
| `L1_coil_is_in_line` | 80 | `deviceName` | `L1_coil_is_in_line` |
| `Lye_cleaning` | 37 | `deviceName` | `Lye_cleaning` |
| `Model_zn_knife` | 11 | `deviceName` | `Model_knife` |
| `Pyrometer` | 11 | `deviceName` | `Pyrometer` |
| `Tension` | 57 | `deviceName` | `Tension` |
| `Whole_overview` | 3 | `deviceName` | `Whole_overview_entry`、`Whole_overview_exit`、`Whole_overview_furnace`、`Whole_overview_tm` |
| `Zn_pot` | 8 | `deviceName` | `Zn_pot` |
| `Zn_thickness_L1` | 6 | `deviceName` | `Zn_thickness` |
| `Zn_thickness_L2` | 5 | `coil_no_tag`、`deviceName`、`surface` | `Zn_thickness` |
| `Zn_thickness_statistics_L2` | 19 | `coil_no_tag`、`deviceName` | `Zn_thickness_static` |
| `pos_realtime_knife` | 25 | `coil_no_tag`、`deviceName` | `Knife` |
| `pos_realtime_Coater1` | 15 | `coil_no_tag`、`deviceName` | `Coat_1` |
| `pos_realtime_Coater2` | 15 | `coil_no_tag`、`deviceName` | `Coat_2` |
| `pos_realtime_zn_thickness` | 33 | `coil_no_tag`、`deviceName` | `Zn_thickness_static` |

### 实库取数示例

样卷在 `Coil_product_info_2` 的 `thickness_zn` 为 80，宽约 1017 mm。2026-10-14 05:44:00 UTC 上表面读数 42633，即 42.633 g/m²，下表面 37863，即 37.863 g/m²。两点计长分别为 67815 和 72822 mm，不能直接相加判定同一截面是否达标。

```sql
SELECT "coil_no_tag","surface","length","direction","offset_center","pv"
FROM "Zn_thickness_L2"
WHERE time >= '2026-10-14T05:44:00Z' AND time < '2026-10-14T05:46:00Z'
AND "deviceName"='Zn_thickness' AND "pv">0
GROUP BY "surface" LIMIT 1
```


## 复核方法

在选中 `LZJK_CGL2` 后逐条执行。先核大小写、Tag 和 Field，再对照指定工位样本。历史查询用项目已有样卷的 UTC 时间窗，超出保留期时需改用有数据的时段。

```sql
SHOW MEASUREMENTS
SHOW TAG KEYS
SHOW FIELD KEYS
SHOW TAG KEYS FROM "Zn_thickness_L2"
SHOW FIELD KEYS FROM "Zn_thickness_L2"
SELECT * FROM "Zn_thickness_L2"
WHERE time >= '2026-10-14T05:43:27Z' AND time < '2026-10-14T05:44:27Z'
  AND "deviceName" = 'Zn_thickness'
LIMIT 4
```

- 对表名和字段同名的项仍需核实设备、上下表面和量纲。查不到同名项时，排查设备标签拆分、重命名和保留策略。
- 对模型发布、报文统计及各工位跟踪，需核对平台写入配置才能确认来源。单靠库表结构不能证明发布与写入的因果关系。

## 来源

- [涟钢镀锌数据接口-集控环境 + topics + influxdb + publish-20220322(1).xlsx](<D:/project/work/lysteel/zn/influxdb结构/涟钢镀锌数据接口-集控环境 + topics + influxdb + publish-20220322(1).xlsx>)
- [涟钢镀锌，二级与集控平台报文20211022更新.xlsx](<D:/project/work/lysteel/zn/influxdb结构/涟钢镀锌，二级与集控平台报文20211022更新.xlsx>)
- [项目取数脚本](<D:/project/work/lysteel/zn/curve_import/import_curve.py>) 和 [样卷导入说明](<D:/project/work/lysteel/zn/curve_import/README.md>)
