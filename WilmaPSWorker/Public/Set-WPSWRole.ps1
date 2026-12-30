<#
.SYNOPSIS
Switches the active Wilma role in the current session.

.DESCRIPTION
Activates a role and updates the current session's slug, form key and
top-level role information. Wilma role-specific URLs and POST form keys are
then used from the selected role.

.PARAMETER Role
The role slug, PrimusId or exact role name. Role slugs include the leading
slash, for example /!0186.

.EXAMPLE
Set-WPSWRole -Role '/!0186'

Activates the role identified by the Wilma role slug.

.EXAMPLE
Set-WPSWRole -Role 86

Activates the role identified by PrimusId 86.

.EXAMPLE
Set-WPSWRole -Role 'Aino Opettaja'

Activates the role by its exact displayed name.

.OUTPUTS
System.Management.Automation.PSCustomObject

.NOTES
Use Get-WPSWRole to list available slugs, names and Primus identifiers.
#>
function Set-WPSWRole {
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param(
    [Parameter(Mandatory=$true)]
    [string]$Role
  )

  $session = Get-WPSWCurrentSession
  $roles = @($session.Roles)
  if ($roles.Count -eq 0) {
    throw 'Nykyinen Wilma-istunto ei sisalla rooleja.'
  }

  $match = $roles | Where-Object {
    $_.Slug -eq $Role -or
    [string]$_.PrimusId -eq $Role -or
    [string]$_.Name -ieq $Role
  } | Select-Object -First 1

  if (-not $match) {
    throw "Roolia '$Role' ei loydy. Kayta Get-WPSWRole listataksesi saatavilla olevat roolit."
  }

  Set-WPSWActiveRole -Session $session -Role $match
}
