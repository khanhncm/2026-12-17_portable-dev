$p = $pwd

$total = (
    Get-ChildItem $p -Recurse -File -Force -ErrorAction SilentlyContinue |
    Measure-Object Length -Sum
).Sum

"Total: {0:N2} gb" -f ($total / 1GB)

Get-ChildItem $p -Directory -Force |
    ForEach-Object {
        $sum = (
            Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue |
            Measure-Object Length -Sum
        ).Sum

        [PSCustomObject]@{
            Folder = $_.Name
            Size   = "{0:N2} gb" -f ($sum / 1GB)
            Bytes  = $sum
        }
    } |
    Sort-Object Bytes -Descending |
    Select-Object Folder, Size |
    Format-Table -AutoSize