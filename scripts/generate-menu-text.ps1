$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$graphicsDir = Join-Path $root "src\graphics"
New-Item -ItemType Directory -Force -Path $graphicsDir | Out-Null

function New-TextPatch {
	param(
		[string]$Name,
		[string]$Text,
		[int]$Width,
		[int]$Height,
		[float]$FontSize
	)

	$path = Join-Path $graphicsDir "$Name.png"
	$tempPath = "$path.tmp.png"
	$bitmap = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)

	try {
		$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
		try {
			$graphics.Clear([System.Drawing.Color]::Transparent)
			$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
			$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

			$font = [System.Drawing.Font]::new("Segoe UI", $FontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
			$format = [System.Drawing.StringFormat]::new()
			$format.Alignment = [System.Drawing.StringAlignment]::Center
			$format.LineAlignment = [System.Drawing.StringAlignment]::Center

			$shadowBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(190, 0, 0, 0))
			$textBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 226, 190, 104))

			try {
				$rect = [System.Drawing.RectangleF]::new(1, 1, $Width, $Height)
				$graphics.DrawString($Text, $font, $shadowBrush, $rect, $format)
				$rect = [System.Drawing.RectangleF]::new(0, 0, $Width, $Height)
				$graphics.DrawString($Text, $font, $textBrush, $rect, $format)
			}
			finally {
				$textBrush.Dispose()
				$shadowBrush.Dispose()
				$format.Dispose()
				$font.Dispose()
			}
		}
		finally {
			$graphics.Dispose()
		}

		if (Test-Path -LiteralPath $tempPath) {
			Remove-Item -LiteralPath $tempPath -Force
		}
		$bitmap.Save($tempPath, [System.Drawing.Imaging.ImageFormat]::Png)
	}
	finally {
		$bitmap.Dispose()
	}

	Move-Item -LiteralPath $tempPath -Destination $path -Force
}

New-TextPatch "M_DOOM" "VEIL OF THE LANTERN" 220 30 18
New-TextPatch "M_NGAME" "NEW GAME" 120 16 13
New-TextPatch "M_OPTION" "OPTIONS" 120 16 13
New-TextPatch "M_LOADG" "LOAD GAME" 120 16 13
New-TextPatch "M_SAVEG" "SAVE GAME" 120 16 13
New-TextPatch "M_QUITG" "QUIT" 120 16 13
New-TextPatch "M_EPISOD" "CHOOSE PATH" 150 18 13
New-TextPatch "M_NEWG" "NEW GAME" 120 16 13
New-TextPatch "M_SKILL" "DIFFICULTY" 150 18 13

Write-Host "Generated readable menu text patches"

