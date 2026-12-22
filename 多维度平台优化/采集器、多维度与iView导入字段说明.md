# 采集器、多维度与 iView 导入字段说明

以 CP1 的 **[中央段速度实际值](obsidian://zn-source?id=x3Hspeed)** 为例，沿采集器、多维度、生产计划树、iView 追踪同一个点位。

| 处理方式                                                                                                                                                                                                            | 填写原则                      |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------- |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span>   | 来源值原样使用，字段名可以不同。          |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | 由来源字段按规则生成，避免重复手填。        |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | 由所属平台或业务规则决定，可保留默认值或按需留空。 |

## 一台采集器连接多个 PLC，点位只按主题归属

以 CP1 为例，假设一台采集器同时连接入口段、中央段和出口段三个 PLC。建议每台采集器导出一个 Excel 文件，包含以下两张工作表。

### Sheet 1　任务配置

每个任务一行。新增的 **PLC 名称**取自采集器的 PLC 连接名称，用来说明任务属于哪个 PLC。任务名可以重复，**完整主题在同一台采集器内必须唯一**。

| [PLC 名称](obsidian://zn-source?id=x8A) | [任务名](obsidian://zn-source?id=x8B) | [主题](obsidian://zn-source?id=x8C) | [消息格式](obsidian://zn-source?id=x8D) | [扫描周期(ms)](obsidian://zn-source?id=x8E) |
| --- | --- | --- | --- | --- |
| [入口段](obsidian://zn-source?id=x8Aentry) | [总览](obsidian://zn-source?id=x8Bentry) | [plc1-mese/overview](obsidian://zn-source?id=x8Centry) | [字典格式](obsidian://zn-source?id=x8Dentry) | [1000](obsidian://zn-source?id=x8Eentry) |
| [中央段](obsidian://zn-source?id=x8Aspeed) | [总览](obsidian://zn-source?id=x8Bspeed) | [plc2-mpsp/overview](obsidian://zn-source?id=x8Cspeed) | [字典格式](obsidian://zn-source?id=x8Dspeed) | [1000](obsidian://zn-source?id=x8Espeed) |
| [中央段](obsidian://zn-source?id=x8Ablast) | [抛丸机](obsidian://zn-source?id=x8Bblast) | [plc2-mpsp/bls](obsidian://zn-source?id=x8Cblast) | [字典格式](obsidian://zn-source?id=x8Dblast) | [1000](obsidian://zn-source?id=x8Eblast) |
| [出口段](obsidian://zn-source?id=x8Aexit) | [总览](obsidian://zn-source?id=x8Bexit) | [plc3-mxsx/overview](obsidian://zn-source?id=x8Cexit) | [字典格式](obsidian://zn-source?id=x8Dexit) | [1000](obsidian://zn-source?id=x8Eexit) |

### Sheet 2　点位配置

每个点位一行。「所属主题」直接复制任务表里的完整「主题」。**点位表不填 PLC 名称，也不需要用 PLC 代码或任务名再匹配一次。**

| [所属主题](obsidian://zn-source?id=x9A) | [位号](obsidian://zn-source?id=x9B) | [名称](obsidian://zn-source?id=x9C) | [类型](obsidian://zn-source?id=x9D) |
| --- | --- | --- | --- |
| [plc1-mese/overview](obsidian://zn-source?id=x9Aentry) | [entry_status](obsidian://zn-source?id=x9Bentry) | [入口状态](obsidian://zn-source?id=x9Centry) | [INT](obsidian://zn-source?id=x9Dentry) |
| [plc2-mpsp/overview](obsidian://zn-source?id=x9Aspeed) | [center_speed_pv](obsidian://zn-source?id=x9Bspeed) | [中央段速度实际值](obsidian://zn-source?id=x9Cspeed) | [REAL](obsidian://zn-source?id=x9Dspeed) |
| [plc2-mpsp/overview](obsidian://zn-source?id=x9Astatus) | [center_status](obsidian://zn-source?id=x9Bstatus) | [中央段状态](obsidian://zn-source?id=x9Cstatus) | [INT](obsidian://zn-source?id=x9Dstatus) |
| [plc2-mpsp/bls](obsidian://zn-source?id=x9Ablast) | [chamber1_ramming_head1_current](obsidian://zn-source?id=x9Bblast) | [舱室1抛头1电流](obsidian://zn-source?id=x9Cblast) | [INT](obsidian://zn-source?id=x9Dblast) |
| [plc3-mxsx/overview](obsidian://zn-source?id=x9Aexit) | [exit_status](obsidian://zn-source?id=x9Bexit) | [出口状态](obsidian://zn-source?id=x9Cexit) | [INT](obsidian://zn-source?id=x9Dexit) |

三个 PLC 都有“总览”任务。入口状态按 `plc1-mese/overview` 归到入口段，出口状态按 `plc3-mxsx/overview` 归到出口段。中央段速度实际值和中央段状态共用 `plc2-mpsp/overview`，因此归到同一个任务。

建议多维度一次导入整个文件，先读取任务，再按主题分配点位。若任务表中的主题重复、任一表主题为空，或点位找不到对应任务，提示所在工作表和行号。

> 本节链接指向合表示例工作簿。下方字段对照表仍链接到现有导入模板。

## 1. 采集器任务 → 多维度消息

| 处理方式 | 采集器字段名 | 来源示例值 | 多维度字段名 | 目标示例值 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [消息格式](obsidian://zn-source?id=x1C) | [字典格式](obsidian://zn-source?id=x1Cspeed) | [消息格式](obsidian://zn-source?id=x2C) | [字典格式](obsidian://zn-source?id=x2Cspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [扫描周期(ms)](obsidian://zn-source?id=x1E) | [1000](obsidian://zn-source?id=x1Espeed) | [周期(ms)](obsidian://zn-source?id=x2F) | [1000](obsidian://zn-source?id=x2Fspeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [任务名](obsidian://zn-source?id=x1A) | [总览](obsidian://zn-source?id=x1Aspeed) | [消息名](obsidian://zn-source?id=x2A) | [中央段-总览](obsidian://zn-source?id=x2Aspeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [主题](obsidian://zn-source?id=x1B) | [plc2-mpsp/overview](obsidian://zn-source?id=x1Bspeed) | [主题](obsidian://zn-source?id=x2B) | [cp1/plc2-mpsp/overview](obsidian://zn-source?id=x2Bspeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [任务类型](obsidian://zn-source?id=x1D) | [周期](obsidian://zn-source?id=x1Dspeed) | [消息类型](obsidian://zn-source?id=x2D) | [周期(列存)](obsidian://zn-source?id=x2Dspeed) |

- **消息名和主题**。消息名用短横线连接 PLC 名称和任务名。主题在原主题前加机组代码和斜杠。
- **消息类型**。周期、事件用列存，变化用行存。

### 从多维度主题生成存储表名

| 处理方式 | 来源字段名 | 来源示例值 | 目标字段名 | 目标示例值 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [主题](obsidian://zn-source?id=x2B) | [cp1/plc2-mpsp/overview](obsidian://zn-source?id=x2Bspeed) | [存储表名](obsidian://zn-source?id=x2L) | [cp1_plc2_mpsp_overview](obsidian://zn-source?id=x2Lspeed) |

将完整主题中的斜杠和短横线替换为下划线。

### 各平台的任务设置

| 处理方式 | 所属模板 | 字段名 | 示例值 | 配置说明 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [初始发送](obsidian://zn-source?id=x1F) | [留空](obsidian://zn-source?id=x1Fspeed) | 按首次发送要求配置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [回写](obsidian://zn-source?id=x1G) | [留空](obsidian://zn-source?id=x1Gspeed) | 按回写需求配置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [状态](obsidian://zn-source?id=x1H) | [采集中](obsidian://zn-source?id=x1Hspeed) | 反映当前采集状态。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [处理方式](obsidian://zn-source?id=x2E) | [直通](obsidian://zn-source?id=x2Espeed) | 按消息处理方式设置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [消息转发](obsidian://zn-source?id=x2G) | [否](obsidian://zn-source?id=x2Gspeed) | 与树节点转发任务分开设置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [带时间戳](obsidian://zn-source?id=x2H) | [是](obsidian://zn-source?id=x2Hspeed) | 按时间戳要求设置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [转发格式](obsidian://zn-source?id=x2I) | [键值对](obsidian://zn-source?id=x2Ispeed) | 按转发报文格式设置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [存时序库](obsidian://zn-source?id=x2J) | [是](obsidian://zn-source?id=x2Jspeed) | 按存储需求设置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [保存时长](obsidian://zn-source?id=x2K) | [10年](obsidian://zn-source?id=x2Kspeed) | 按数据保留期限设置。 |

## 2. 采集器点位 → 多维度点位

| 处理方式 | 采集器字段名 | 来源示例值 | 多维度字段名 | 目标示例值 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [位号](obsidian://zn-source?id=x3A) | [center_speed_pv](obsidian://zn-source?id=x3Aspeed) | [位号](obsidian://zn-source?id=x4B) | [center_speed_pv](obsidian://zn-source?id=x4Bspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [名称](obsidian://zn-source?id=x3H) | [中央段速度实际值](obsidian://zn-source?id=x3Hspeed) | [名称](obsidian://zn-source?id=x4C) | [中央段速度实际值](obsidian://zn-source?id=x4Cspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [单位](obsidian://zn-source?id=x3J) | [m/min](obsidian://zn-source?id=x3Jspeed) | [单位](obsidian://zn-source?id=x4I) | [m/min](obsidian://zn-source?id=x4Ispeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [类型](obsidian://zn-source?id=x3C) | [REAL](obsidian://zn-source?id=x3Cspeed) | [值类型](obsidian://zn-source?id=x4H) | [float](obsidian://zn-source?id=x4Hspeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [唯一键](obsidian://zn-source?id=x3N) | [留空](obsidian://zn-source?id=x3Nspeed) | [唯一键](obsidian://zn-source?id=x4F) | [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x4Fspeed) |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | [计算脚本](obsidian://zn-source?id=x3O) | [留空](obsidian://zn-source?id=x3Ospeed) | [计算脚本](obsidian://zn-source?id=x4K) | [return center_speed_pv*60;](obsidian://zn-source?id=x4Kspeed) |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | [筛选条件](obsidian://zn-source?id=x3E) | [留空](obsidian://zn-source?id=x3Espeed) | [筛选条件](obsidian://zn-source?id=x4G) | [留空](obsidian://zn-source?id=x4Gspeed) |

- **值类型**按 PLC 类型映射。带计算脚本的 short、int 提升为 float。
- **唯一键**由机组代码、PLC 代码、主题名和位号拼接生成。特殊字符转为下划线，连续下划线合并。采集器此列可以留空。
- **计算脚本**取自点位换算规则。本例只在多维度将速度乘以 60，后续沿用结果和单位。
- **筛选条件**由两端分别配置，避免重复筛选。

### 各平台的点位设置

| 处理方式 | 所属模板 | 字段名 | 示例值 | 配置说明 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [地址](obsidian://zn-source?id=x3B) | [DB193.DBD24](obsidian://zn-source?id=x3Bspeed) | 取 PLC 点表中的读取地址。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [触发条件](obsidian://zn-source?id=x3D) | [留空](obsidian://zn-source?id=x3Dspeed) | 按采集触发规则配置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [启用](obsidian://zn-source?id=x3F) | [是](obsidian://zn-source?id=x3Fspeed) | 控制是否采集该点。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 采集器 | [描述](obsidian://zn-source?id=x3G) | [中央段速度实际值](obsidian://zn-source?id=x3Gspeed) | 本例与名称相同，可补充说明。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [虚拟点](obsidian://zn-source?id=x4D) | [留空](obsidian://zn-source?id=x4Dspeed) | 按虚拟点需求配置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [忽略存储](obsidian://zn-source?id=x4E) | [留空](obsidian://zn-source?id=x4Espeed) | 按存储策略配置。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 多维度 | [图纸位号](obsidian://zn-source?id=x4J) | [留空](obsidian://zn-source?id=x4Jspeed) | 按图纸标识填写。 |

## 3. 多维度点位 → 生产计划树

| 处理方式 | 多维度字段名 | 来源示例值 | 树节点字段名 | 目标示例值 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [唯一键](obsidian://zn-source?id=x4F) | [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x4Fspeed) | [唯一键](obsidian://zn-source?id=x5D) | [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x5Dspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [名称](obsidian://zn-source?id=x4C) | [中央段速度实际值](obsidian://zn-source?id=x4Cspeed) | [名称](obsidian://zn-source?id=x5B) | [中央段速度实际值](obsidian://zn-source?id=x5Bspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [单位](obsidian://zn-source?id=x4I) | [m/min](obsidian://zn-source?id=x4Ispeed) | [单位](obsidian://zn-source?id=x5E) | [m/min](obsidian://zn-source?id=x5Espeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [位号](obsidian://zn-source?id=x4B) | [center_speed_pv](obsidian://zn-source?id=x4Bspeed) | [路径](obsidian://zn-source?id=x5C) | [/aygg_plan/cp1/base/center_speed_pv](obsidian://zn-source?id=x5Cspeed) |

**唯一键标识点位，路径表示点位在树上的位置。** 本例在生产计划树根路径下依次拼接机组代码、分类代码和位号。导出时只选所需的数据点，跳过目录。

| 处理方式 | 所属模板 | 字段名 | 示例值 | 配置说明 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span> | 生产计划树 | [类型](obsidian://zn-source?id=x5A) | [数据点](obsidian://zn-source?id=x5Aspeed) | 区分目录和数据点。 |

## 4. 生产计划树 → iView

| 处理方式 | 树节点字段名 | 来源示例值 | iView字段名 | 目标示例值 |
| --- | --- | --- | --- | --- |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [唯一键](obsidian://zn-source?id=x5D) | [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x5Dspeed) | [变量代码](obsidian://zn-source?id=x6B) | [cp1_plc2_mpsp_overview_center_speed_pv](obsidian://zn-source?id=x6Bspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [路径](obsidian://zn-source?id=x5C) | [/aygg_plan/cp1/base/center_speed_pv](obsidian://zn-source?id=x5Cspeed) | [测点代码](obsidian://zn-source?id=x6I) | [/aygg_plan/cp1/base/center_speed_pv](obsidian://zn-source?id=x6Ispeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [名称](obsidian://zn-source?id=x5B) | [中央段速度实际值](obsidian://zn-source?id=x5Bspeed) | [变量名称](obsidian://zn-source?id=x6C) | [中央段速度实际值](obsidian://zn-source?id=x6Cspeed) |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span> | [单位](obsidian://zn-source?id=x5E) | [m/min](obsidian://zn-source?id=x5Espeed) | [单位](obsidian://zn-source?id=x6K) | [m/min](obsidian://zn-source?id=x6Kspeed) |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [路径](obsidian://zn-source?id=x5C) | [/aygg_plan/cp1/base/center_speed_pv](obsidian://zn-source?id=x5Cspeed) | [测点分组](obsidian://zn-source?id=x6A) | [cp1_base](obsidian://zn-source?id=x6Aspeed) |

- **测点代码**保留完整路径及开头的斜杠。**测点分组**取路径中的机组和分类代码，用下划线连接并转小写。
- **消息主题**直接取树节点转发任务的主题。它在平台上单独配置，与采集器主题分开维护。

| 处理方式                                                                                                                                                                                                            | iView 字段名                             | 示例值                                           | 取值来源                      |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------------------------------------------- | ------------------------- |
| <span style="background:rgba(var(--color-cyan-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">直接共用</span>   | [消息主题](obsidian://zn-source?id=x6H)   | [aygg_plan](obsidian://zn-source?id=x6Hspeed) | 原样使用已配置的转发任务主题。           |
| <span style="background:rgba(var(--color-purple-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">需要转换</span> | [值类型](obsidian://zn-source?id=x6E)    | [number](obsidian://zn-source?id=x6Espeed)    | 按转发数据类型映射。本例为数值，非数值点另行匹配。 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | [测点类型](obsidian://zn-source?id=x6D)   | [只读](obsidian://zn-source?id=x6Dspeed)        | 按访问权限设置。                  |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | [位号](obsidian://zn-source?id=x6J)     | [留空](obsidian://zn-source?id=x6Jspeed)        | 本例用测点代码定位，位号留空。           |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | [预览值](obsidian://zn-source?id=x6F)    | [留空](obsidian://zn-source?id=x6Fspeed)        | 按预览需求填写。                  |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | [默认值](obsidian://zn-source?id=x6G)    | [留空](obsidian://zn-source?id=x6Gspeed)        | 按业务默认值填写。                 |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | [是否覆盖数据](obsidian://zn-source?id=x6M) | [留空](obsidian://zn-source?id=x6Mspeed)        | 按导入覆盖策略设置。                |
| <span style="background:rgba(var(--color-blue-rgb),.12);color:var(--text-normal);font-size:.86em;font-weight:600;letter-spacing:.04em;padding:.14em .55em;border-radius:.34em;white-space:nowrap">单独配置</span>   | [备注](obsidian://zn-source?id=x6L)     | [备注](obsidian://zn-source?id=x6Lspeed)        | 按需补充说明。                   |

## 5. 批量导入与删除

- 建议支持整台采集器导入，树结构单次至少容纳 7,918 个点。导入前检查任务关联、[唯一键](obsidian://zn-source?id=x5D) 冲突和 [路径](obsidian://zn-source?id=x5C) 重复。
- 多选删除时显示所选点数及关联的转发任务，确认后再删除。

原始建议见 [[多维度平台优化]]。
