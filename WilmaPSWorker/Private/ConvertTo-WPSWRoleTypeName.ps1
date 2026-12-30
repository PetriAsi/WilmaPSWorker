<#
.SYNOPSIS
Converts a Wilma role type number to a localized role name.

.DESCRIPTION
Maps Wilma role type numbers 1 through 7 to their Finnish role names.

.PARAMETER Type
The Wilma role type number.

.OUTPUTS
System.String
#>
function ConvertTo-WPSWRoleTypeName {
  [CmdletBinding()]
  param([AllowNull()][object]$Type)

  switch ([int]$Type) {
    1 { 'Opettaja' }
    2 { 'Opiskelija' }
    3 { 'Henkilokunta' }
    4 { 'Huoltaja' }
    5 { 'Tyopaikkaohjaaja' }
    6 { 'Johtokunta' }
    7 { 'Wilma-tunnus' }
    default { 'Tuntematon' }
  }
}
