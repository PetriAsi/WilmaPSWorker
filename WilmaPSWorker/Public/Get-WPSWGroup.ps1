<#
.SYNOPSIS
Get groups

.EXAMPLE
Get-WPSWGroup

Lists assosiated groups for surrent connection
#>
function Get-WPSWGroup (){
    [CmdletBinding()]
    param(
    )
    $WPSWSession = Get-WPSWCurrentSession
    $target = '/groups/index_json'
    $target = Resolve-WPSWRolePath -Session $WPSWSession -Path $target
    try {
      Write-Debug "$($WPSWSession.config.url)$($target) $($OutFile)"
      $result = Invoke-WebRequest -Method Get -Uri "$($WPSWSession.config.url)$($target)" -Headers (Get-WPSWRequestHeader -Session $WPSWSession) -WebSession $WPSWSession.WilmaSession
      if($result.Statuscode -eq 200) {
        $result.Content
      } else {
        Write-Error "Get-WPSWGroup unexpected statuscode $($result.Statuscode)"
      }
    }
    catch{
      Write-Error "Could get groups."
    }

}
