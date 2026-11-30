# Editors' review of a translation DOCX (see docs/revision.md).
# Stages: setup, text, dots, review, bib, verify; "all" = dots review bib verify.
#   setup  - create the Python venv (lxml) in _/revision-venv and install the Node package docx
#   text   - unpack the DOCX and dump its text with inlined footnotes (input for writing findings.py)
#   dots   - footnote periods as tracked changes -> <source>_tecky.docx
#   review - comments from findings.py -> <source>_revize.docx, overview -> <name>_prehled_revize.docx
#   bib    - table of cited literature from bib_spec.py -> <name>_citovana_literatura.docx
#   verify - check that the copies do not change the text of the translation
# Example: ./revision.ps1 -Docx '../../../local/edition/text/input/docx/MISC_II_2_pars I-IV_upr_MH_2026_1128_new_clean.docx' -Book misc-ii-2 -Stage all
param(
    [string]$Docx,
    [string]$Book = 'misc-ii-2',
    [string[]]$Stage = @('all'),
    [string]$Output,
    [string]$Work,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $lib = (Resolve-Path '../python/revision').Path
    $bookDir = if (Test-Path $Book) { (Resolve-Path $Book).Path } else { Join-Path $lib "books/$Book" }
    $venv = '../../_/revision-venv'
    $py = if ($IsWindows -or $env:OS -eq 'Windows_NT') { "$venv/Scripts/python.exe" } else { "$venv/bin/python" }
    # "pwsh -File" passes "text,all" as one string: split it here
    $Stage = @($Stage | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($Stage -contains 'all') { $Stage = @($Stage | Where-Object { $_ -ne 'all' }) + @('dots', 'review', 'bib', 'verify') }

    function Invoke-Step([string]$exe, [string[]]$arguments) {
        & $exe @arguments
        if ($LASTEXITCODE -ne 0) { throw "failed: $exe $($arguments -join ' ')" }
    }

    if ($Stage -contains 'setup') {
        if (-not (Test-Path $py)) { Invoke-Step 'python' @('-m', 'venv', $venv) }
        Invoke-Step $py @('-m', 'pip', 'install', '--quiet', 'lxml')
        Push-Location $lib; try { Invoke-Step 'npm' @('install', '--silent') } finally { Pop-Location }
        $Stage = @($Stage | Where-Object { $_ -ne 'setup' })
        if (-not $Stage) { return }
    }
    if (-not $Docx) { throw 'Parameter -Docx is required.' }
    if (-not (Test-Path $py)) { throw "Python venv not found ($venv); run with -Stage setup first." }
    $Docx = (Resolve-Path $Docx).Path
    $bookInfo = Get-Content -Raw -Encoding utf8 (Join-Path $bookDir 'book.json') | ConvertFrom-Json
    $base = [IO.Path]::GetFileNameWithoutExtension($Docx)
    if (-not $Output) { $Output = "../../../local/edition/text/input/docx/revision/$($bookInfo.name)" }
    if (-not $Work) { $Work = "../../_/revision/$Book" }
    New-Item -ItemType Directory -Force $Output, $Work | Out-Null
    $Output = (Resolve-Path $Output).Path; $Work = (Resolve-Path $Work).Path
    $unpacked = Join-Path $Work 'unpacked'

    function Test-Target([string]$file) {
        if ((Test-Path $file) -and -not $Force) { throw "$file exists; use -Force to overwrite." }
        return $file
    }
    function Copy-Unpacked([string]$name) {
        $dir = Join-Path $Work $name
        if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
        Copy-Item -Recurse $unpacked $dir
        return $dir
    }

    Invoke-Step $py @("$lib/docx_zip.py", 'unpack', $Docx, $unpacked)
    if ($Stage -contains 'text') {
        Invoke-Step $py @("$lib/dump_text.py", $unpacked, (Join-Path $Work 'docx_text.txt'))
        Invoke-Step $py @("$lib/rich_notes.py", $unpacked, (Join-Path $Work 'rich.json'), (Join-Path $Work 'notes_markup.txt'))
        Write-Host "Text for reading: $(Join-Path $Work 'docx_text.txt'), footnotes with italics: $(Join-Path $Work 'notes_markup.txt')"
    }
    if ($Stage -contains 'dots') {
        $out = Test-Target (Join-Path $Output "${base}_tecky.docx")
        $dir = Copy-Unpacked 'dots'
        Invoke-Step $py @("$lib/dots.py", $bookDir, $dir, (Join-Path $Work 'dots_log.tsv'))
        Invoke-Step $py @("$lib/docx_zip.py", 'pack', $dir, $Docx, $out)
    }
    if ($Stage -contains 'review') {
        $out = Test-Target (Join-Path $Output "${base}_revize.docx")
        $report = Test-Target (Join-Path $Output "$($bookInfo.name)_prehled_revize.docx")
        $dir = Copy-Unpacked 'annot'
        $findings = Join-Path $Work 'findings.json'
        Invoke-Step $py @("$lib/annotate.py", $bookDir, $dir, $findings)
        Invoke-Step $py @("$lib/docx_zip.py", 'pack', $dir, $Docx, $out)
        Invoke-Step $py @("$lib/prep_report.py", $bookDir, $unpacked, $findings, (Join-Path $Work 'report.json'), (Join-Path $Work 'dots_log.tsv'))
        Invoke-Step 'node' @("$lib/report.js", $bookDir, (Join-Path $Work 'report.json'), $report)
    }
    if ($Stage -contains 'bib') {
        $out = Test-Target (Join-Path $Output "$($bookInfo.name)_citovana_literatura.docx")
        Invoke-Step $py @("$lib/rich_notes.py", $unpacked, (Join-Path $Work 'rich.json'), (Join-Path $Work 'notes_markup.txt'))
        Invoke-Step $py @("$lib/bib_build.py", $bookDir, (Join-Path $Work 'rich.json'), (Join-Path $Work 'bib_rows.json'))
        Invoke-Step 'node' @("$lib/bib.js", $bookDir, (Join-Path $Work 'bib_rows.json'), $out)
    }
    if ($Stage -contains 'verify') {
        Invoke-Step $py @("$lib/verify_texts.py", $unpacked, (Join-Path $Work 'annot'), (Join-Path $Work 'dots'))
    }
    Write-Host "Output: $Output"
}
finally {
    Pop-Location
}
