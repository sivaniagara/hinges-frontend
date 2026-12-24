# Read-only reference check. Run from the hinges-frontend project root.
# This script never modifies or deletes anything.
if (!(Test-Path -LiteralPath 'pubspec.yaml')) {
    Write-Error 'Run from the Flutter project root (where pubspec.yaml exists).'
    exit 1
}
$root = (Get-Location).Path
$mini = 'lib/features/mini_auction/presentation/pages/'
$homePages = 'lib/features/home/presentation/pages/'
$legacy = @(
    ($mini + 'classic_room_screen.dart'),
    ($mini + 'premium_room_screen.dart'),
    ($mini + 'elite_room_screen.dart'),
    ($mini + 'royal_room_screen.dart'),
    ($mini + 'mini_auction_lite_room_page.dart'),
    ($mini + 'mini_auction_screen.dart'),
    ($mini + 'play_with_friends.dart'),
    ($mini + 'create_room.dart'),
    ($mini + 'join_room.dart'),
    ($homePages + 'rule_instruction_dialog.dart')
)
$oldPaths = @($legacy | ForEach-Object {
    [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($root, $_))
})
$buy = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($root, ($homePages + 'buy_coins_dialog.dart')))
$roots = @('lib', 'test', 'integration_test') | Where-Object { Test-Path -LiteralPath $_ }
$files = @(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.dart')
$hits = 0
$buyHits = 0
$oldSymbols = '\b(ClassicRoomScreen|PremiumRoomScreen|EliteRoomScreen|RoyalRoomScreen|MiniAuctionLiteRoomPage|PlayWithFriends|miniAuctionLiteRoomPath)\b|/miniAuctionLite(Classic|Premium|Elite|Royal)Room\b'
$directive = '(?m)^\s*(?:import|export|part)\s+[''"]([^''"]+)[''"]'
foreach ($file in $files) {
    if ($file.FullName -in $oldPaths) { continue }
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ([string]::IsNullOrEmpty($content)) { continue }
    foreach ($m in [regex]::Matches($content, $directive)) {
        $uri = $m.Groups[1].Value
        if ($uri.StartsWith('package:hinges_frontend/')) {
            $relative = $uri.Substring('package:hinges_frontend/'.Length)
            $resolved = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($root, 'lib', $relative))
        } elseif ($uri -notmatch '^[a-zA-Z]+:') {
            $resolved = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($file.DirectoryName, $uri))
        } else { continue }
        if ($resolved -in $oldPaths) {
            $line = 1 + [regex]::Matches($content.Substring(0, $m.Index), "\n").Count
            Write-Host "LEGACY IMPORT: $($file.FullName):${line} -> $uri" -ForegroundColor Yellow
            $hits++
        }
        if ($resolved -eq $buy -and $file.FullName -ne $buy) {
            Write-Host "BUY COINS REFERENCE: $($file.FullName) -> $uri" -ForegroundColor Cyan
            $buyHits++
        }
    }
    foreach ($line in (Select-String -LiteralPath $file.FullName -Pattern $oldSymbols -CaseSensitive)) {
        Write-Host "LEGACY SYMBOL/ROUTE: $($file.FullName):$($line.LineNumber) $($line.Line.Trim())" -ForegroundColor Yellow
        $hits++
    }
    if ($file.FullName -ne $buy) {
        foreach ($line in (Select-String -LiteralPath $file.FullName -Pattern '\bBuyCoinsDialog\b|buy_coins_dialog\.dart')) {
            Write-Host "BUY COINS REFERENCE: $($file.FullName):$($line.LineNumber) $($line.Line.Trim())" -ForegroundColor Cyan
            $buyHits++
        }
    }
}
Write-Host ""
Write-Host "Legacy references: $hits"
Write-Host "Buy Coins references: $buyHits"
if ($hits -gt 0) {
    Write-Host 'STOP: do not remove the old files. Send these references for correction.' -ForegroundColor Red
} else {
    Write-Host 'No legacy references found by this scan. Run flutter analyze before archiving the old files, then analyze again.' -ForegroundColor Green
}
Write-Host 'This is a static scan, not proof of runtime or external deep-link compatibility.'
