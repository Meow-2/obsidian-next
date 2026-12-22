# 多 PLC 采集器任务与点位合并导出及多维度批量导入方案

以 CP1 为例，假设一台采集器同时连接入口段、中央段和出口段三个 PLC。建议每台采集器导出一个 Excel 文件，包含以下两张工作表。

## Sheet 1　任务配置

每个任务一行。新增的 **PLC 名称**取自采集器的 PLC 连接名称，用来说明任务属于哪个 PLC。任务名可以重复，**完整主题在同一台采集器内必须唯一**。

| [PLC 名称](obsidian://zn-source?id=x8A) | [任务名](obsidian://zn-source?id=x8B) | [主题](obsidian://zn-source?id=x8C) | [消息格式](obsidian://zn-source?id=x8D) | [扫描周期(ms)](obsidian://zn-source?id=x8E) |
| --- | --- | --- | --- | --- |
| [入口段](obsidian://zn-source?id=x8Aentry) | [总览](obsidian://zn-source?id=x8Bentry) | [plc1-mese/overview](obsidian://zn-source?id=x8Centry) | [字典格式](obsidian://zn-source?id=x8Dentry) | [1000](obsidian://zn-source?id=x8Eentry) |
| [中央段](obsidian://zn-source?id=x8Aspeed) | [总览](obsidian://zn-source?id=x8Bspeed) | [plc2-mpsp/overview](obsidian://zn-source?id=x8Cspeed) | [字典格式](obsidian://zn-source?id=x8Dspeed) | [1000](obsidian://zn-source?id=x8Espeed) |
| [中央段](obsidian://zn-source?id=x8Ablast) | [抛丸机](obsidian://zn-source?id=x8Bblast) | [plc2-mpsp/bls](obsidian://zn-source?id=x8Cblast) | [字典格式](obsidian://zn-source?id=x8Dblast) | [1000](obsidian://zn-source?id=x8Eblast) |
| [出口段](obsidian://zn-source?id=x8Aexit) | [总览](obsidian://zn-source?id=x8Bexit) | [plc3-mxsx/overview](obsidian://zn-source?id=x8Cexit) | [字典格式](obsidian://zn-source?id=x8Dexit) | [1000](obsidian://zn-source?id=x8Eexit) |

## Sheet 2　点位配置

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

> 表格中的链接指向合表示例工作簿。现有导入模板的字段对照见 [[采集器、多维度与iView导入字段说明]]。
