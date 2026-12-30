<#
.SYNOPSIS
Lists the roles available in the current Wilma session.

.DESCRIPTION
Returns one object for each role returned by Wilma. Each object contains the
role name, Wilma role type, localized type name, Primus identifier, slug,
role-specific form key and active status.

An empty result means that the current session contains no role information.
This can occur in a legacy or otherwise role-less Wilma login.

.EXAMPLE
Get-WPSWRole

Lists all roles and marks the active role with IsActive.

.OUTPUTS
System.Management.Automation.PSCustomObject

.NOTES
Use Set-WPSWRole to change the active role.
#>
function Get-WPSWRole {
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param()

  $session = Get-WPSWCurrentSession
  if (@($session.Roles).Count -eq 0) {
    throw 'Nykyinen Wilma-istunto ei sisalla roolitietoja.'
  }

  foreach ($role in @($session.Roles)) {
    [pscustomobject]@{
      Name       = $role.Name
      Type       = $role.Type
      TypeName   = $role.TypeName
      PrimusId   = $role.PrimusId
      Slug       = $role.Slug
      FormKey    = $role.FormKey
      IsActive   = $role.IsActive
    }
  }
}
