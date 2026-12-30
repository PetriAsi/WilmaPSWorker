---
external help file: WilmaPSWorker-help.xml
Module Name: WilmaPSWorker
online version:
schema: 2.0.0
---

# Connect-WPSWSession

## SYNOPSIS
Connects to wilma site and  selects primusquery credentials

## SYNTAX

```
Connect-WPSWSession [[-site] <String>] [<CommonParameters>]
```

## DESCRIPTION
Connect to wilma site, establish websession and selects primusquery credentials to use.
When multiple roles are available, use `-Verbose` to display the active role and
the available roles. Use `Get-WPSWRole` to list roles at any time.

## EXAMPLES

### EXAMPLE 1
```
Connect-WPSWSession
```

Connects to default site

### EXAMPLE 2
```
Connect-WPSWSession -site "testsite"
```

Connects to named site

## PARAMETERS

### -site
Server name, set with New-WPSWSite and Set-WPSWSite

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: DEFAULT
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

## RELATED LINKS
