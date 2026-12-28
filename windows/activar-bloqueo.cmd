@echo off
rem Usa Pi-hole como DNS de este equipo, solo en el Wi-Fi.
rem Cambia estas direcciones por las de tu Raspberry. La IPv6 es necesaria si el
rem router reparte DNS por IPv6: sin ella, los anuncios se cuelan por esa via.
set PIHOLE_IPV4=192.168.1.10
set PIHOLE_IPV6=fe80::1234:5678:9abc:def0
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -Wait -ArgumentList '-NoProfile -Command Set-DnsClientServerAddress -InterfaceAlias Wi-Fi -ServerAddresses %PIHOLE_IPV4%,%PIHOLE_IPV6%; Clear-DnsClientCache'"
powershell -NoProfile -Command "Get-DnsClientServerAddress -InterfaceAlias Wi-Fi | Format-Table AddressFamily,ServerAddresses"
pause
