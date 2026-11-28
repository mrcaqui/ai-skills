# スクリプトが置かれているフォルダ（ai-skills リポジトリのルート）を自動取得
$sourceRoot = $PSScriptRoot

$targets = @(
    "$HOME\.codex\skills",
    "$HOME\.claude\skills",
    "$HOME\.gemini\skills",
    "$HOME\.gemini\config\skills",
    "$HOME\.copilot\skills"
)

# SKILL.md を含むサブフォルダだけをSkillとして自動検出（.git や管理用フォルダを除外）
$skillDirs = Get-ChildItem -Path $sourceRoot -Directory | Where-Object {
    $_.Name -notlike ".*" -and (Test-Path (Join-Path $_.FullName "SKILL.md"))
}

foreach ($target in $targets) {
    if (-not (Test-Path $target)) {
        New-Item -ItemType Directory -Path $target -Force | Out-Null
    }

    foreach ($skill in $skillDirs) {
        $linkPath = Join-Path $target $skill.Name

        if (Test-Path $linkPath) {
            Write-Host "既に存在するためスキップ: $linkPath"
            continue
        }

        New-Item -ItemType Junction -Path $linkPath -Target $skill.FullName | Out-Null
        Write-Host "リンクを作成しました: $linkPath -> $($skill.FullName)"
    }
}