// 只注册当前库的出处协议，不监听笔记变化。URI 只能选择定位表中已登记的来源。
const { Plugin, Notice } = require('obsidian');
const { execFile } = require('child_process');
const path = require('path');
const fs = require('fs/promises');

// Office 被对话框阻塞时限制辅助进程的等待时间，不关闭用户的 Office。
const OFFICE_TIMEOUT_MS = 30000;

module.exports = class ZincSource extends Plugin {
    onload() {
        const dir = path.join(this.app.vault.adapter.getBasePath(), this.manifest.dir);
        // 缓存首次点击的读取任务，连点时共享一次读取。读取失败后允许下次重试。
        let targets;
        let unloaded = false;
        let activeOfficeId;
        let pendingOfficeId;
        this.register(() => {
            unloaded = true;
            pendingOfficeId = undefined;
        });

        // 每次只运行一个定位进程。忙时仅保留最后点击的目标，避免积压过时的跳转。
        const openOffice = id => {
            if (activeOfficeId) {
                pendingOfficeId = id === activeOfficeId ? undefined : id;
                return;
            }
            activeOfficeId = id;
            const excel = id.startsWith('x');
            const args = ['-NoProfile', '-NonInteractive', '-File', path.join(dir, excel ? 'locate-excel.ps1' : 'locate.ps1'), '-Id', id];
            execFile('C:\\Program Files\\PowerShell\\7\\pwsh.exe', args,
                { windowsHide: true, timeout: OFFICE_TIMEOUT_MS }, error => {
                    activeOfficeId = undefined;
                    if (unloaded) return;
                    if (error) new Notice(error.killed ? 'Office 定位超时，请检查是否有待处理的对话框。'
                        : excel ? 'Excel 定位失败，请检查模板路径、工作表、表头和示例行是否存在且唯一。'
                        : '出处定位失败，请检查原文件路径和段落内容。', 6500);
                    const next = pendingOfficeId;
                    pendingOfficeId = undefined;
                    if (next) openOffice(next);
                });
        };

        this.registerObsidianProtocolHandler('zn-source', async ({ id }) => {
            if (typeof id === 'string' && /^x(?:[1-9][A-Z](?:speed|status|blast|entry|exit)?|0[A-C](?:collector)?)$/.test(id)) return openOffice(id);
            if (typeof id !== 'string' || !/^(?:d\d+p\d+|web\d+)$/.test(id)) return;
            let entries;
            try {
                targets ??= fs.readFile(path.join(dir, 'targets.json'), 'utf8').then(JSON.parse);
                entries = await targets;
            } catch {
                targets = undefined;
                if (!unloaded) new Notice('读取镀锌资料定位表失败。');
                return;
            }
            if (unloaded) return;
            if (!Object.hasOwn(entries, id)) {
                new Notice('未找到对应的镀锌资料');
                return;
            }
            const { pdf, web } = entries[id];
            if (pdf || web) {
                // 仅打开定位表中固定的 PDF 页或网页原句，避免默认浏览器丢失文本定位。
                pendingOfficeId = undefined;
                execFile('C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
                    [pdf || web], { windowsHide: false }, error => {
                        if (error && !unloaded) new Notice('无法打开出处，请检查 Edge 和来源地址。');
                    });
                return;
            }
            openOffice(id);
        });
    }
};

