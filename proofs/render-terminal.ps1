param(
    [Parameter(Mandatory)][string]$Title,
    [Parameter(Mandatory)][string]$InputFile,
    [Parameter(Mandatory)][string]$Out,
    [int]$Width = 1400,
    [int]$FontSize = 14
)

Add-Type -AssemblyName System.Drawing

$Lines = Get-Content -Path $InputFile -Encoding utf8

$bgColor = [System.Drawing.Color]::FromArgb(13, 17, 23)
$titleBg = [System.Drawing.Color]::FromArgb(22, 27, 34)
$border  = [System.Drawing.Color]::FromArgb(48, 54, 61)
$textCol = [System.Drawing.Color]::FromArgb(201, 209, 217)
$dimCol  = [System.Drawing.Color]::FromArgb(139, 148, 158)
$okCol   = [System.Drawing.Color]::FromArgb(126, 231, 135)
$infoCol = [System.Drawing.Color]::FromArgb(121, 192, 255)
$emCol   = [System.Drawing.Color]::FromArgb(246, 185, 59)

$leftPad = 20
$topPad = 44
$lineHeight = $FontSize + 6
$height = $topPad + ($Lines.Count * $lineHeight) + 20

$fontCandidates = @("Cascadia Mono", "Consolas", "Courier New")
$chosenFont = $null
foreach ($f in $fontCandidates) {
    try {
        $test = New-Object System.Drawing.Font($f, $FontSize, [System.Drawing.FontStyle]::Regular)
        if ($test.Name -ne "Microsoft Sans Serif") { $chosenFont = $test; break }
        $test.Dispose()
    } catch { continue }
}
if (-not $chosenFont) {
    $chosenFont = New-Object System.Drawing.Font("Courier New", $FontSize, [System.Drawing.FontStyle]::Regular)
}
$titleFont = New-Object System.Drawing.Font($chosenFont.Name, ($FontSize + 1), [System.Drawing.FontStyle]::Bold)

$bitmap = New-Object System.Drawing.Bitmap($Width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.Clear($bgColor)

$titleBrush = New-Object System.Drawing.SolidBrush($titleBg)
$graphics.FillRectangle($titleBrush, 0, 0, $Width, 32)
$borderPen = New-Object System.Drawing.Pen($border, 1)
$graphics.DrawLine($borderPen, 0, 32, $Width, 32)

$red    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 95, 86))
$yellow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 189, 46))
$green  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(39, 201, 63))
$graphics.FillEllipse($red,    12, 10, 12, 12)
$graphics.FillEllipse($yellow, 30, 10, 12, 12)
$graphics.FillEllipse($green,  48, 10, 12, 12)

$titleBrushFg = New-Object System.Drawing.SolidBrush($textCol)
$graphics.DrawString($Title, $titleFont, $titleBrushFg, 72, 7)

$brushDefault = New-Object System.Drawing.SolidBrush($textCol)
$brushDim     = New-Object System.Drawing.SolidBrush($dimCol)
$brushOk      = New-Object System.Drawing.SolidBrush($okCol)
$brushInfo    = New-Object System.Drawing.SolidBrush($infoCol)
$brushEm      = New-Object System.Drawing.SolidBrush($emCol)

$y = $topPad
foreach ($line in $Lines) {
    $brush = $brushDefault
    if ($line -match '^\s*(\[OK\]|PASS\b|passed)') { $brush = $brushOk }
    elseif ($line -match '(FAIL|ERROR)') { $brush = $brushEm }
    elseif ($line -match '^\s*(Test Files|Tests |Duration|Lerna|Run duration|Successfully|Critical path)') { $brush = $brushInfo }
    elseif ($line -match '^(#|>|\$|PS )') { $brush = $brushDim }
    $graphics.DrawString($line, $chosenFont, $brush, $leftPad, $y)
    $y += $lineHeight
}

$graphics.Dispose()
$bitmap.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()

$sz = (Get-Item $Out).Length
Write-Host "OK  $Out  $sz bytes"
