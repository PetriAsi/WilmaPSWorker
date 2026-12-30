---
external help file: WilmaPSWorker-help.xml
Module Name: WilmaPSWorker
schema: 2.0.0
---

# Get-WPSWSchedule

## SYNOPSIS
Gets a Wilma schedule.

## SYNTAX

### OwnSchedule
```
Get-WPSWSchedule [-Date <DateTime>] [-Mobile] [<CommonParameters>]
```

### ExportedSchedule
```
Get-WPSWSchedule [-Date <DateTime>] [-Mobile] -PrimusType <String> -PrimusId <Int32> [<CommonParameters>]
```

### ExtendedSchedule
```
Get-WPSWSchedule -StartDate <DateTime> -EndDate <DateTime> [-Teachers <Int32[]>]
[-Personnel <Int32[]>] [-Students <Int32[]>] [-Rooms <Int32[]>] [-AllTeachers]
[-AllPersonnel] [-AllStudents] [-AllRooms] [-Filter <Hashtable>] [<CommonParameters>]
```
