$files = Get-ChildItem -Path . -Filter *.html -Recurse | Where-Object { $_.FullName -notlike "*extracted_kilifi*" }

foreach ($file in $files) {
    $content = [System.IO.File]::ReadAllText($file.FullName)
    if ($content -match "ðŸŽ¬") {
        $newContent = $content -replace "ðŸŽ¬", "&#127916;"
        [System.IO.File]::WriteAllText($file.FullName, $newContent)
        Write-Host "Fixed encoding in $($file.Name)"
    }
}
