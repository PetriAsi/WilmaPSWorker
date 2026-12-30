---
external help file: WilmaPSWorker-help.xml
Module Name: WilmaPSWorker
schema: 2.0.0
---

# Get-WPSWRole

## SYNOPSIS
Lists roles available in the current Wilma session.

## SYNTAX

```
Get-WPSWRole [<CommonParameters>]
```

## DESCRIPTION
Returns one object for each role returned by Wilma. Each object contains the role name,
Wilma role type, localized type name, Primus identifier, slug, role-specific form key,
and active status.

An empty result means that the current session contains no role information.

## EXAMPLES

### EXAMPLE 1
```
Get-WPSWRole
```

Lists all roles and marks the active role with `IsActive`.

## INPUTS

None.

## OUTPUTS

### System.Management.Automation.PSCustomObject

Each object includes `Name`, `Type`, `TypeName`, `PrimusId`, `Slug`, `FormKey`, and `IsActive`.

## NOTES

Use `Set-WPSWRole` to change the active role.
