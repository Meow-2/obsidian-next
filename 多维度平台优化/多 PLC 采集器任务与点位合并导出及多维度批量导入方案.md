# 多 PLC 采集器任务与点位合并导出及多维度批量导入方案

多维度按 **采集器 → 消息 → 点位** 管理配置。建议先在多维度选定一台采集器，再一次导入它所连接的各个 PLC 的任务和点位。

## 导入前先确认采集器

以多维度页面上的 CP1 采集器为例。以下三项在平台上维护一次，整份工作簿共用。

| 平台字段 | 页面示例值 | 用途 |
| --- | --- | --- |
| 名称 | 1#常化酸洗CP1采集器 | 确认本次导入的所有消息挂在哪台采集器下。 |
| 类型 | 自研PLC | 核对采集器类型。 |
| 管理地址 | `http://172.16.202.12:1888` | 核对采集器管理服务地址，与各 PLC 的连接地址分开。 |

[[多维度采集器配置示例.png|查看多维度采集器页面截图]]

## 一台采集器导出一个工作簿

假设这台采集器连接入口段、中央段和出口段三个 PLC。工作簿保留以下两张表，无需逐行填写采集器信息。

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

## 导入后，点位挂在哪里？

以中央段速度实际值为例，导入后的层级为 **1#常化酸洗CP1采集器 → 中央段-总览 → 中央段速度实际值**。

1. 在本工作簿内，用点位的「所属主题」匹配任务的「主题」，两边都用原值 `plc2-mpsp/overview`。
2. 在选定的采集器下生成消息“中央段-总览”。按现有转换规则，消息主题加上机组前缀，得到 `cp1/plc2-mpsp/overview`。
3. 将匹配到的点位挂到该消息下。若任务表中主题重复、任一表主题为空或点位找不到对应任务，导入前提示工作表和行号。

> 表格中的链接指向合表示例工作簿。现有导入模板的字段对照见 [[采集器、多维度与iView导入字段说明]]。
