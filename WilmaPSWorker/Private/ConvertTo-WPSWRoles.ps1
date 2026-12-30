<#
.SYNOPSIS
Converts a Wilma login response to normalized role objects.

.DESCRIPTION
Reads the Roles array from a Wilma login response. If the array is empty,
top-level login role fields are used as a single fallback role. The function
returns no objects if neither representation contains role information.

.PARAMETER Reply
The Invoke-RestMethod login response object.

.OUTPUTS
System.Management.Automation.PSCustomObject[]
#>
function ConvertTo-WPSWRoles {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)]
    [object]$Reply
  )

  $roles = @()
  foreach ($roleReply in @($Reply.Roles)) {
    if ($null -eq $roleReply) {
      continue
    }

    $roles += [pscustomobject]@{
      Name       = $roleReply.Name
      Type       = $roleReply.Type
      TypeName   = ConvertTo-WPSWRoleTypeName -Type $roleReply.Type
      PrimusId   = $roleReply.PrimusId
      Slug       = $roleReply.Slug
      FormKey    = $roleReply.FormKey
      IsActive   = $false
    }
  }

  if ($roles.Count -eq 0) {
    $hasTopLevelRole = $null -ne $Reply.FormKey -or
      $null -ne $Reply.Name -or
      $null -ne $Reply.Type -or
      $null -ne $Reply.PrimusId -or
      $null -ne $Reply.Slug

    if ($hasTopLevelRole) {
      $roles = @([pscustomobject]@{
        Name       = $Reply.Name
        Type       = $Reply.Type
        TypeName   = ConvertTo-WPSWRoleTypeName -Type $Reply.Type
        PrimusId   = $Reply.PrimusId
        Slug       = $Reply.Slug
        FormKey    = $Reply.FormKey
        IsActive   = $true
      })
    }
  }

  $roles
}
