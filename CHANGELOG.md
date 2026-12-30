# Change Log

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/)
and this project adheres to [Semantic Versioning](http://semver.org/).

## [0.6] - 2026-12-30

### Added

- Added `Get-WPSWRole` and `Set-WPSWRole` support for listing and switching session roles.
- Added role-specific URL handling for Wilma API calls.
- Added support for login responses where `Roles` is empty, using top-level role data as the fallback.
- Added complete `Get-WPSWSchedule` support for own schedules, exported resource schedules, and extended schedules.
- Added schedule parameters for mobile output, resource filters, date ranges, and all-resource searches.
- Added comment-based help and Markdown help documentation for role and schedule commands.

### Changed

- Replaced the incorrect message implementation in `Get-WPSWSchedule` with a complete schedule implementation.
- Updated build and module versions to `0.6`.

### Fixed

- Keep role announcements out of normal script output; use `Connect-WPSWSession -Verbose` to display them.
- Return only the session object from session creation when a role is activated.

## [0.5] - 2026-12-30

### Added

- Session role support: the first returned Wilma role is activated by default, with `Get-WPSWRole` and `Set-WPSWRole` commands for listing and switching roles.

## [0.4] - 2026-12-30

### Added

- Support for Wilma token based authentication (`__Host-Wilma2AT` / `__Host-Wilma2RT`). Detected on every login, falls back to the session cookie when no token cookies are present.
- Access token is refreshed before it expires, with a new login if refresh fails.

### Fixed
- Fixed multisite configuration and session initialization.
- Fixed site lookup and configuration handling for default and named sites.

### Changed
- Switched verbose operational output to debug output across session, message, schedule, recipient, attachment, and printout commands.

