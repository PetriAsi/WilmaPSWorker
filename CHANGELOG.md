# Change Log

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/)
and this project adheres to [Semantic Versioning](http://semver.org/).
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

