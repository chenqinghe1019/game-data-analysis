param([string]$Time,[string]$Enabled)
$ErrorActionPreference='Stop'
[Console]::OutputEncoding=[Text.Encoding]::UTF8
$name='Beite-LTV-Daily-0900'
$t=Get-ScheduledTask -TaskName $name
if($t.Actions.Count -ne 1 -or $t.Actions[0].Arguments.Trim('"') -ne (Join-Path $PSScriptRoot 'scheduled.py') -or $t.Triggers.Count -ne 1 -or $t.Triggers[0].DaysInterval -ne 1){throw '任务入口与预期不符'}
if($Time){
 if($Time -notmatch '^([01]\d|2[0-3]):[0-5]\d$' -or $Enabled -notin 'on','off' -or $t.State -eq 'Running'){throw '配置无效或任务执行中'}
 $start=[DateTime]::Today.Add([TimeSpan]::Parse($Time))
 if($start -le (Get-Date)){ $start=$start.AddDays(1) }
 if($Enabled -eq 'off'){Disable-ScheduledTask -TaskName $name|Out-Null}
 if(([datetime]$t.Triggers[0].StartBoundary).ToString('HH:mm') -ne $Time){
  Set-ScheduledTask -TaskName $name -Trigger (New-ScheduledTaskTrigger -Daily -At $start) -Description "下方了 LTV 日报 · 每日 $Time"|Out-Null
 }
 if($Enabled -eq 'on'){Enable-ScheduledTask -TaskName $name|Out-Null}
 $t=Get-ScheduledTask -TaskName $name
}
$i=Get-ScheduledTaskInfo -TaskName $name
@{time=([datetime]$t.Triggers[0].StartBoundary).ToString('HH:mm');enabled=($t.State -ne 'Disabled');running=($t.State -eq 'Running');next=if($t.State -ne 'Disabled' -and $i.NextRunTime){$i.NextRunTime.ToString('yyyy-MM-dd HH:mm')};lastCode=$i.LastTaskResult}|ConvertTo-Json -Compress
