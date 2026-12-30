BeforeAll {
  $moduleRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'WilmaPSWorker'
  Import-Module (Join-Path $moduleRoot 'WilmaPSWorker.psd1') -Force
}

Describe 'Token authentication' {
  Context 'ConvertFrom-WPSWJwt' {
    It 'Decodes base64url payload' {
      InModuleScope WilmaPSWorker {
        $payload = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"exp":1234567890,"iss":"https://auth.example/?>>"}')).TrimEnd('=').Replace('+', '-').Replace('/', '_')
        $jwt = ConvertFrom-WPSWJwt -Token "h.$payload.s"
        $jwt.exp | Should -Be 1234567890
        $jwt.iss | Should -Be 'https://auth.example/?>>'
      }
    }

    Describe 'Wilma session roles' {
      Context 'Role names and URLs' {
        It 'Creates an active role from top-level data when Roles is empty' {
          InModuleScope WilmaPSWorker {
            $reply = [pscustomobject]@{
              LoginResult = 'OK'
              Roles = @()
              Name = 'Aino Opettaja'
              Type = 1
              PrimusId = 2
              FormKey = 'teacher:2:key'
            }

            $roles = @(ConvertTo-WPSWRoles -Reply $reply)

            $roles.Count | Should -Be 1
            $roles[0].Name | Should -Be 'Aino Opettaja'
            $roles[0].TypeName | Should -Be 'Opettaja'
            $roles[0].FormKey | Should -Be 'teacher:2:key'
            $roles[0].IsActive | Should -BeTrue
          }
        }

        It 'Creates no role when neither Roles nor top-level role data is present' {
          InModuleScope WilmaPSWorker {
            $reply = [pscustomobject]@{ LoginResult = 'OK'; Roles = @() }
            @(ConvertTo-WPSWRoles -Reply $reply).Count | Should -Be 0
          }
        }

        It 'Maps Wilma role types to names' {
          InModuleScope WilmaPSWorker {
            ConvertTo-WPSWRoleTypeName -Type 1 | Should -Be 'Opettaja'
            ConvertTo-WPSWRoleTypeName -Type 4 | Should -Be 'Huoltaja'
            ConvertTo-WPSWRoleTypeName -Type 7 | Should -Be 'Wilma-tunnus'
          }
        }

        It 'Prefixes role-specific API paths with the active slug' {
          InModuleScope WilmaPSWorker {
            $session = @{
              ActiveRole = @{ Slug = '/!0186' }
            }
            Resolve-WPSWRolePath -Session $session -Path '/messages/index_json' |
              Should -Be '/!0186/messages/index_json'
            Resolve-WPSWRolePath -Session $session -Path '/!0186/messages/index_json' |
              Should -Be '/!0186/messages/index_json'
            Resolve-WPSWRolePath -Session @{ ActiveRole = @{ Slug = $null } } -Path '/messages/index_json' |
              Should -Be '/messages/index_json'
          }
        }
      }

      Context 'Set-WPSWRole' {
        It 'Switches by slug and updates the active form key' {
          InModuleScope WilmaPSWorker {
            $teacher = [pscustomobject]@{
              Name = 'Opettaja'; Type = 1; TypeName = 'Opettaja'; PrimusId = 86
              Slug = '/!0186'; FormKey = 'teacher:86:key'; IsActive = $false
            }
            $guardian = [pscustomobject]@{
              Name = 'Huoltaja'; Type = 4; TypeName = 'Huoltaja'; PrimusId = 2498
              Slug = '/!044486'; FormKey = 'guardian:2498:key'; IsActive = $true
            }
            $session = @{
              Auth = @{ Mode = 'Cookie' }
              WilmaSession = @{}
              config = @{ url = 'https://wilma.example' }
              Result = @{ FormKey = $guardian.FormKey }
              Roles = @($teacher, $guardian)
              ActiveRole = $guardian
            }

            Mock Get-WPSWCurrentSession { $session }
            Mock Invoke-RestMethod {
              @{
                FormKey = 'teacher:86:new-key'
                Name = 'Opettaja'
                Type = 1
                PrimusId = 86
                Slug = '/!0186'
              }
            }

            $role = Set-WPSWRole -Role '/!0186'

            $role.IsActive | Should -BeTrue
            $guardian.IsActive | Should -BeFalse
            $session.Result.FormKey | Should -Be 'teacher:86:new-key'
            $session.ActiveRole.Slug | Should -Be '/!0186'
            Should -Invoke Invoke-RestMethod -Times 1 -ParameterFilter {
              $Uri -eq 'https://wilma.example/!0186/index_json'
            }
          }
        }

        It 'Rejects an unknown role' {
          InModuleScope WilmaPSWorker {
            $role = [pscustomobject]@{
              Name = 'Opettaja'; Type = 1; TypeName = 'Opettaja'; PrimusId = 86
              Slug = '/!0186'; FormKey = 'teacher:86:key'; IsActive = $true
            }
            $session = @{
              Result = @{}
              Roles = @($role)
              ActiveRole = $role
            }
            Mock Get-WPSWCurrentSession { $session }

            { Set-WPSWRole -Role 'Tuntematon' } | Should -Throw '*ei loydy*'
          }
        }
      }
    }
  }

  Context 'Session creation output' {
    BeforeEach {
      InModuleScope WilmaPSWorker {
        $script:WilmaSession = [Microsoft.PowerShell.Commands.WebRequestSession]::new()
        $script:LoginHeaders = @{}
        $script:loginReply = @{
          LoginResult = 'OK'
          FormKey = 'account-key'
          Roles = @(
            @{ Name = 'Account'; Type = 7; PrimusId = 1; FormKey = 'account-key' }
            @{ Name = 'Teacher'; Type = 1; PrimusId = 2; Slug = '/!012'; FormKey = 'teacher-key' }
          )
        }
        Mock Get-WPSWConfig {
          @{
            url = 'https://wilma.example'
            apikey = 'key'
            cred = [pscredential]::new('user', (ConvertTo-SecureString 'password' -AsPlainText -Force))
          }
        }
        Mock Get-SHA1StringHash { 'hash' }
        Mock Invoke-RestMethod {
          if ($Method -eq 'Post') { $script:loginReply }
          else { @{ SessionID = 'session' } }
        }
      }
    }

    It 'returns only a session and writes no information message by default' {
      InModuleScope WilmaPSWorker {
        $output = @(New-WPSWSession 6>&1)

        $output.Count | Should -Be 1
        $output[0] | Should -BeOfType [hashtable]
        $output[0].ActiveRole.Name | Should -Be 'Account'
        $output[0].Roles.Count | Should -Be 2
      }
    }

    It 'makes the role announcement available through the verbose stream' {
      InModuleScope WilmaPSWorker {
        $output = @(Connect-WPSWSession -Verbose 4>&1)

        @($output | Where-Object { $_ -isnot [System.Management.Automation.VerboseRecord] }).Count | Should -Be 0
        @($output | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] -and $_.Message -match 'Account.*Teacher' }).Count | Should -Be 1
        $session = Get-WPSWCurrentSession
        $session | Should -BeOfType [hashtable]
        $session.ActiveRole.Name | Should -Be 'Account'
        @(Get-WPSWRole).Count | Should -Be 2
      }
    }

    It 'returns only the session for a legacy login with an empty Roles array' {
      InModuleScope WilmaPSWorker {
        $script:loginReply = @{
          LoginResult = 'OK'; Roles = @(); Name = 'Teacher'; Type = 1
          PrimusId = 2; FormKey = 'teacher-key'
        }
        $output = @(New-WPSWSession 6>&1)

        $output.Count | Should -Be 1
        $output[0] | Should -BeOfType [hashtable]
        $output[0].ActiveRole.Name | Should -Be 'Teacher'
      }
    }
  }

  Context 'Get-WPSWRequestHeader' {
    It 'Returns given headers for cookie sessions' {
      InModuleScope WilmaPSWorker {
        $session = @{ Auth = @{ Mode = 'Cookie' } }
        $headers = Get-WPSWRequestHeader -Session $session -Headers @{ dnt = 1 }
        $headers.dnt | Should -Be 1
        $headers.ContainsKey('Authorization') | Should -BeFalse
      }
    }

    It 'Adds Bearer header for token sessions' {
      InModuleScope WilmaPSWorker {
        $session = @{ Auth = @{ Mode = 'Token'; AccessToken = 'abc'; RefreshToken = 'r'; Issuer = 'https://auth.example'; ExpiresAt = [DateTime]::UtcNow.AddMinutes(10) } }
        $headers = Get-WPSWRequestHeader -Session $session -Headers @{ dnt = 1 }
        $headers.Authorization | Should -Be 'Bearer abc'
        $headers.dnt | Should -Be 1
      }
    }
  }

  Context 'Update-WPSWToken' {
    It 'Does not refresh a token that is still valid' {
      InModuleScope WilmaPSWorker {
        Mock Invoke-RestMethod {}
        Mock New-WPSWSession {}
        $session = @{ Auth = @{ Mode = 'Token'; AccessToken = 'abc'; RefreshToken = 'r'; Issuer = 'https://auth.example'; ExpiresAt = [DateTime]::UtcNow.AddMinutes(10) } }
        Update-WPSWToken -Session $session
        Should -Invoke Invoke-RestMethod -Times 0
        Should -Invoke New-WPSWSession -Times 0
      }
    }

    It 'Refreshes token close to expiration and stores both new tokens' {
      InModuleScope WilmaPSWorker {
        Mock Invoke-RestMethod { @{ access_token = 'new-at'; refresh_token = 'new-rt'; expires_in = 300 } }
        Mock New-WPSWSession {}
        $session = @{ Auth = @{ Mode = 'Token'; AccessToken = 'abc'; RefreshToken = 'old-rt'; Issuer = 'https://auth.example/'; ExpiresAt = [DateTime]::UtcNow.AddSeconds(20) } }
        Update-WPSWToken -Session $session
        Should -Invoke Invoke-RestMethod -Times 1 -ParameterFilter {
          $Uri -eq 'https://auth.example/api/v1/token' -and $Method -eq 'Post' -and
          $Body.grant_type -eq 'refresh_token' -and $Body.refresh_token -eq 'old-rt'
        }
        $session.Auth.AccessToken | Should -Be 'new-at'
        $session.Auth.RefreshToken | Should -Be 'new-rt'
        $session.Auth.ExpiresAt | Should -BeGreaterThan ([DateTime]::UtcNow.AddSeconds(250))
        Should -Invoke New-WPSWSession -Times 0
      }
    }

    It 'Logs in again when refresh fails' {
      InModuleScope WilmaPSWorker {
        Mock Invoke-RestMethod { throw 'refresh failed' }
        Mock New-WPSWSession { @{ Site = 'x'; Auth = @{ Mode = 'Token'; AccessToken = 'fresh' } } }
        $session = @{ Site = 'x'; Auth = @{ Mode = 'Token'; AccessToken = 'abc'; RefreshToken = 'r'; Issuer = 'https://auth.example'; ExpiresAt = [DateTime]::UtcNow.AddSeconds(20) } }
        Update-WPSWToken -Session $session
        Should -Invoke New-WPSWSession -Times 1
        $session.Auth.AccessToken | Should -Be 'fresh'
      }
    }

    It 'Logs in again without sending an already expired token' {
      InModuleScope WilmaPSWorker {
        Mock Invoke-RestMethod {}
        Mock New-WPSWSession { @{ Site = 'x'; Auth = @{ Mode = 'Token'; AccessToken = 'fresh' } } }
        $session = @{ Site = 'x'; Auth = @{ Mode = 'Token'; AccessToken = 'abc'; RefreshToken = 'r'; Issuer = 'https://auth.example'; ExpiresAt = [DateTime]::UtcNow.AddSeconds(-5) } }
        Update-WPSWToken -Session $session
        Should -Invoke Invoke-RestMethod -Times 0
        Should -Invoke New-WPSWSession -Times 1
      }
    }
  }
}
