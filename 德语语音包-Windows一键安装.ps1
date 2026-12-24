# 德语语音包一键安装（Windows 10 / 11）
# 用法：右键这个文件 →「使用 PowerShell 运行」；如果弹出 UAC 选「是」。
# 作用：给系统装上德语（德国）语音，德语学习器的朗读、跟读、听辨就能出声。

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "需要管理员权限，正在重新以管理员身份打开..." -ForegroundColor Yellow
    Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList @(
        '-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File',('"' + $PSCommandPath + '"')
    )
    exit
}

Write-Host "== 德语语音包安装 ==" -ForegroundColor Cyan
Write-Host "需要联网，约 50 MB，1-3 分钟。" -ForegroundColor Gray

$caps = @(
    'Language.Speech~~~de-DE~0.0.1.0',
    'Language.TextToSpeech~~~de-DE~0.0.1.0'
)

foreach ($c in $caps) {
    Write-Host ""
    Write-Host "正在安装：$c" -ForegroundColor Yellow
    try {
        $r = Add-WindowsCapability -Online -Name $c -ErrorAction Stop
        Write-Host ("  结果：RestartNeeded=" + $r.RestartNeeded) -ForegroundColor Green
    } catch {
        Write-Host ("  失败：" + $_.Exception.Message) -ForegroundColor Red
        Write-Host "  提示：系统若是精简版/关闭了 Windows Update，这个组件可能装不上——改用「设置 → 时间和语言 → 语言和区域 → 添加语言 → 德语（德国）→ 勾选语音」手动安装，或用 Edge 打开学习器（Edge 自带云端德语语音）。" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "== 检查已安装的德语语音 ==" -ForegroundColor Cyan
try {
    Add-Type -AssemblyName System.Speech
    $vs = [System.Speech.Synthesis.SpeechSynthesizer]::new().GetInstalledVoices() |
        ForEach-Object { $_.VoiceInfo } | Where-Object { $_.Culture.Name -like 'de*' }
    if ($vs) {
        $vs | ForEach-Object { Write-Host ("  ✓ " + $_.Name + "  (" + $_.Culture.Name + ")") -ForegroundColor Green }
    } else {
        Write-Host "  没有检测到德语语音，可能需要重启电脑后再看一次。" -ForegroundColor Yellow
    }
} catch {
    Write-Host ("  检查时出错：" + $_.Exception.Message) -ForegroundColor Red
}

Write-Host ""
Write-Host "完成。回到德语学习器 → 设置 → 点「重新检测语音」，或直接刷新页面。" -ForegroundColor Cyan
Write-Host "按回车关闭这个窗口。"
[void](Read-Host)
