<#
.SYNOPSIS
Activates a normalized role in a Wilma session.

.DESCRIPTION
Loads role-specific login data when the role has a slug, marks it as active,
and updates session role fields and the result form key.

.PARAMETER Session
The Wilma session hashtable to update.

.PARAMETER Role
The role object to activate.

.OUTPUTS
System.Management.Automation.PSCustomObject
#>
function Set-WPSWActiveRole {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)]
    [hashtable]$Session,

    [Parameter(Mandatory=$true)]
    [object]$Role
  )

  if ($Role.Slug) {
    $reply = Invoke-RestMethod -Method Get `
      -Uri "$($Session.config.url)/$($Role.Slug.TrimStart('/'))/index_json" `
      -Headers (Get-WPSWRequestHeader -Session $Session) `
      -WebSession $Session.WilmaSession

    $replyProperties = @{}
    if ($reply -is [System.Collections.IDictionary]) {
      foreach ($key in $reply.Keys) { $replyProperties[$key] = $reply[$key] }
    } else {
      foreach ($property in $reply.PSObject.Properties) { $replyProperties[$property.Name] = $property.Value }
    }

    if ($null -ne $replyProperties['FormKey']) { $Role.FormKey = $replyProperties['FormKey'] }
    if ($null -ne $replyProperties['Name']) { $Role.Name = $replyProperties['Name'] }
    if ($null -ne $replyProperties['Type']) { $Role.Type = $replyProperties['Type'] }
    if ($null -ne $replyProperties['PrimusId']) { $Role.PrimusId = $replyProperties['PrimusId'] }
    if ($null -ne $replyProperties['Slug']) { $Role.Slug = $replyProperties['Slug'] }
    if ($null -ne $replyProperties['School']) { $Role.School = $replyProperties['School'] }

    if ($replyProperties.ContainsKey('Type')) {
      $Role.TypeName = ConvertTo-WPSWRoleTypeName -Type $Role.Type
    }
  }

  foreach ($item in @($Session.Roles)) {
    $item.IsActive = ($item.Slug -and $item.Slug -eq $Role.Slug) -or
      (-not $item.Slug -and -not $Role.Slug -and $item.PrimusId -eq $Role.PrimusId)
  }
  $Role.IsActive = $true
  $Session.ActiveRole = $Role

  foreach ($property in @('FormKey','Name','Type','PrimusId','Slug','WilmaId','ApiVersion','School')) {
    if ($Role.PSObject.Properties[$property]) {
      $Session.Result[$property] = $Role.$property
    }
  }
  $Session.Result['FormKey'] = $Role.FormKey
  $Session.Result['Slug'] = $Role.Slug
  $Session.Result['Name'] = $Role.Name
  $Session.Result['Type'] = $Role.Type
  $Session.Result['PrimusId'] = $Role.PrimusId

  $Role
}
