$ErrorActionPreference='Stop'
$w=New-Object -ComObject Word.Application
$w.Visible=$false
$w.DisplayAlerts=0
try{
foreach($f in Get-ChildItem '镀锌控制模型完整对话/*.docx'){
$d=$w.Documents.Open($f.FullName,$false,$true)
$bad=@($d.Hyperlinks | ForEach-Object {if($_.Address -and !(Test-Path -LiteralPath $_.Address)){$_.Address}})
Write-Output "$($f.Name) links=$($d.Hyperlinks.Count) bad=$($bad.Count)"
$d.ExportAsFixedFormat((Join-Path $PWD ('tmp/znreport/full'+$f.Name.Substring(0,2)+'.pdf')),17)
$d.Close(0)
}
}finally{$w.Quit()}

