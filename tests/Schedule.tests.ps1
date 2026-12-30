BeforeAll {
  $moduleRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'WilmaPSWorker'
  Import-Module (Join-Path $moduleRoot 'WilmaPSWorker.psd1') -Force
}

Describe 'Get-WPSWSchedule' {
  BeforeEach {
    InModuleScope WilmaPSWorker {
      $script:scheduleSession = @{
        Auth = @{ Mode = 'Cookie' }
        WilmaSession = @{}
        config = @{ url = 'https://wilma.example' }
        Result = @{ FormKey = 'test-key' }
        ActiveRole = @{ Slug = '/!0186' }
        Roles = @(
          [pscustomobject]@{
            Name='Opettaja'; Type=1; TypeName='Opettaja'; PrimusId=86
            Slug='/!0186'; FormKey='test-key'; IsActive=$true
          }
        )
      }
      Mock Get-WPSWCurrentSession { $script:scheduleSession }
      Mock Invoke-RestMethod { @{ Schedule = @() } }
    }
  }

  It 'Gets the active role schedule for the current week' {
    InModuleScope WilmaPSWorker {
      Get-WPSWSchedule | Out-Null
      Should -Invoke Invoke-RestMethod -Times 1 -ParameterFilter {
        $Uri -eq 'https://wilma.example/!0186/schedule/index_json'
      }
    }
  }

  It 'Adds date and mobile parameters to an own schedule' {
    InModuleScope WilmaPSWorker {
      Get-WPSWSchedule -Date ([datetime]'2026-01-12') -Mobile | Out-Null
      Should -Invoke Invoke-RestMethod -Times 1 -ParameterFilter {
        $Uri -eq 'https://wilma.example/!0186/schedule/index_json?date=12.1.2026&mobile'
      }
    }
  }

  It 'Gets an exported teacher schedule' {
    InModuleScope WilmaPSWorker {
      Get-WPSWSchedule -PrimusType teachers -PrimusId 15 -Date ([datetime]'2026-01-12') | Out-Null
      Should -Invoke Invoke-RestMethod -Times 1 -ParameterFilter {
        $Uri -eq 'https://wilma.example/!0186/schedule/index_json/export/teachers/15/index_json?date=12.1.2026'
      }
    }
  }

  It 'Gets an extended schedule with resource lists and filters' {
    InModuleScope WilmaPSWorker {
      Get-WPSWSchedule `
        -StartDate ([datetime]'2026-01-12') `
        -EndDate ([datetime]'2026-01-18') `
        -Teachers 25,206 `
        -AllRooms `
        -Filter @{ Day = '1,2'; 'CostCentres-CostCentreId' = '100*' } | Out-Null

      Should -Invoke Invoke-RestMethod -Times 1 -ParameterFilter {
        $Uri -eq 'https://wilma.example/!0186/schedule/index_json?p=12.1.2026&f=18.1.2026&teachers=25%2C206&rooms=all&CostCentres-CostCentreId=100%2A&Day=1%2C2'
      }
    }
  }
}
