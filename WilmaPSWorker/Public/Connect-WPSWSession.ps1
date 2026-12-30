<#
.SYNOPSIS
Connects to wilma site and  selects primusquery credentials

.DESCRIPTION
Connect to wilma site, establish websession and selects primusquery credentials to use.
When multiple roles are available, use -Verbose to display the active role and
the available roles. Use Get-WPSWRole to list roles at any time.

.EXAMPLE
Connect-WPSWSession

Connects to default site

.EXAMPLE
Connect-WPSWSession -site "testsite"

Connects to named site
#>
function Connect-WPSWSession (){
    [CmdletBinding()]
    param(
      #Site name, set with New-WPSWSite and Set-WPSWSite
      [string]
      $site = 'DEFAULT'
    )

    try {
      Write-Debug "Calling New-WPSWSession -site $site"
      $WPSWSession = New-WPSWSession -site $site
      Write-Debug "Login result: $($WPSWSession.Result.LoginResult)"
      Set-Variable -Name '_WPSWSession' -Value $WPSWSession -Scope Script -Force

    }
    Catch {
      Throw "Could not connect session to $site"
    }

}
