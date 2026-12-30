---
external help file: WilmaPSWorker-help.xml
Module Name: WilmaPSWorker
schema: 2.0.0
---

# Set-WPSWRole

## SYNOPSIS
Switches the active role in the current Wilma session.

## SYNTAX

```
Set-WPSWRole [-Role] <String> [<CommonParameters>]
```

## DESCRIPTION
Activates a role by slug, Primus ID, or exact role name. The role's form key and slug are stored in the current session.

Wilma role-specific URLs and POST form keys are then used from the selected role.

## PARAMETERS

### -Role

The role slug, Primus ID, or exact role name.

Role slugs include the leading slash, for example `/!0186`.

```yaml
Type: String
Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

## EXAMPLES

### EXAMPLE 1
```
Set-WPSWRole -Role '/!0186'
```

Activates the role identified by the Wilma role slug.

### EXAMPLE 2
```
Set-WPSWRole -Role 86
```

Activates the role identified by PrimusId 86.

### EXAMPLE 3
```
Set-WPSWRole -Role 'Aino Opettaja'
```

Activates the role by its exact displayed name.

## INPUTS

None.

## OUTPUTS

### System.Management.Automation.PSCustomObject

Returns the activated role object.

## NOTES

Use `Get-WPSWRole` to list available slugs, names and Primus identifiers.
