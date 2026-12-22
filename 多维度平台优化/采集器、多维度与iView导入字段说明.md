# 采集器、多维度与 iView 导入字段说明

建议每台采集器导出一个工作簿，分为「任务」和「点位」两张表，按机组代码、PLC 代码和原主题关联。公共字段只维护一次，各平台按现有模板生成导入文件。

> 点击字段名可在 Excel 中选中对应表头。示例取自 CP1 中央段总览和生产计划树。左列是目标字段，右列是取值来源。

## 1. 采集器 → 多维度

### 任务主题

| 多维度字段 | 采集器来源与取值规则 |
| --- | --- |
| [消息格式](obsidian://zn-source?id=x2C)、[周期(ms)](obsidian://zn-source?id=x2F) | 分别沿用 [消息格式](obsidian://zn-source?id=x1C) 和 [扫描周期(ms)](obsidian://zn-source?id=x1E)，周期数值保持不变。 |
| [消息名](obsidian://zn-source?id=x2A) | PLC 名称加短横线和 [任务名](obsidian://zn-source?id=x1A)，如 `中央段-总览`。 |
| [主题](obsidian://zn-source?id=x2B) | 在原 [主题](obsidian://zn-source?id=x1B) 前加机组代码，`plc2-mpsp/overview` 变为 `cp1/plc2-mpsp/overview`。 |
| [消息类型](obsidian://zn-source?id=x2D) | 按 [任务类型](obsidian://zn-source?id=x1D) 映射为「周期(列存)」「变化(行存)」或「事件(列存)」。 |
| [存储表名](obsidian://zn-source?id=x2L) | 将多维度 [主题](obsidian://zn-source?id=x2B) 中的斜杠和短横线换成下划线，如 `cp1_plc2_mpsp_overview`。 |
| [处理方式](obsidian://zn-source?id=x2E)、[消息转发](obsidian://zn-source?id=x2G)、[带时间戳](obsidian://zn-source?id=x2H)、[转发格式](obsidian://zn-source?id=x2I) | 多维度当前默认依次为直通、否、是、键值对。树节点转发任务另行配置。 |
| [存时序库](obsidian://zn-source?id=x2J)、[保存时长](obsidian://zn-source?id=x2K) | 多维度当前默认存时序库，保存 10 年。采集器的 [初始发送](obsidian://zn-source?id=x1F)、[回写](obsidian://zn-source?id=x1G) 和 [状态](obsidian://zn-source?id=x1H) 单独维护。 |

### 主题下的点位

| 多维度字段 | 采集器来源与取值规则 |
| --- | --- |
| [位号](obsidian://zn-source?id=x4B)、[名称](obsidian://zn-source?id=x4C)、[单位](obsidian://zn-source?id=x4I) | 直接沿用 [位号](obsidian://zn-source?id=x3A)、[名称](obsidian://zn-source?id=x3H)、[单位](obsidian://zn-source?id=x3J)。[描述](obsidian://zn-source?id=x3G) 保留补充说明。 |
| [唯一键](obsidian://zn-source?id=x4F) | 按「机组代码_PLC代码_主题名_位号」生成，特殊字符换成下划线，连续下划线合并。查重后供树节点复用。 |
| [值类型](obsidian://zn-source?id=x4H) | 按 PLC [类型](obsidian://zn-source?id=x3C) 转换，如 `REAL → float`、`INT → short`。带计算脚本的 `short`、`int` 提升为 `float`。 |
| [计算脚本](obsidian://zn-source?id=x4K) | 取点位换算规则，只执行一次。本例将速度乘以 60，单位为 `m/min`。 |
| [虚拟点](obsidian://zn-source?id=x4D)、[忽略存储](obsidian://zn-source?id=x4E)、[图纸位号](obsidian://zn-source?id=x4J) | 当前多维度输出留空，按需配置。[地址](obsidian://zn-source?id=x3B)、[触发条件](obsidian://zn-source?id=x3D)、[启用](obsidian://zn-source?id=x3F) 由采集器维护。 |
| [筛选条件](obsidian://zn-source?id=x4G) | 与采集器 [筛选条件](obsidian://zn-source?id=x3E) 分开配置，避免重复筛选。 |

## 2. 多维度树 → iView

建议从树节点选择转发任务，按 [类型](obsidian://zn-source?id=x5A) 只导出数据点，跳过目录。以「中央段速度实际值」为例。

| iView 字段 | 树节点或转发任务来源 | 示例 |
| --- | --- | --- |
| [变量代码](obsidian://zn-source?id=x6B) | 取树上 [唯一键](obsidian://zn-source?id=x5D)，沿用多维度 [唯一键](obsidian://zn-source?id=x4F) | `cp1_plc2_mpsp_overview_center_speed_pv` |
| [测点代码](obsidian://zn-source?id=x6I) | 取完整 [路径](obsidian://zn-source?id=x5C)，保留开头的斜杠 | `/aygg_plan/cp1/base/center_speed_pv` |
| [消息主题](obsidian://zn-source?id=x6H) | 取转发任务的主题，不能套用采集 [主题](obsidian://zn-source?id=x1B) | `aygg_plan` |
| [测点分组](obsidian://zn-source?id=x6A) | 取 [路径](obsidian://zn-source?id=x5C) 中的机组和分类代码，用下划线连接并转小写 | `cp1_base` |
| [变量名称](obsidian://zn-source?id=x6C)、[单位](obsidian://zn-source?id=x6K) | 分别取树上 [名称](obsidian://zn-source?id=x5B) 和 [单位](obsidian://zn-source?id=x5E) | 中央段速度实际值、`m/min` |
| [测点类型](obsidian://zn-source?id=x6D)、[值类型](obsidian://zn-source?id=x6E) | 按访问权限和转发值类型填写，非数值点需另行匹配 | 只读、`number` |
| [位号](obsidian://zn-source?id=x6J)、[预览值](obsidian://zn-source?id=x6F)、[默认值](obsidian://zn-source?id=x6G)、[是否覆盖数据](obsidian://zn-source?id=x6M) | 本例均留空 | [备注](obsidian://zn-source?id=x6L) 按需填写 |

## 3. 批量导入与删除

- 建议支持整台采集器导入，树结构单次至少容纳 7,918 个点。导入前检查任务关联、[唯一键](obsidian://zn-source?id=x5D) 冲突和 [路径](obsidian://zn-source?id=x5C) 重复。
- 多选删除时显示所选点数及关联的转发任务，确认后再删除。

原始建议见 [[多维度平台优化]]。
