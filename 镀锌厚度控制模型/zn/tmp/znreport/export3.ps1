$ErrorActionPreference='Stop'
$word=New-Object -ComObject Word.Application
$word.Visible=$false
$word.DisplayAlerts=0
try{
$doc=$word.Documents.Open((Resolve-Path .\镀锌控制模型工作汇报（来源跳转版）.docx).Path,$false,$true)
$doc.ExportAsFixedFormat((Join-Path $PWD '镀锌控制模型工作汇报（来源跳转版）.pdf'),17)
$doc.Close(0)
}finally{$word.Quit()}


