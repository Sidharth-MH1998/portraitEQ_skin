; ============================================================================
; Shared Now Playing Measures (Windows GSMTC via NowPlayingDaemon.ps1)
; Works with Spotify, Brave/YouTube Music, Chrome, Edge, Apple Music, VLC, etc.
; ============================================================================

[MeasureStartDaemon]
Measure=Plugin
Plugin=RunCommand
Program=powershell.exe
Parameter=-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "#@#NowPlayingDaemon.ps1"
State=Hide

[MeasureCmdPrev]
Measure=Plugin
Plugin=RunCommand
Program=cmd.exe
Parameter=/c echo prev>"#@#cmd.txt"
State=Hide

[MeasureCmdToggle]
Measure=Plugin
Plugin=RunCommand
Program=cmd.exe
Parameter=/c echo toggle>"#@#cmd.txt"
State=Hide

[MeasureCmdNext]
Measure=Plugin
Plugin=RunCommand
Program=cmd.exe
Parameter=/c echo next>"#@#cmd.txt"
State=Hide

[MeasureNP]
Measure=Plugin
Plugin=WebParser
URL=file://#@#nowplaying.txt
CodePage=65001
UpdateRate=1
UpdateDivider=40
RegExp=(?siU)<status>(.*)</status>.*<app>(.*)</app>.*<title>(.*)</title>.*<artist>(.*)</artist>.*<album>(.*)</album>.*<pos>(.*)</pos>.*<dur>(.*)</dur>.*<pct>(.*)</pct>.*<playicon>(.*)</playicon>.*<coverc>(.*)</coverc>.*<coverr>(.*)</coverr>
StringIndex=1
ForceReload=1

[MeasureNP_App]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=2
Substitute="":"MEDIA"

[MeasureNP_Title]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=3
Substitute="":"Nothing Playing"

[MeasureNP_Artist]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=4
Substitute="":"Start Spotify or any media player"

[MeasureNP_Album]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=5

[MeasureNP_Pos]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=6
Substitute="":"00:00"

[MeasureNP_Dur]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=7
Substitute="":"00:00"

[MeasureNP_Pct]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=8
Substitute="":"0"

[MeasureProgress]
Measure=Calc
Formula=MeasureNP_Pct / 100
MinValue=0
MaxValue=1

[MeasureNP_Icon]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=9
IfMatch=^pause$
IfMatchAction=[!HideMeter MeterPlayIcon][!ShowMeter MeterPauseIcon][!Redraw]
IfNotMatchAction=[!ShowMeter MeterPlayIcon][!HideMeter MeterPauseIcon][!Redraw]

[MeasureNP_CoverC]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=10
Substitute="":"cover_fallback_circle.png"

[MeasureNP_CoverR]
Measure=Plugin
Plugin=WebParser
URL=[MeasureNP]
StringIndex=11
Substitute="":"cover_fallback_round.png"