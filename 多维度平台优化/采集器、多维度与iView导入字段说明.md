# 采集器、多维度与 iView 导入字段说明

以 CP1 的 **[中央段速度实际值](obsidian://zn-source?id=x3Hspeed)** 为例，从采集器读取 [DB193.DBD24](obsidian://zn-source?id=x3Bspeed)，经多维度换算后挂到生产计划树，再通过 [aygg_plan](obsidian://zn-source?id=x6Hspeed) 转发给 iView。

> 点击**字段名**选中 Excel 表头，点击**示例值**选中实际单元格。“留空”也可点击。同一个值在不同表里分别链接到各自的单元格。

建议每台采集器导出一个工作簿，分「任务」和「点位」两张表，按机组代码、PLC 代码和原主题关联。公共字段只维护一次，各平台按现有表头生成导入文件。

## 1. 确定点位所属的任务

| 采集器任务 | 多维度消息 | 取值规则 |
| --- | --- | --- |
| [任务名](obsidian://zn-source?id=x1A) [总览](obsidian://zn-source?id=x1Aspeed) | [消息名](obsidian://zn-source?id=x2A) [中央段-总览](obsidian://zn-source?id=x2Aspeed) | PLC 名称与任务名用短横线连接。 |
| [主题](obsidian://zn-source?id=x1B) [plc2-mpsp/overview](obsidian://zn-source?id=x1Bspeed) | [主题](obsidian://zn-source?id=x2B) [cp1/plc2-mpsp/overview](obsidian://zn-source?id=x2Bspeed) | 在原主题前加机组代码。 |
| [消息格式](obsidian://zn-source?id=x1C) [字典格式](obsidian://zn-source?id=x1Cspeed) | [消息格式](obsidian://zn-source?id=x2C) [字典格式](obsidian://zn-source?id=x2Cspeed) | 直接沿用。 |
| [扫描周期(ms)](obsidian://zn-source?id=x1E) [1000](obsidian://zn-source?id=x1Espeed) | [周期(ms)](obsidian://zn-source?id=x2F) [1000](obsidian://zn-source?id=x2Fspeed) | 保持毫秒数不变。 |
| [任务类型](obsidian://zn-source?id=x1D) [周期](obsidian://zn-source?id=x1Dspeed) | [消息类型](obsidian://zn-source?id=x2D) [周期(列存)](obsidian://zn-source?id=x2Dspeed) | 周期、事件用列存，变化用行存。 |
| — | [存储表名](obsidian://zn-source?id=x2L) [cp1_plc2_mpsp_overview](obsidian://zn-source?id=x2Lspeed) | 将多维度 [主题](obsidian://zn-source?id=x2B) 中的斜杠和短横线替换为下划线。 |

- **采集器单独维护**　[初始发送](obsidian://zn-source?id=x1F) [留空](obsidian://zn-source?id=x1Fspeed)、[回写](obsidian://zn-source?id=x1G) [留空](obsidian://zn-source?id=x1Gspeed)、[状态](obsidian://zn-source?id=x1H) [采集中](obsidian://zn-source?id=x1Hspeed)。
- **多维度消息设置**　[处理方式](obsidian://zn-source?id=x2E) [直通](obsidian://zn-source?id=x2Espeed)、[消息转发](obsidian://zn-source?id=x2G) [否](obsidian://zn-source?id=x2Gspeed)、[带时间戳](obsidian://zn-source?id=x2H) [是](obsidian://zn-source?id=x2Hspeed)、[转发格式](obsidian://zn-source?id=x2I) [键值对](obsidian://zn-source?id=x2Ispeed)。此处的转发开关与树节点转发任务分开配置。
- **多维度存储设置**　[存时序库](obsidian://zn-source?id=x2J) [是](obsidian://zn-source?id=x2Jspeed)、[保存时长](obsidian://zn-source?id=x2K) [10年](obsidian://zn-source?id=x2Kspeed)。

## 2. 从采集器读取速度，在多维度换算

| 采集器点位 | 多维度点位 | 取值规则 |
| --- | --- | --- |
| [位号](obsidian://zn-source?id=x3A) [center_speed_pv](obsidian://zn-source?id=x3Aspeed) | [位号](obsidian://zn-source?id=x4B) [center_speed_pv](obsidian://zn-source?id=x4Bspeed) | 位号原样保留。 |
| [名称](obsidian://zn-source?id=x3H) [中央段速度实际值](obsidian://zn-source?id=x3Hspeed) | [名称](obsidian://zn-source?id=x4C) [中央段速度实际值](obsidian://zn-source?id=x4Cspeed) | 沿用名称，[描述](obsidian://zn-source?id=x3G) [中央段速度实际值](obsidian://zn-source?id=x3Gspeed) 可另存补充说明。 |
| [单位](obsidian://zn-source?id=x3J) [m/min](obsidian://zn-source?id=x3Jspeed) | [单位](obsidian://zn-source?id=x4I) [m/min](obsidian://zn-source?id=x4Ispeed) | 保持换算后的单位一致。 |
| [类型](obsidian://zn-source?id=x3C) [REAL](obsidian://zn-source?id=x3Cspeed) | [值类型](obsidian://zn-source?id=x4H) [float](obsidian://zn-source?id=x4Hspeed) | 按 PLC 类型映射。带脚本的 short、int 提升为 float。 |
| [计算脚本](obsidian://zn-source?id=x3O) [留空](obsidian://zn-source?id=x3Ospeed) | [计算脚本](obsidian://zn-source?id=x4K) [return center_speed_pv*60;](obsidian://zn-source?id=x4Kspeed) | 按换算规则将速度乘以 60，只执行一次。 |
| [唯一键](obsidian://zn-source?id=x3N) [留空](obsidian://zn-source?id=x3Nspeed) | [唯一键](obsidian://zn-source?id=x4F) [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x4Fspeed) | 按机组代码、PLC 代码、主题名和位号拼接，特殊字符转为下划线，连续下划线合并。 |
| [筛选条件](obsidian://zn-source?id=x3E) [留空](obsidian://zn-source?id=x3Espeed) | [筛选条件](obsidian://zn-source?id=x4G) [留空](obsidian://zn-source?id=x4Gspeed) | 分开配置，避免重复筛选。 |

- **采集器读取设置**　[地址](obsidian://zn-source?id=x3B) [DB193.DBD24](obsidian://zn-source?id=x3Bspeed)、[触发条件](obsidian://zn-source?id=x3D) [留空](obsidian://zn-source?id=x3Dspeed)、[启用](obsidian://zn-source?id=x3F) [是](obsidian://zn-source?id=x3Fspeed)。
- **多维度点位设置**　[虚拟点](obsidian://zn-source?id=x4D) [留空](obsidian://zn-source?id=x4Dspeed)、[忽略存储](obsidian://zn-source?id=x4E) [留空](obsidian://zn-source?id=x4Espeed)、[图纸位号](obsidian://zn-source?id=x4J) [留空](obsidian://zn-source?id=x4Jspeed)。

## 3. 将同一个点挂到生产计划树，再导出到 iView

树节点的 [类型](obsidian://zn-source?id=x5A) 为 [数据点](obsidian://zn-source?id=x5Aspeed)。建议只导出所选转发任务包含的数据点，跳过目录。**唯一键标识点位，路径表示它挂在树上的位置。**

| 生产计划树或转发任务 | iView 测点 | 取值规则 |
| --- | --- | --- |
| [唯一键](obsidian://zn-source?id=x5D) [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x5Dspeed) | [变量代码](obsidian://zn-source?id=x6B) [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x6Bspeed) | 树和 iView 都沿用多维度 [唯一键](obsidian://zn-source?id=x4F)。 |
| [路径](obsidian://zn-source?id=x5C) [/aygg_plan/cp1/base/center_speed_pv](obsidian://zn-source?id=x5Cspeed) | [测点代码](obsidian://zn-source?id=x6I) [/aygg_plan/cp1/base/center_speed_pv](obsidian://zn-source?id=x6Ispeed) | 复制完整路径，保留开头的斜杠。 |
| 树节点转发任务的主题 | [消息主题](obsidian://zn-source?id=x6H) [aygg_plan](obsidian://zn-source?id=x6Hspeed) | 取转发配置，不能套用采集器的 [plc2-mpsp/overview](obsidian://zn-source?id=x1Bspeed)。 |
| [路径](obsidian://zn-source?id=x5C) 中的机组和分类 | [测点分组](obsidian://zn-source?id=x6A) [cp1_base](obsidian://zn-source?id=x6Aspeed) | 用下划线连接并转小写。 |
| [名称](obsidian://zn-source?id=x5B) [中央段速度实际值](obsidian://zn-source?id=x5Bspeed) | [变量名称](obsidian://zn-source?id=x6C) [中央段速度实际值](obsidian://zn-source?id=x6Cspeed) | 名称一致。 |
| [单位](obsidian://zn-source?id=x5E) [m/min](obsidian://zn-source?id=x5Espeed) | [单位](obsidian://zn-source?id=x6K) [m/min](obsidian://zn-source?id=x6Kspeed) | 单位一致，不重复换算。 |
| 访问权限和转发数据类型 | [测点类型](obsidian://zn-source?id=x6D) [只读](obsidian://zn-source?id=x6Dspeed)、[值类型](obsidian://zn-source?id=x6E) [number](obsidian://zn-source?id=x6Espeed) | 非数值点按实际类型匹配。 |

本例的 [位号](obsidian://zn-source?id=x6J) [留空](obsidian://zn-source?id=x6Jspeed)、[预览值](obsidian://zn-source?id=x6F) [留空](obsidian://zn-source?id=x6Fspeed)、[默认值](obsidian://zn-source?id=x6G) [留空](obsidian://zn-source?id=x6Gspeed)、[是否覆盖数据](obsidian://zn-source?id=x6M) [留空](obsidian://zn-source?id=x6Mspeed)。[备注](obsidian://zn-source?id=x6L) 按需填写，模板当前值为“[备注](obsidian://zn-source?id=x6Lspeed)”。

## 4. 批量导入与删除

- 建议支持整台采集器导入，树结构单次至少容纳 7,918 个点。导入前检查任务关联、[唯一键](obsidian://zn-source?id=x5D) 冲突和 [路径](obsidian://zn-source?id=x5C) 重复。
- 多选删除时显示所选点数及关联的转发任务，确认后再删除。

原始建议见 [[多维度平台优化]]。
