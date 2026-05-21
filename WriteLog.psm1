function Write-Log {
    [Alias('wl')]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        # Text to write to the log file.
        [System.String]$Text,
        
        [Parameter()]
        # File to which the logs are written.
        # The file path is stored locally for future runs.
        [System.String]$Path = $Local:LogFile,

        [Alias('Echo')]
        [Parameter()]
        # Enable if you want the logs to also be displayed onto the terminal.
        [Switch]$WriteHost
    )
    begin {
        if (-not $Path) {
            $Path = (Get-Location).Path + "\$(Get-Date -Format 'yyyy-MM').log"
        }
        elseif (Test-Path -Path $Path -PathType Leaf) {
            Set-Variable -Name LogFile -Value $Path -Scope Local
        }
        elseif (Test-Path -Path $Path -PathType Container) {
            if ($PSCommandPath) {
                $Path += "\$(Split-Path -Path $PSCommandPath -Leaf)"
                $Path = $Path.Replace("\\", "\")
            }
            else {
                $Path += "\$(Get-Date -Format 'yyyy-MM').log"
                $Path = $Path.Replace("\\", "\")
            }
        }
        if (-not (Test-Path -Path $Path)) {
            New-Item -Path $Path | Out-Null
            Write-Host "New log file generated at: $Path" -ForegroundColor Yellow
        }
    }
    process {
        $Date = Get-Date -Format 'yyyy-MM-dd - HH:mm:ss'
        $Message = "$Date`t$Text"
        $Message | Out-File -FilePath $Path -Encoding utf8 -Append
        if ($WriteHost) {
            Write-Host $Message
        }
    }


    <#
        .SYNOPSIS
        Writes given data into a log file.
    
        .DESCRIPTION
        The function writes the given data into a file with time stamps.
        The name of the file will depend on where the function is called from.

        .INPUTS
        You can pipe strings or array of strings directly into this function.

        .OUTPUTS
        If the "WriteHost" flag is used, the function will write to the host all that is written to the log file.
    
        .LINK
        Out-File

        .LINK
        Write-Host
    #>
}

Export-ModuleMember -Function Write-Log
