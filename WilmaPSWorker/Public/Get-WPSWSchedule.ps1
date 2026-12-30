<#
.SYNOPSIS
Gets a Wilma schedule.

.DESCRIPTION
Gets the current user's schedule or an extended schedule for selected
teachers, personnel, students and rooms. The active Wilma role is used
automatically.

.PARAMETER Date
The week containing this date. If omitted, Wilma returns the current week.

.PARAMETER Mobile
Uses the mobile schedule response and omits coordinates and unnecessary
mobile-irrelevant fields.

.PARAMETER PrimusType
Resource type for an exported personal schedule.

.PARAMETER PrimusId
Primus card number for an exported personal schedule.

.PARAMETER StartDate
First date for an extended schedule query.

.PARAMETER EndDate
Last date for an extended schedule query.

.PARAMETER Teachers
Primus card numbers of teachers for an extended schedule query.

.PARAMETER Personnel
Primus card numbers of personnel for an extended schedule query.

.PARAMETER Students
Primus card numbers of students for an extended schedule query.

.PARAMETER Rooms
Primus card numbers of rooms for an extended schedule query.

.PARAMETER AllTeachers
Includes schedules for all teachers.

.PARAMETER AllPersonnel
Includes schedules for all personnel.

.PARAMETER AllStudents
Includes schedules for all students.

.PARAMETER AllRooms
Includes schedules for all rooms.

.PARAMETER Filter
Optional extended-query filters. Keys use Wilma JSON parameter names, such as
Day or CostCentres-CostCentreId. Values may contain comma-separated values or
Wilma wildcards.

.EXAMPLE
Get-WPSWSchedule

Gets the current user's schedule for the current week.

.EXAMPLE
Get-WPSWSchedule -Date '2026-01-12' -Mobile

Gets the mobile schedule for the week containing 12 January 2026.

.EXAMPLE
Get-WPSWSchedule -PrimusType teachers -PrimusId 15 -Date '2026-01-12'

Gets an exported schedule for teacher Primus card number 15.

.EXAMPLE
Get-WPSWSchedule -StartDate '2026-01-12' -EndDate '2026-01-18' -Teachers 25,206 -AllRooms

Gets an extended schedule for two teachers and all rooms.

.OUTPUTS
System.Management.Automation.PSCustomObject

.NOTES
The active role selected with Set-WPSWRole determines the role slug used in
the request.
#>
function Get-WPSWSchedule {
  [CmdletBinding(DefaultParameterSetName='OwnSchedule')]
  [OutputType([PSCustomObject])]
  param(
    [Parameter(Mandatory=$false, ParameterSetName='OwnSchedule')]
    [Parameter(Mandatory=$false, ParameterSetName='ExportedSchedule')]
    [datetime]$Date,

    [Parameter(Mandatory=$false, ParameterSetName='OwnSchedule')]
    [Parameter(Mandatory=$false, ParameterSetName='ExportedSchedule')]
    [switch]$Mobile,

    [Parameter(Mandatory=$true, ParameterSetName='ExportedSchedule')]
    [ValidateSet('teachers','personnel','students')]
    [string]$PrimusType,

    [Parameter(Mandatory=$true, ParameterSetName='ExportedSchedule')]
    [int]$PrimusId,

    [Parameter(Mandatory=$true, ParameterSetName='ExtendedSchedule')]
    [datetime]$StartDate,

    [Parameter(Mandatory=$true, ParameterSetName='ExtendedSchedule')]
    [datetime]$EndDate,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [int[]]$Teachers,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [int[]]$Personnel,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [int[]]$Students,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [int[]]$Rooms,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [switch]$AllTeachers,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [switch]$AllPersonnel,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [switch]$AllStudents,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [switch]$AllRooms,

    [Parameter(Mandatory=$false, ParameterSetName='ExtendedSchedule')]
    [hashtable]$Filter
  )

  begin {
    $session = Get-WPSWCurrentSession
  }

  process {
    $queryParameters = [System.Collections.Generic.List[string]]::new()

    if ($PSCmdlet.ParameterSetName -eq 'OwnSchedule') {
      $basePath = '/schedule/index_json'
      if ($PSBoundParameters.ContainsKey('Date')) {
        $queryParameters.Add("date=$([uri]::EscapeDataString($Date.ToString('d.M.yyyy')))")
      }
      if ($Mobile) {
        $queryParameters.Add('mobile')
      }
    }
    elseif ($PSCmdlet.ParameterSetName -eq 'ExportedSchedule') {
      $basePath = "/schedule/index_json/export/$PrimusType/$PrimusId/index_json"
      if ($PSBoundParameters.ContainsKey('Date')) {
        $queryParameters.Add("date=$([uri]::EscapeDataString($Date.ToString('d.M.yyyy')))")
      }
      if ($Mobile) {
        $queryParameters.Add('mobile')
      }
    }
    else {
      $basePath = '/schedule/index_json'
      $queryParameters.Add("p=$([uri]::EscapeDataString($StartDate.ToString('d.M.yyyy')))")
      $queryParameters.Add("f=$([uri]::EscapeDataString($EndDate.ToString('d.M.yyyy')))")

      if ($AllTeachers) { $queryParameters.Add('teachers=all') }
      elseif ($Teachers) { $queryParameters.Add("teachers=$([uri]::EscapeDataString(($Teachers -join ',')))") }

      if ($AllPersonnel) { $queryParameters.Add('personnel=all') }
      elseif ($Personnel) { $queryParameters.Add("personnel=$([uri]::EscapeDataString(($Personnel -join ',')))") }

      if ($AllStudents) { $queryParameters.Add('students=all') }
      elseif ($Students) { $queryParameters.Add("students=$([uri]::EscapeDataString(($Students -join ',')))") }

      if ($AllRooms) { $queryParameters.Add('rooms=all') }
      elseif ($Rooms) { $queryParameters.Add("rooms=$([uri]::EscapeDataString(($Rooms -join ',')))") }

      foreach ($key in ($Filter.Keys | Sort-Object)) {
        $value = $Filter[$key]
        $filterValue = if ($value -is [System.Collections.IEnumerable] -and $value -isnot [string]) {
          $value -join ','
        }
        else {
          [string]$value
        }
        if ($null -ne $value -and -not [string]::IsNullOrWhiteSpace($filterValue)) {
          $queryParameters.Add("$([uri]::EscapeDataString([string]$key))=$([uri]::EscapeDataString($filterValue))")
        }
      }
    }

    $rolePath = Resolve-WPSWRolePath -Session $session -Path $basePath
    $targetUrl = "$($session.config.url)$rolePath"
    if ($queryParameters.Count -gt 0) {
      $targetUrl += '?' + ($queryParameters -join '&')
    }

    Write-Debug "Get-WPSWSchedule target URL: $targetUrl"

    $headers = Get-WPSWRequestHeader -Session $session
    Invoke-RestMethod -Method Get -Uri $targetUrl `
      -Headers $headers `
      -WebSession $session.WilmaSession
  }
}
