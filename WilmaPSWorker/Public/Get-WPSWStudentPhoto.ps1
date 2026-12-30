<#
.SYNOPSIS
Get student photo from Wilma

.EXAMPLE
Get-WPSWStudentPhoto -student_id 1234 -OutFile c:\temp\someuser.jpg

#>
function Get-WPSWStudentPhoto (){
    [CmdletBinding()]
    param(
      #Student ID
      [Parameter(Mandatory=$true)]
      [int]
      $student_id,
      #Output file
      [Parameter(Mandatory=$true)]
      [string]
      $OutFile
    )
    $WPSWSession = Get-WPSWCurrentSession
    try {
      $rolePath = Resolve-WPSWRolePath -Session $WPSWSession -Path "/profiles/photo/student/$student_id"
      Write-Debug "$($WPSWSession.config.url)$rolePath $($OutFile)"
      Invoke-WebRequest -Method Get -Uri "$($WPSWSession.config.url)$rolePath" -Headers (Get-WPSWRequestHeader -Session $WPSWSession) -WebSession $WPSWSession.WilmaSession -OutFile $OutFile
    }
    catch{
      Write-Error "Could get student photo for id $student_id."
    }

}
