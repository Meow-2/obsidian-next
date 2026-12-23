# 涟钢镀锌接口与 InfluxDB 字段对照

[[镀锌测厚曲线时序库字段字典]] · [[镀锌模型数据形状]]

> [!warning] 核对范围
> 2026-12-23 对「涟钢数采」的 DBX 和 HTTP 只读连接均超时，未取得本次在线元数据。下表的 **项目** 表示本地字典或取数脚本已有记录，**候选** 仅根据接口推断，**待查** 表示缺少可定位的表或字段。**对照** 表示可比较的历史量，不证明模型发布结果已入库。空白不代表库中不存在。

## 取数入口

库名 `LZJK_CGL2`。先按下表找业务对象，再按 Excel 页名和行号回查。字段名保留大小写、拼写及尾部下划线。Excel 的类型和单位仅描述源接口。

| 要回答的问题 | 表与字段 | 使用条件 |
|---|---|---|
| 生产哪一卷，目标是多少 | `Coil_product_info.coil_no`、`width`、`thickness`、`thickness_zn` | 卷号加生产时间窗。目标单面或双面合计待核 |
| 某段带钢何时经过气刀 | `pos_realtime_knife.coil_no_tag`、`length`、`time` | 限定 `deviceName='Knife'`，在同卷连续计长段内匹配 |
| 当时如何喷吹 | `Knife` 中的 `act` 反馈和 `set` 指令 | 按过气刀时间取数，相同名称在跟踪表也有记录。压力倍率待核 |
| 当时带速多少 | `Whole_overview.pv` | 气刀取 `deviceName='Whole_overview_furnace'`，单位 m/min |
| 最终镀了多少锌 | `Zn_thickness_L2.pv` | `deviceName='Zn_thickness'`，按 `surface` 分面，mg/m² 除以 1000 转 g/m² |
| 一级读数如何复核 | `Zn_thickness_L1` 的 `pv_coat_upper/lower`、`position_head_upper/lower`、`pv_offset_upper/lower` | upper、lower 为两个字段后缀，单位待核，仅核趋势 |

**对齐限制**　先用产品卷号匹配两处的 `coil_no_tag`，再核实计长零点和时钟。项目字典记载样卷两处末点计长差约 71.76 m，两路压力约错开 63 s。不能把该差值作为全线固定补偿，也不能把测厚时刻直接当作气刀时刻。

### 已有样卷的取数证据

[单卷导入文件第 4 行](<D:/project/work/lysteel/zn/curve_import/A610371600.sql>) 保留了 2026-10-14 05:43:27 UTC 的下表面测点，`length=1279`、`direction=0`、`offset_center=1471`、`pv=0`。该段标为 `nonpositive`，不能用作有效锌重。导入脚本按卷号和面别分组，因此导出点内未重复写入这两个字段。此样本只证明历史取数结果。

## 2022 接口索引

`Influxdb` 页第 3–9 行明列 `Whole_overview`、`Coil_product_info`、`Lye_cleaning`、`Knife`、`Zn_pot`、`Zn_thickness_L1`、`Coat`。项目脚本另使用 L2 测点。下表用于定位业务数据，Topic 到库的转发配置仍需单独验证。


| topics 行 | Topic | 用途 | 周期 | 对应表或范围 |
|---|---|---|---|---|
| 3 | `CGL2_L1TrackingImage_standard` | 位置跟踪钢卷号 | 每秒发送一次 | `pos_realtime_knife` 仅气刀位置 |
| 4 | `CGL2_coil_product_info` | 钢卷生产信息 | 每秒发送一次 | `Coil_product_info` |
| 5 | `Whole_overview` | 全线速度 | 每秒发送一次 | `Whole_overview` |
| 6 | `CGL2_lye_cleaning` | 碱洗工艺模型 | 每秒发送一次 | `Lye_cleaning` |
| 7 | `CGL2_brush_backup_roll` | 刷洗辊电机电流 | 每秒发送一次 | 待查 |
| 8 | `CGL2_knife` | 气刀 | 每秒发送一次 | `Knife` |
| 9 | `CGL2_zn_pot` | 锌锅 | 每秒发送一次 | `Zn_pot` |
| 10 | `CGL2_energy_measurement` | 能源计量 | 每秒发送一次 | `Energy_measurement` |
| 11 | `CGL2_ZnThickness_standard` | 锌层测厚 | 每秒发送两次（一个上表面surface = 1，一个下表面surface = 0） | `Zn_thickness_L2` 测点结构对应 |
| 12 | `CGL2_coat` | 辊涂机 | 每秒发送一次 | `Coat` |
| 13 | `CGL2_tension` | 张力 | 每秒发送一次 | `Tension` |
| 14 | `CGL2_pyrometer` | 板温 | 每秒发送一次 | `Pyrometer` |
| 15 | `CGL2_L1CoilsInLine_standard` | 钢卷头部距离2#焊缝检测仪距离 | 每秒发送一次 | 待查 |

**消息格式**　“规范约束”第 2、32 行规定 ClientID 固定且唯一。顶层 `timestamp` 应沿用订阅消息时间。数组 `values[]` 中 `id` 是变量标识，`v` 为值，`q` 为质量标志，`t` 为点时间。需查写入程序确认哪个时间写入 `time`、质量是否保留。“集控环境”页为部署信息，不列账号、口令和地址。

## 2022 模型输入输出

各行的 T 数字引用上表 topics 页行号。沿用合并单元格的 Topic，未填项保留空缺。末列给出取数条件、替代量或发布行。
### 锌层厚度控制系统


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 依据 | 表.字段 | 说明 |
|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE` 输入 | 气刀位置带钢编码 | STRING | T3 `knife_coil_no` | 项目 | `pos_realtime_knife.coil_no_tag` | deviceName=Knife |
| 3 | `STRIP_WIDTH` 输入 | 气刀位置带钢宽度 | REAL mm | T4 `width` | 项目 | `Coil_product_info.width` | — |
| 4 | `STRIP_THICKNESS` 输入 | 气刀位置带钢厚度 | REAL mm | T4 `thickness` | 项目 | `Coil_product_info.thickness` | — |
| 5 | `STRIP_SPEED` 输入 | 气刀位置带钢速度 | REAL m/min | T5 `Whole_overview_furnace.pv` | 项目 | `Whole_overview.pv` | deviceName=Whole_overview_furnace |
| 6 | `COAT_TYPE` 输入 | 镀层类型 | REAL | — | 待查 | — | 勿用钢种 coil_type 替代 |
| 7 | `COAT_SETTING` 输入 | 镀层厚度设定值 | REAL g/㎡ | T4 `thickness_zn` | 项目 | `Coil_product_info.thickness_zn` | — |
| 8 | `WELD_DISTANCE` 输入 | 焊缝距离（气刀处当前卷带头焊缝与气刀距离） | REAL mm | T3 `knife_length` | 项目 | `pos_realtime_knife.length` | deviceName=Knife |
| 9 | `STRIP_TENSION` 输入 | 气刀位置处带钢张力 | REAL kN | T13 `pv_tension_zn` | 项目 | `Tension.pv_tension_zn` | — |
| 10 | `STRIP_TEMP` 输入 | 带钢入锅温度 | REAL ℃ | T14 `pv_grate` | 项目 | `Pyrometer.pv_grate` | — |
| 11 | `ZINC_TEMP` 输入 | 锌液温度 | REAL ℃ | T9 `sv_temp_zn` | 项目 | `Zn_pot.sv_temp_zn` | sv 是否代表实测待核 |
| 12 | `AL_CONTENT` 输入 | 锌液铝含量Al | REAL % | T9 `pv_Al` | 项目 | `Zn_pot.pv_Al` | — |
| 13 | `COR_ROLL_ACT_POS` 输入 | 校正辊实际位置 | REAL mm | T8 `correct_roll_act_pos_` | 项目 | `Knife.correct_roll_act_pos_` | 跟踪表也有同名字段 |
| 14 | `KNIFE_HEIGHT_ACT_POS` 输入 | 气刀高度实际位置 | REAL mm | T8 `knife_height_act_pos` | 项目 | `Knife.knife_height_act_pos` | 跟踪表也有同名字段 |
| 15 | `SKEW_DS_ACT_POS` 输入 | 气刀传动侧扭转实际值 | REAL mm | T8 `skwe_ds_act_pos` | 项目 | `Knife.skwe_ds_act_pos` | 跟踪表也有同名字段 |
| 16 | `SKEW_OS_ACT_POS` 输入 | 气刀操作侧扭转实际值 | REAL mm | T8 `skwe_os_act_pos` | 项目 | `Knife.skwe_os_act_pos` | 跟踪表也有同名字段 |
| 17 | `SCAN_ACT_POS` 输入 | 气刀SCAN实际值 | REAL mm | T8 `scan_act_pos` | 候选 | `Knife.scan_act_pos` | — |
| 18 | `TOP_KNIFE_DIS_ACT_POS` 输入 | 上刀实际刀距 | REAL mm | T8 `top_knife_dis_act_pos` | 项目 | `Knife.top_knife_dis_act_pos` | 跟踪表也有同名字段 |
| 19 | `BOT_KNIFE_DIS_ACT_POS` 输入 | 下刀实际刀距 | REAL mm | T8 `bot_knife_dis_act_pos` | 项目 | `Knife.bot_knife_dis_act_pos` | 跟踪表也有同名字段 |
| 20 | `TOP_KNIFE_ANG_ACT_POS` 输入 | 上刀实际角度 | REAL ° | T8 `top_knife_ang_act_pos` | 项目 | `Knife.top_knife_ang_act_pos` | 跟踪表也有同名字段 |
| 21 | `BOT_KNIFE_ANG_ACT_POS` 输入 | 下刀实际角度 | REAL ° | T8 `bot_knife_ang_act_pos` | 项目 | `Knife.bot_knife_ang_act_pos` | 跟踪表也有同名字段 |
| 22 | `TOP_KNIFE_ACT_PRESSURE` 输入 | 上刀实际压力 | REAL kpa | T8 `top_knife_act_pressure` | 项目 | `Knife.top_knife_act_pressure` | 跟踪表也有同名字段 |
| 23 | `BOT_KNIFE_ACT_PRESSURE` 输入 | 下刀实际压力 | REAL kpa | T8 `bot_knife_act_pressure` | 项目 | `Knife.bot_knife_act_pressure` | 跟踪表也有同名字段 |
| 24 | `TOP_KNIFE_MEDIUM_TEMP_ACT` 输入 | 上刀气体温度 | REAL ℃ | T8 `top_knife_inlet_medium_temp` | 项目 | `Knife.top_knife_inlet_medium_temp` | 跟踪表也有同名字段 |
| 25 | `BOT_KNIFE_MEDIUM_TEMP_ACT` 输入 | 下刀气体温度 | REAL ℃ | T8 `bot_knife_inlet_medium_temp` | 项目 | `Knife.bot_knife_inlet_medium_temp` | 跟踪表也有同名字段 |
| 26 | `N2_ACT_FLOW` 输入 | 氮气实际流量 | REAL mm | T10 `n2_lp_flow_realtime` | 项目 | `Energy_measurement.n2_lp_flow_realtime` | 流量标 mm 存疑 |
| 27 | `STRIP_CODE_ZG` 输入 | 锌层测厚仪处带钢编码 | STRING m³/h | T11 `coil_no` | 项目 | `Zn_thickness_L2.coil_no_tag` | Zn_thickness，卷号单位误填 |
| 28 |  辅助 | 上表面 传动侧:direction = 1  操作侧：direction = 0 | — | T11 `surface = 1  direction` | 项目 | `Zn_thickness_L2.direction` | Zn_thickness，surface=1 |
| 29 | `TOP_WIDTH_POSITION` 输入 | 上表面锌层厚度测点宽度方向位置 | REAL mm | T11 `surface = 1  offset_center` | 项目 | `Zn_thickness_L2.offset_center` | Zn_thickness，surface=1 |
| 30 | `TOP_LENGTH_POSITION` 输入 | 上表面锌层厚度测点长度方向位置 | REAL mm | T11 `surface = 1  length` | 项目 | `Zn_thickness_L2.length` | Zn_thickness，surface=1 |
| 31 | `TOP_COATING_WEIGHT` 输入 | 上表面锌层厚度实际值 | REAL g/㎡ | T11 `surface = 1  pv` | 项目 | `Zn_thickness_L2.pv` | Zn_thickness，surface=1，除以 1000 |
| 32 |  辅助 | 下表面 传动侧:direction = 1  操作侧：direction = 0 | — | T11 `surface = 0  direction` | 项目 | `Zn_thickness_L2.direction` | Zn_thickness，surface=0 |
| 33 | `BOT_WIDTH_POSITION` 输入 | 下表面锌层厚度测点宽度方向位置 | REAL mm | T11 `surface = 0  offset_center` | 项目 | `Zn_thickness_L2.offset_center` | Zn_thickness，surface=0 |
| 34 | `BOT_LENGTH_POSITION` 输入 | 下表面锌层厚度测点长度方向位置 | REAL mm | T11 `surface = 0  length` | 项目 | `Zn_thickness_L2.length` | Zn_thickness，surface=0 |
| 35 | `BOT_COATING_WEIGHT` 输入 | 下表面锌层厚度实际值 | REAL g/㎡ | T11 `surface = 0  pv` | 项目 | `Zn_thickness_L2.pv` | Zn_thickness，surface=0，除以 1000 |
| 36 | `TOP_KNIFE_DIS_SET_POS` 输出 | 上刀设定刀距 | REAL mm | — | 对照 | `Knife.top_knife_dis_set_pos` | 历史设定，发布见 54 行 |
| 37 | `BOT_KNIFE_DIS_SET_POS` 输出 | 下刀设定刀距 | REAL mm | — | 对照 | `Knife.bot_knife_dis_set_pos` | 历史设定，发布见 55 行 |
| 38 | `TOP_KNIFE_SET_PRESSURE` 输出 | 上刀设定压力 | REAL kpa | — | 对照 | `Knife.top_knife_set_pressure` | 历史设定，发布见 56 行 |
| 39 | `BOT_KNIFE_SET_PRESSURE` 输出 | 下刀设定压力 | REAL kpa | — | 对照 | `Knife.bot_knife_set_pressure` | 历史设定，发布见 57 行 |
| 40 | `PREDICT_TOP_COATING_WEIGHT` 输出 | 上表面锌层厚度预测值 | REAL g/㎡ | — | 待查 | — | 发布见 58 行 |
| 41 | `PREDICT_BOT_COATING_WEIGHT` 输出 | 下表面锌层厚度预测值 | REAL g/㎡ | — | 待查 | — | 发布见 59 行 |
### 碱洗工艺模型


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 依据 | 表.字段 | 说明 |
|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-碱喷洗槽 | STRING | T3 `alkali_spray_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 3 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-碱刷洗槽 | STRING | T3 `alkali_brush_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 4 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-电解清洗槽 | STRING | T3 `electrolytic_cleaning_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 5 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-热水刷洗槽 | STRING | T3 `hotwater_brush_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 6 | `STRIP_CODE`  | 碱洗工艺段各段带钢编码-三级漂洗槽 | STRING | T3 `tertiary_rinsing_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 7 | `STRIP_CODE` 输入 | 碱洗工艺段各段带钢编码-热风干燥 | STRING | T3 `hot_air_drier_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 8 | `STRIP_WIDTH` 输入 | 碱洗工艺段各段带钢宽度 | REAL mm | T4 `width` | 项目 | `Coil_product_info.width` | — |
| 9 | `STRIP_THICKNESS` 输入 | 碱洗工艺段各段带钢厚度 | REAL mm | T4 `thickness` | 项目 | `Coil_product_info.thickness` | — |
| 10 | `STRIP_SPEED` 输入 | 碱洗工艺段带钢速度 | REAL m/min | T5 `Whole_overview_furnace.pv` | 项目 | `Whole_overview.pv` | deviceName=Whole_overview_furnace |
| 11 | `ALKALI_TANK_TEMP` 输入 | 碱液循环罐碱液温度 | REAL ℃ | T6 `lye_param_tank_temp_pv` | 候选 | `Lye_cleaning.lye_param_tank_temp_pv` | — |
| 12 | `ALKALI_TANK_COND` 输入 | 碱液循环罐碱液电导率 | REAL ms/cm | T6 `lye_param_tank_conductivity` | 候选 | `Lye_cleaning.lye_param_tank_conductivity` | — |
| 13 | `ALKALI_TANK_FLOW` 输入 | 碱液循环罐碱刷洗碱液流量 | REAL m³/h | T6 `lye_spray_flow` | 候选 | `Lye_cleaning.lye_spray_flow` | — |
| 14 | `ALKALI_SPRINKLE_LEVEL` 输入 | 碱喷洗槽液位 | REAL m | T6 `lye_spray_level` | 候选 | `Lye_cleaning.lye_spray_level` | — |
| 15 | `ALKALI_BRUSH_NO1_MOTOR_ELE_CUR` 输入 | 碱刷洗1#支撑辊电机电流 | REAL A | T7 `Lye_brush_1_backup_roll_current` | 待查 | — | — |
| 16 | `ALKALI_BRUSH_NO2_MOTOR_ELE_CUR` 输入 | 碱刷洗2#支撑辊电机电流 | REAL A | T7 `Lye_brush_2_backup_roll_current` | 待查 | — | — |
| 17 | `ALKALI_BRUSH_NO3_MOTOR_ELE_CUR` 输入 | 碱刷洗3#支撑辊电机电流 | REAL A | T7 `Lye_brush_3_backup_roll_current` | 待查 | — | — |
| 18 | `ALKALI_BRUSH_NO4_MOTOR_ELE_CUR` 输入 | 碱刷洗4#支撑辊电机电流 | REAL A | T7 `Lye_brush_4_backup_roll_current` | 待查 | — | — |
| 19 | `ALKALI_BRUSH_NO5_MOTOR_ELE_CUR` 输入 | 碱刷洗5#支撑辊电机电流 | REAL A | T7 `Lye_brush_5_backup_roll_current` | 待查 | — | — |
| 20 | `ALKALI_BRUSH_NO6_MOTOR_ELE_CUR` 输入 | 碱刷洗6#支撑辊电机电流 | REAL A | T7 `Lye_brush_6_backup_roll_current` | 待查 | — | — |
| 21 | `ALKALI_BRUSH_SQUROLLER_MOTOR_ELE_CUR` 输入 | 碱刷出口挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 22 | `ELECTROLYSIS_TANK_TEMP` 输入 | 电解循环罐碱液温度 | REAL ℃ | T6 `electrolyte_loop_tank_temp_pv` | 候选 | `Lye_cleaning.electrolyte_loop_tank_temp_pv` | — |
| 23 | `ELECTROLYSIS_TANK_COND` 输入 | 电解循环罐碱液电导率 | REAL ms/cm | T6 `electrolyte_loop_tank_conductivity` | 候选 | `Lye_cleaning.electrolyte_loop_tank_conductivity` | — |
| 24 | `ELECTROLYSIS_TANK_LEVEL` 输入 | 电解清洗槽液位 | REAL m | T6 `electrolyte_loop_tank_level` | 候选 | `Lye_cleaning.electrolyte_loop_tank_level` | — |
| 25 | `ELECTROLYSIS_NO1SQUROLLER_MOTOR_ELE_CUR` 输入 | 电解出口NO1挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 26 | `ELECTROLYSIS_NO2SQUROLLER_MOTOR_ELE_CUR` 输入 | 电解出口NO2挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 27 | `ELECTROLYSIS_CURRENT_DENSITY` 输入 | 电解槽电极板电流密度 | REAL A/dm2 | T6 `electrolyte_current_density` | 候选 | `Lye_cleaning.electrolyte_current_density` | — |
| 28 | `WATER_BRUSH_FLOW` 输入 | 刷洗水流量 | REAL m³/h | T6 `brush_slot_flow` | 候选 | `Lye_cleaning.brush_slot_flow` | — |
| 29 | `WATER_BRUSH_NO1_MOTOR_ELE_CUR` 输入 | 水刷洗1#支撑辊电机电流 | REAL A | T6 `Water_brush_1_backup_roll_current` | 候选 | `Lye_cleaning.Water_brush_1_backup_roll_current` | — |
| 30 | `WATER_BRUSH_NO2_MOTOR_ELE_CUR` 输入 | 水刷洗2#支撑辊电机电流 | REAL A | T6 `Water_brush_2_backup_roll_current` | 候选 | `Lye_cleaning.Water_brush_2_backup_roll_current` | — |
| 31 | `WATER_BRUSH_NO3_MOTOR_ELE_CUR` 输入 | 水刷洗3#支撑辊电机电流 | REAL A | T6 `Water_brush_3_backup_roll_current` | 候选 | `Lye_cleaning.Water_brush_3_backup_roll_current` | — |
| 32 | `WATER_BRUSH_NO4_MOTOR_ELE_CUR` 输入 | 水刷洗4#支撑辊电机电流 | REAL A | T6 `Water_brush_4_backup_roll_current` | 候选 | `Lye_cleaning.Water_brush_4_backup_roll_current` | — |
| 33 | `WATER_BRUSH_SQUROLLER_MOTOR_ELE_CUR` 输入 | 水刷出口挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 34 | `RINSE_TANK_TEMP` 输入 | 漂洗水温度 | REAL ℃ | T6 `rinse_3_tank_temp_pv` | 候选 | `Lye_cleaning.rinse_3_tank_temp_pv` | — |
| 35 | `RINSE_TANK_COND` 输入 | 漂洗水电导率 | REAL μs/cm | T6 `rinse_3_tank_conductivity` | 候选 | `Lye_cleaning.rinse_3_tank_conductivity` | — |
| 36 | `RINSE_TANK_NO1_LEVEL` 输入 | 1级漂洗液位 | REAL m | T6 `rinse_1_level` | 候选 | `Lye_cleaning.rinse_1_level` | — |
| 37 | `RINSE_TANK_NO2_LEVEL` 输入 | 2级漂洗液位 | REAL m | T6 `rinse_2_level` | 候选 | `Lye_cleaning.rinse_2_level` | — |
| 38 | `RINSE_TANK_NO3_LEVEL` 输入 | 3级漂洗液位 | REAL m | T6 `rinse_3_tank_level` | 候选 | `Lye_cleaning.rinse_3_tank_level` | — |
| 39 | `RINSE_NO1SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO1挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 40 | `RINSE_NO2SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO2挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 41 | `RINSE_NO3SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO3挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 42 | `RINSE_NO4SQUROLLER_MOTOR_ELE_CUR` 输入 | 漂洗NO4挤干辊下辊电机电流 | REAL A | — | 待查 | — | — |
| 43 |  输入 | 清洁度检测处带钢编码，3#张力辊1#辊-钢卷号 | STRING | T3 `tension_roll_3_1` | 待查 | — | 按工位查跟踪数据 |
| 44 | `STRIP_CODE_CLEAN` 输入 | 清洁度检测处带钢编码，3#张力辊2#辊-钢卷号 | STRING | T3 `tension_roll_3_2` | 待查 | — | 按工位查跟踪数据 |
| 45 | `CLEANLINESS` 输入 | 表面清洁度 | REAL % | T6 `Steel_cleaning_rate` | 候选 | `Lye_cleaning.Steel_cleaning_rate` | — |
| 46 | `PREDICT_CLEANLINESS` 输出 | 预测表面清洁度 | REAL % | — | 待查 | — | — |
### 涂层厚度控制系统


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 依据 | 表.字段 | 说明 |
|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE` 输入 | 辊涂机位置带钢编码 | STRING | T3 `coat_coil_no` | 待查 | — | 按工位查跟踪数据 |
| 3 | `STRIP_WIDTH` 输入 | 辊涂机位置带钢宽度 | REAL mm | T4 `width` | 项目 | `Coil_product_info.width` | — |
| 4 | `STRIP_THICKNESS` 输入 | 辊涂机位置带钢厚度 | REAL mm | T4 `thickness` | 项目 | `Coil_product_info.thickness` | — |
| 5 | `STRIP_SPEED` 输入 | 辊涂机位置带钢速度 | REAL m/min | T5 `Whole_overview_tm.pv` | 候选 | `Whole_overview.pv` | deviceName=Whole_overview_tm |
| 6 | `PASSIVATE_FINGERPRINT` 输入 | 钝化/耐指纹 | INT | T4 `mode_passivation/mode_anti_finger` | 候选 | `Coil_product_info.mode_passivation / Coil_product_info.mode_anti_finger` | — |
| 7 | `NO1_BTM_LIQUID_RATIO` 输入 | 1#辊涂机下取液辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_liquid_down` | 候选 | `Coat.pv_rate_roll_liquid_down` | deviceName=Coat_1 |
| 8 | `NO1_BTM_LIQUID_SPEED` 输入 | 1#辊涂机下取液辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_liquid_down` | 候选 | `Coat.speed_roll_liquid_down` | deviceName=Coat_1 |
| 9 | `NO1_TOP_LIQUID_RATIO` 输入 | 1#辊涂机上取液辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_liquid_up` | 候选 | `Coat.pv_rate_roll_liquid_up` | deviceName=Coat_1 |
| 10 | `NO1_TOP_LIQUID_SPEED` 输入 | 1#辊涂机上取液辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_liquid_up` | 候选 | `Coat.speed_roll_liquid_up` | deviceName=Coat_1 |
| 11 | `NO1_BTM_COAT_RATIO` 输入 | 1#辊涂机下涂覆辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_touch_down` | 候选 | `Coat.pv_rate_roll_touch_down` | deviceName=Coat_1 |
| 12 | `NO1_BTM_COAT_SPEED` 输入 | 1#辊涂机下涂覆辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_touch_down` | 候选 | `Coat.speed_roll_touch_down` | deviceName=Coat_1 |
| 13 | `NO1_TOP_COAT_RATIO` 输入 | 1#辊涂机上涂覆辊实际辊涂比 | REAL | T12 `Coat_1.pv_rate_roll_touch_up` | 候选 | `Coat.pv_rate_roll_touch_up` | deviceName=Coat_1 |
| 14 | `NO1_TOP_COAT_SPEED` 输入 | 1#辊涂机上涂覆辊实际速度 | REAL m/min | T12 `Coat_1.speed_roll_touch_up` | 候选 | `Coat.speed_roll_touch_up` | deviceName=Coat_1 |
| 15 | `NO1_BTM_COAT_PRESS1` 输入 | 1#辊涂机下涂覆辊压力检测1 | REAL kpa | T12 `Coat_1.pressure1_roll_touch_down` | 候选 | `Coat.pressure1_roll_touch_down` | deviceName=Coat_1 |
| 16 | `NO1_BTM_COAT_PRESS2` 输入 | 1#辊涂机下涂覆辊压力检测2 | REAL kpa | T12 `Coat_1.pressure2_roll_touch_down` | 候选 | `Coat.pressure2_roll_touch_down` | deviceName=Coat_1 |
| 17 | `NO1_TOP_COAT_PRESS1` 输入 | 1#辊涂机上涂覆辊压力检测1 | REAL kpa | T12 `Coat_1.pressure1_roll_touch_up` | 候选 | `Coat.pressure1_roll_touch_up` | deviceName=Coat_1 |
| 18 | `NO1_TOP_COAT_PRESS2` 输入 | 1#辊涂机上涂覆辊压力检测2 | REAL kpa | T12 `Coat_1.pressure2_roll_touch_up` | 候选 | `Coat.pressure2_roll_touch_up` | deviceName=Coat_1 |
| 19 | `NO2_BTM_LIQUID_RATIO` 输入 | 2#辊涂机下取液辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_liquid_down` | 候选 | `Coat.pv_rate_roll_liquid_down` | deviceName=Coat_2 |
| 20 | `NO2_BTM_LIQUID_SPEED` 输入 | 2#辊涂机下取液辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_liquid_down` | 候选 | `Coat.speed_roll_liquid_down` | deviceName=Coat_2 |
| 21 | `NO2_TOP_LIQUID_RATIO` 输入 | 2#辊涂机上取液辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_liquid_up` | 候选 | `Coat.pv_rate_roll_liquid_up` | deviceName=Coat_2 |
| 22 | `NO2_TOP_LIQUID_SPEED` 输入 | 2#辊涂机上取液辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_liquid_up` | 候选 | `Coat.speed_roll_liquid_up` | deviceName=Coat_2 |
| 23 | `NO2_BTM_COAT_RATIO` 输入 | 2#辊涂机下涂覆辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_touch_down` | 候选 | `Coat.pv_rate_roll_touch_down` | deviceName=Coat_2 |
| 24 | `NO2_BTM_COAT_SPEED` 输入 | 2#辊涂机下涂覆辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_touch_down` | 候选 | `Coat.speed_roll_touch_down` | deviceName=Coat_2 |
| 25 | `NO2_TOP_COAT_RATIO` 输入 | 2#辊涂机上涂覆辊实际辊涂比 | REAL | T12 `Coat_2.pv_rate_roll_touch_up` | 候选 | `Coat.pv_rate_roll_touch_up` | deviceName=Coat_2 |
| 26 | `NO2_TOP_COAT_SPEED` 输入 | 2#辊涂机上涂覆辊实际速度 | REAL m/min | T12 `Coat_2.speed_roll_touch_up` | 候选 | `Coat.speed_roll_touch_up` | deviceName=Coat_2 |
| 27 | `NO2_BTM_COAT_PRESS1` 输入 | 2#辊涂机下涂覆辊压力检测1 | REAL kpa | T12 `Coat_2.pressure1_roll_touch_down` | 候选 | `Coat.pressure1_roll_touch_down` | deviceName=Coat_2 |
| 28 | `NO2_BTM_COAT_PRESS2` 输入 | 2#辊涂机下涂覆辊压力检测2 | REAL kpa | T12 `Coat_2.pressure2_roll_touch_down` | 候选 | `Coat.pressure2_roll_touch_down` | deviceName=Coat_2 |
| 29 | `NO2_TOP_COAT_PRESS1` 输入 | 2#辊涂机上涂覆辊压力检测1 | REAL kpa | T12 `Coat_2.pressure1_roll_touch_up` | 候选 | `Coat.pressure1_roll_touch_up` | deviceName=Coat_2 |
| 30 | `NO2_TOP_COAT_PRESS2` 输入 | 2#辊涂机上涂覆辊压力检测2 | REAL kpa | T12 `Coat_2.pressure2_roll_touch_up` | 候选 | `Coat.pressure2_roll_touch_up` | deviceName=Coat_2 |
| 31 | `TOP_COATING_WEIGHT` 输入 | 上表面涂层厚度实际值（离线） | REAL g/㎡ | — | 待查 | — | 离线测量 |
| 32 | `BTM_COATING_WEIGHT` 输入 | 下表面涂层厚度实际值（离线） | REAL g/㎡ | — | 待查 | — | 离线测量 |
| 33 | `PREDICT_TOP_COATING_WEIGHT` 输出 | 上表面涂层厚度预测值 | REAL g/㎡ | — | 待查 | — | — |
| 34 | `PREDICT_BTM_COATING_WEIGHT` 输出 | 下表面涂层厚度预测值 | REAL g/㎡ | — | 待查 | — | — |
### 表面质量在线检测系统


| 行 | 变量／方向 | 业务含义 | 接口类型／单位 | Topic 与平台变量 | 依据 | 表.字段 | 说明 |
|---|---|---|---|---|---|---|---|
| 2 | `STRIP_CODE`  | 钢卷编码 | STRING | — | 待查 | — | 表检来源待查 |
| 3 | `DEFECT_NAME`  | 缺陷名称 | STRING | — | 待查 | — | 表检来源待查 |
| 4 | `DEFECT_WIDTH_POSITION`  | 缺陷宽度方向位置 | REAL | — | 待查 | — | 表检来源待查 |
| 5 | `DEFECT_LENGTH_POSITION`  | 缺陷长度方向位置 | REAL | — | 待查 | — | 表检来源待查 |
| 6 | `DEFECT_WIDTH_POSITION`  | 缺陷宽度 | REAL | — | 待查 | — | 表检来源待查 |
| 7 | `DEFECT_LENGTH_POSITION`  | 缺陷长度 | REAL | — | 待查 | — | 表检来源待查 |
| 8 | `DEFECT_IMAGE_PATH`  | 缺陷图片路径 | REAL | — | 待查 | — | 表检来源待查 |
| 9 | `TIME`  | 缺陷记录时间点 | DATETIME | — | 待查 | — | 表检来源待查 |

以上共 126 行（含两条测点方向说明），其中项目记录 37 行、候选 46 行、历史对照 4 行、待查 39 行。表检第 4/6、5/7 行分别复用变量名，须按行号区分位置和尺寸。第 8 行图片路径标为 REAL，类型存疑。

## 2022 模型发布字段

发布 Topic 模板为 `CGL2_model_XXX`。下列字段按发布前缀分组，右栏仅列可比数据或计算来源。全部发布字段的实际落库位置待查，设备反馈无法证明建议已执行。
### 锌层厚度控制系统 · Model_knife

前缀 `LZ_CGL2_model_technology.Zn.Model_knife`

| 行 | 发布变量 | 含义 | 类型／单位 | 对照来源 |
|---|---|---|---|---|
| 49 | `knife_coil_no` | 气刀位置带钢编码 | STRING  | pos_realtime_knife.coil_no_tag |
| 50 | `knife_coil_width` | 气刀位置带钢宽度 | REAL mm | Coil_product_info.width（按工位卷号） |
| 51 | `knife_coil_thickness` | 气刀位置带钢厚度 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 52 | `knife_speed` | 气刀位置带钢速度 | REAL m/min | Whole_overview.pv（见该模型带速行） |
| 54 | `knife_top_dis_set_pos` | 上刀设定刀距 | REAL mm | Knife.top_knife_dis_set_pos（历史指令） |
| 55 | `knife_bot_dis_set_pos` | 下刀设定刀距 | REAL mm | Knife.bot_knife_dis_set_pos（历史指令） |
| 56 | `knife_top_set_pressure` | 上刀设定压力 | REAL kpa | Knife.top_knife_set_pressure（历史指令） |
| 57 | `knife_bot_set_pressure` | 下刀设定压力 | REAL kpa | Knife.bot_knife_set_pressure（历史指令） |
| 58 | `predict_top_coating_weight` | 上表面锌层厚度预测值 | REAL g/㎡ | 模型预测，未定位 |
| 59 | `predict_bot_coating_weight` | 下表面锌层厚度预测值 | REAL g/㎡ | 模型预测，未定位 |
### 碱洗工艺模型 · Model_lye_cleaning

前缀 `LZ_CGL2_model_technology.Cleaning.Model_lye_cleaning`

| 行 | 发布变量 | 含义 | 类型／单位 | 对照来源 |
|---|---|---|---|---|
| 53 | `alkali_spray_coil_no` | 碱洗工艺段各段带钢编码-碱喷洗槽 | STRING  | 对应工位跟踪卷号 |
| 54 | `alkali_brush_coil_no` | 碱洗工艺段各段带钢编码-碱刷洗槽 | STRING  | 对应工位跟踪卷号 |
| 55 | `electrolytic_cleaning_coil_no` | 碱洗工艺段各段带钢编码-电解清洗槽 | STRING  | 对应工位跟踪卷号 |
| 56 | `hotwater_brush_coil_no` | 碱洗工艺段各段带钢编码-热水刷洗槽 | STRING  | 对应工位跟踪卷号 |
| 57 | `tertiary_rinsing_coil_no` | 碱洗工艺段各段带钢编码-三级漂洗槽 | STRING  | 对应工位跟踪卷号 |
| 58 | `hot_air_drier_coil_no` | 碱洗工艺段各段带钢编码-热风干燥 | STRING  | 对应工位跟踪卷号 |
| 60 | `alkali_spray_coil_width` | 碱洗工艺段各段带钢宽度-碱喷洗槽 | REAL mm | Coil_product_info.width（按工位卷号） |
| 61 | `alkali_brush_coil_width` | 碱洗工艺段各段带钢宽度-碱刷洗槽 | REAL mm | Coil_product_info.width（按工位卷号） |
| 62 | `electrolytic_cleaning_coil_width` | 碱洗工艺段各段带钢宽度-电解清洗槽 | REAL mm | Coil_product_info.width（按工位卷号） |
| 63 | `hotwater_brush_coil_width` | 碱洗工艺段各段带钢宽度-热水刷洗槽 | REAL mm | Coil_product_info.width（按工位卷号） |
| 64 | `tertiary_rinsing_coil_width` | 碱洗工艺段各段带钢宽度-三级漂洗槽 | REAL mm | Coil_product_info.width（按工位卷号） |
| 65 | `hot_air_drier_coil_width` | 碱洗工艺段各段带钢宽度-热风干燥 | REAL mm | Coil_product_info.width（按工位卷号） |
| 67 | `alkali_spray_coil_thickness` | 碱洗工艺段各段带钢厚度-碱喷洗槽 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 68 | `alkali_brush_coil_thickness` | 碱洗工艺段各段带钢厚度-碱刷洗槽 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 69 | `electrolytic_cleaning_coil_thickness` | 碱洗工艺段各段带钢厚度-电解清洗槽 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 70 | `hotwater_brush_coil_thickness` | 碱洗工艺段各段带钢厚度-热水刷洗槽 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 71 | `tertiary_rinsing_coil_thickness` | 碱洗工艺段各段带钢厚度-三级漂洗槽 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 72 | `hot_air_drier_coil_thickness` | 碱洗工艺段各段带钢厚度-热风干燥 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 74 | `technology_speed` | 碱洗工艺段带钢速度 | REAL m/min | Whole_overview.pv（见该模型带速行） |
| 75 | `predict_cleanliness` | 预测表面清洁度 | REAL % | 模型预测，未定位 |
### 涂层厚度控制系统 · Model_coat1

前缀 `LZ_CGL2_model_technology.Coat.Model_coat1`

| 行 | 发布变量 | 含义 | 类型／单位 | 对照来源 |
|---|---|---|---|---|
| 40 | `coat_coil_no` | 辊涂机位置带钢编码 | STRING  | 对应工位跟踪卷号 |
| 41 | `coat_coil_width` | 辊涂机位置带钢宽度 | REAL mm | Coil_product_info.width（按工位卷号） |
| 42 | `coat_coil_thickness` | 辊涂机位置带钢厚度 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 43 | `coat_speed` | 辊涂机位置带钢速度 | REAL m/min | Whole_overview.pv（见该模型带速行） |
| 44 | `mode_passivation` | 钝化 | INT  | Coil_product_info.mode_passivation（候选） |
| 45 | `mode_anti_finger` | 耐指纹 | INT  | Coil_product_info.mode_anti_finger（候选） |
| 47 | `predict_top_coating_weight` | 上表面涂层厚度预测值 | REAL g/㎡ | 模型预测，未定位 |
| 48 | `predict_btm_coating_weight` | 下表面涂层厚度预测值 | REAL g/㎡ | 模型预测，未定位 |
### 涂层厚度控制系统 · Model_coat2

前缀 `LZ_CGL2_model_technology.Coat.Model_coat2`

| 行 | 发布变量 | 含义 | 类型／单位 | 对照来源 |
|---|---|---|---|---|
| 50 | `coat_coil_no` | 辊涂机位置带钢编码 | STRING  | 对应工位跟踪卷号 |
| 51 | `coat_coil_width` | 辊涂机位置带钢宽度 | REAL mm | Coil_product_info.width（按工位卷号） |
| 52 | `coat_coil_thickness` | 辊涂机位置带钢厚度 | REAL mm | Coil_product_info.thickness（按工位卷号） |
| 53 | `coat_speed` | 辊涂机位置带钢速度 | REAL m/min | Whole_overview.pv（见该模型带速行） |
| 54 | `mode_passivation` | 钝化 | INT  | Coil_product_info.mode_passivation（候选） |
| 55 | `mode_anti_finger` | 耐指纹 | INT  | Coil_product_info.mode_anti_finger（候选） |
| 57 | `predict_top_coating_weight` | 上表面涂层厚度预测值 | REAL g/㎡ | 模型预测，未定位 |
| 58 | `predict_btm_coating_weight` | 下表面涂层厚度预测值 | REAL g/㎡ | 模型预测，未定位 |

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
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | — | 发送时间与入库时间关系待查 |
| 3 | 入口步进梁是否在上极限 | N | 1 | — | 待查 |
| 4 | 入口步进梁是否在下极限 | N | 1 | — | 待查 |
| 5 | 入口步进梁是否在前极限 | N | 1 | — | 待查 |
| 6 | 入口步进梁是否在后极限 | N | 1 | — | 待查 |
| 7 | 备用 | C | 10 | — | 协议占位 |
| 8 | 入口过渡小车是否在下极限 | N | 1 | — | 待查 |
| 9 | 入口过渡小车是否在上极限 | N | 1 | — | 待查 |
| 10 | 入口过渡小车是否载卷 | N | 1 | — | 待查 |
| 11 | 入口过渡小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 待查 |
| 12 | 入口过渡小车横向位移值,mm | N | 6 | — | 待查 |
| 13 | 备用 | C | 10 | — | 协议占位 |
| 14 | 入口1号上卷小车是否载卷 | N | 1 | — | 待查 |
| 15 | 入口1号上卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 待查 |
| 16 | 入口1号上卷小车横向位移值,mm | N | 6 | — | 待查 |
| 17 | 入口1号上卷小车高度位移值,mm | N | 6 | — | 待查 |
| 18 | 备用 | C | 10 | — | 协议占位 |
| 19 | 入口2号上卷小车是否载卷 | N | 1 | — | 待查 |
| 20 | 入口2号上卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 待查 |
| 21 | 入口2号上卷小车横向位移值,mm | N | 6 | — | 待查 |
| 22 | 入口2号上卷小车高度位移值,mm | N | 6 | — | 待查 |
| 23 | 备用 | C | 10 | — | 协议占位 |
| 24 | 出口1号卸卷小车是否载卷 | N | 1 | — | 待查 |
| 25 | 出口1号卸卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 待查 |
| 26 | 出口1号卸卷小车横向位移值,mm | N | 6 | — | 待查 |
| 27 | 出口1号卸卷小车高度位移值,mm | N | 6 | — | 待查 |
| 28 | 备用 | C | 10 | — | 协议占位 |
| 29 | 出口2号卸卷小车是否载卷 | N | 1 | — | 待查 |
| 30 | 出口2号卸卷小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 待查 |
| 31 | 出口2号卸卷小车横向位移值,mm | N | 6 | — | 待查 |
| 32 | 出口2号卸卷小车高度位移值,mm | N | 6 | — | 待查 |
| 33 | 备用 | C | 10 | — | 协议占位 |
| 34 | 出口过渡小车是否在下极限 | N | 1 | — | 待查 |
| 35 | 出口过渡小车是否在上极限 | N | 1 | — | 待查 |
| 36 | 出口过渡小车是否载卷 | N | 1 | — | 待查 |
| 37 | 出口过渡小车在哪个鞍座（参考二级位置定义） | N | 2 | — | 待查 |
| 38 | 出口过渡小车横向位移值,mm | N | 6 | — | 待查 |
| 39 | 备用 | C | 10 | — | 协议占位 |
| 40 | 出口步进梁是否在上极限 | N | 1 | — | 待查 |
| 41 | 出口步进梁是否在下极限 | N | 1 | — | 待查 |
| 42 | 出口步进梁是否在前极限 | N | 1 | — | 待查 |
| 43 | 出口步进梁是否在后极限 | N | 1 | — | 待查 |
| 44 | 备用 | C | 10 | — | 协议占位 |
### 二级跟踪 · `CGL2_L2TrackingImage`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | — | 发送时间与入库时间关系待查 |
| 3 | 原料钢卷号，该位置没有钢卷则等于空 | C | 20 | `Coil_product_info.coil_no` | 仅作卷号关联，不代表原报文入库 |
| 4 | 该位置是光栅占位检测有无（只针对那些是鞍座的位置才有效） | N | 1 | — | 待查 |
| 5 | 对应一级点位Index(只有焊机到出口剪之间的位置才有效) | N | 3 | — | 待查 |
| 6 | 原料颜色号(0无效，1-10有效） | N | 2 | — | 待查 |
| 7 | 分卷计数(0不分卷，1-10表示第几个分卷) | N | 2 | — | 待查 |
| 8 | 成品钢卷号(卷取机后面的位置上，卷子才有这个值) | C | 20 | — | 待查 |
| 9 | 备用 | C | 12 | — | 协议占位 |
### 一级跟踪 · `CGL2_L1TrackingImage`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | — | 发送时间与入库时间关系待查 |
| 3 | 原料钢卷号 | C | 20 | `pos_realtime_knife.coil_no_tag` | 仅气刀位置可对照，索引待查 |
| 4 | 颜色号(0无效，1-10有效） | N | 2 | — | 待查 |
| 5 | 原料卷头部越过这个位置的长度mm | N | 8 | `pos_realtime_knife.length` | 仅气刀位置可对照，索引待查 |
### 一级焊缝跟踪 · `CGL2_L1CoilsInLine`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间yyyyMMddHHmmss | C | 14 | — | 发送时间与入库时间关系待查 |
| 3 | 原料钢卷号 | C | 20 | `Coil_product_info.coil_no` | 仅作卷号关联，不代表原报文入库 |
| 4 | 颜色号(1-10有效） | N | 2 | — | 待查 |
| 5 | 原料卷头部越过焊机的长度mm | N | 8 | — | 各自相对焊机或检测仪计长 |
| 6 | 原料卷头部越过WSD1置的长度mm | — | 8 | — | 各自相对焊机或检测仪计长 |
| 7 | 原料卷头部越过WSD2的长度mm | — | 8 | — | 各自相对焊机或检测仪计长 |
| 8 | 原料卷头部越过WSD3的长度mm | — | 8 | — | 各自相对焊机或检测仪计长 |
| 9 | 原料卷头部越过WSD4的长度mm | — | 8 | — | 各自相对焊机或检测仪计长 |
| 10 | 原料卷头部越过WSD5的长度mm | — | 8 | — | 各自相对焊机或检测仪计长 |
### 钢卷测厚仪实时值 · `CGL2_CoilThickness`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间 | C | 14 | — | 发送时间与入库时间关系待查 |
| 3 | 当前位置原料卷号 | C | 20 | `Coil_product_info.coil_no` | 仅作卷号关联，不代表原报文入库 |
| 4 | 钢卷实时厚度值,um | N | 4 | — | 实测基板厚度，不以产品规格代替 |
| 5 | 原料卷长度越过设备长度值,mm | N | 8 | — | 待查 |
### 锌层测厚仪实时值 · `CGL2_ZnThickness`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间 | C | 14 | `Zn_thickness_L2.time` | 项目记录时间，是否等于发送时间待核 |
| 3 | 测哪一个表面，0下，1上 | N | 1 | `Zn_thickness_L2.surface` | 项目，0 下 1 上 |
| 4 | 测量点往那边偏，0操作侧，1传动侧 | N | 1 | `Zn_thickness_L2.direction` | 项目，0 操作侧 1 传动侧 |
| 5 | 测量点距离带钢中心偏移量，mm | N | 6 | `Zn_thickness_L2.offset_center` | 项目，距中心绝对值 |
| 6 | 当前位置原料卷号 | C | 20 | `Zn_thickness_L2.coil_no_tag` | 项目，限定同卷次 |
| 7 | 原料卷长度越过设备长度值,mm | N | 8 | `Zn_thickness_L2.length` | 项目，沿带钢纵向 |
| 8 | 锌层厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 项目，mg/m² |
### 锌层测厚仪统计结果 · `CGL2_ZnThicknessStatic`

| 行 | 原始字段 | 类型 | 字节 | 表.字段或可用原料 | 证据与限制 |
|---|---|---|---|---|---|
| 2 | 发送时间 | C | 14 | — | 发送时间与入库时间关系待查 |
| 3 | 测哪一个表面，0下，1上 | N | 1 | `Zn_thickness_L2.surface` | 统计表待查，原始测点仅供复算 |
| 4 | 当前位置原料卷号 | C | 20 | `Zn_thickness_L2.coil_no_tag` | 统计表待查，原始测点仅供复算 |
| 5 | 带钢开始位置长度,mm | N | 8 | `Zn_thickness_L2.length` | 统计表待查，原始测点仅供复算 |
| 6 | 带钢结束位置长度,mm | N | 8 | `Zn_thickness_L2.length` | 统计表待查，原始测点仅供复算 |
| 7 | 锌层平均厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 统计表待查，原始测点仅供复算 |
| 8 | 锌层最小厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 统计表待查，原始测点仅供复算 |
| 9 | 锌层最大厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 统计表待查，原始测点仅供复算 |
| 10 | 锌层操作侧平均厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 统计表待查，原始测点仅供复算 |
| 11 | 锌层中部平均厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 统计表待查，原始测点仅供复算 |
| 12 | 锌层传动侧平均厚度,mg/m2 | N | 8 | `Zn_thickness_L2.pv` | 统计表待查，原始测点仅供复算 |
| 13 | 总计消耗锌重量,mg | N | 10 | — | 累计耗锌需另核积分口径 |

### 机组59个位置定义

以下为二级跟踪数组的索引字典。鞍座标志空白沿用原表。库内对应标签或独立字段待查。

| 行 | 位置号 | 名称 | 鞍座标志 |
|---|---|---|---|
| 2 | 0 | 入口1号鞍座 | 1 |
| 3 | 1 | 入口2号鞍座 | 1 |
| 4 | 2 | 入口3号鞍座 | 1 |
| 5 | 3 | 入口4号鞍座 | 1 |
| 6 | 4 | 入口5号鞍座 | 1 |
| 7 | 5 | 入口6号鞍座 | 1 |
| 8 | 6 | 入口7号鞍座 | 1 |
| 9 | 7 | 入口1号十字鞍座 | 1 |
| 10 | 8 | 入口十字鞍座等待位 | — |
| 11 | 9 | 入口2号十字鞍座 | 1 |
| 12 | 10 | 入口1号地辊鞍座 | 1 |
| 13 | 11 | 入口2号地辊鞍座 | 1 |
| 14 | 12 | 开卷机1等待位 | — |
| 15 | 13 | 开卷机2等待位 | — |
| 16 | 14 | 开卷机1 | — |
| 17 | 15 | 开卷机2 | — |
| 18 | 16 | 焊机 | — |
| 19 | 17 | 入口活套入口 | — |
| 20 | 18 | 入口活套内部1 | — |
| 21 | 19 | 入口活套内部2 | — |
| 22 | 20 | 入口活套内部3 | — |
| 23 | 21 | 入口活套出口 | — |
| 24 | 22 | 清洗段 | — |
| 25 | 23 | 加热炉入口 | — |
| 26 | 24 | 加热一段 | — |
| 27 | 25 | 预氧化段 | — |
| 28 | 26 | 加热二段 | — |
| 29 | 27 | 均热段 | — |
| 30 | 28 | 冷却段 | — |
| 31 | 29 | 锌锅 | — |
| 32 | 30 | 水淬 | — |
| 33 | 31 | 中间活套入口 | — |
| 34 | 32 | 中间活套内部1 | — |
| 35 | 33 | 中间活套内部2 | — |
| 36 | 34 | 中间活套内部3 | — |
| 37 | 35 | 中间活套出口 | — |
| 38 | 36 | 平整机 | — |
| 39 | 37 | 拉矫机 | — |
| 40 | 38 | 后处理段 | — |
| 41 | 39 | 出口活套入口 | — |
| 42 | 40 | 出口活套内部1 | — |
| 43 | 41 | 出口活套内部2 | — |
| 44 | 42 | 出口活套内部3 | — |
| 45 | 43 | 出口活套出口 | — |
| 46 | 44 | 圆盘剪 | — |
| 47 | 45 | 测厚仪 | — |
| 48 | 46 | 涂油机 | — |
| 49 | 47 | 出口剪 | — |
| 50 | 48 | 卷取机1 | — |
| 51 | 49 | 卷取机2 | — |
| 52 | 50 | 卷取机1下卷 | — |
| 53 | 51 | 卷取机2下卷 | — |
| 54 | 52 | 出口1号十字鞍座 | 1 |
| 55 | 53 | 出口十字鞍座等待位 | — |
| 56 | 54 | 出口2号十字鞍座 | 1 |
| 57 | 55 | 称重鞍座 | 1 |
| 58 | 56 | 打捆鞍座 | 1 |
| 59 | 57 | 贴标鞍座 | 1 |
| 60 | 58 | 包装交接鞍座 | 1 |

## 复核方法

在选中 `LZJK_CGL2` 后逐条执行。先核大小写、Tag 和 Field，再对照指定工位样本。历史查询用项目已有样卷的 UTC 时间窗，超出保留期时需改用有数据的时段。

```sql
SHOW MEASUREMENTS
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
