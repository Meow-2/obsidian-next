// 当前库专用的出处跳转。URI 只能选取本地表中的固定条目，不接收外部路径或命令。
const { Plugin, Notice } = require('obsidian');
const { execFile } = require('child_process');
const path = require('path');
const fs = require('fs');

module.exports = class ZincSource extends Plugin {
    onload() {
        const dir = path.join(this.app.vault.adapter.getBasePath(), this.manifest.dir);
        const targets = JSON.parse(fs.readFileSync(path.join(dir, 'targets.json'), 'utf8'));
        this.registerObsidianProtocolHandler('zn-source', ({ id }) => {
            if (typeof id !== 'string' || !/^d\d+p\d+$/.test(id) || !Object.hasOwn(targets, id)) {
                new Notice('未找到对应的镀锌资料');
                return;
            }
            const { pdf } = targets[id];
            // Edge 的 PDF 阅读器以文件物理页码定位。Word 按原文片段定位。
            const program = pdf
                ? 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe'
                : 'C:\\Program Files\\PowerShell\\7\\pwsh.exe';
            const args = pdf ? [pdf] : [
                '-NoProfile', '-NonInteractive', '-File', path.join(dir, 'locate.ps1'), '-Id', id
            ];
            execFile(program, args, { windowsHide: true }, error => {
                if (error) new Notice('出处定位失败，请检查原文件路径和段落内容。', 6500);
            });
        });
    }
};
