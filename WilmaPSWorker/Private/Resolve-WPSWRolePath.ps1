<#
.SYNOPSIS
Adds the active role slug to a Wilma API path.

.DESCRIPTION
Returns a role-specific path for the active Wilma session role. Paths that
already contain the active slug are left unchanged. A session without an
active slug returns the original path.

.PARAMETER Session
The Wilma session hashtable containing ActiveRole.

.PARAMETER Path
The relative Wilma API path.

.OUTPUTS
System.String
#>
function Resolve-WPSWRolePath {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)]
    [hashtable]$Session,

    [Parameter(Mandatory=$true)]
    [string]$Path
  )

  $slug = $null
  if ($Session.ActiveRole) {
    $slug = $Session.ActiveRole.Slug
  }
  if (-not $slug) {
    return $Path
  }

  $normalizedSlug = '/' + $slug.TrimStart('/')
  if ($Path -match '^/[^/]+/' -and $Path.StartsWith("$normalizedSlug/", [StringComparison]::OrdinalIgnoreCase)) {
    return $Path
  }

  if ($Path.StartsWith('/', [StringComparison]::Ordinal)) {
    return "$normalizedSlug$Path"
  }
  return "$normalizedSlug/$Path"
}
