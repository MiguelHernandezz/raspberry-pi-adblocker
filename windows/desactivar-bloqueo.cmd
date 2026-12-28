@echo off
rem Devuelve el DNS automatico a este equipo.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -Wait -ArgumentList '-NoProfile -Command Set-DnsClientServerAddress -InterfaceAlias Wi-Fi -ResetServerAddresses; Clear-DnsClientCache'"
powershell -NoProfile -Command "Get-DnsClientServerAddress -InterfaceAlias Wi-Fi | Format-Table AddressFamily,ServerAddresses"
pause
