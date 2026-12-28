# Bloqueador de anuncios doméstico con una Raspberry Pi 1

Servidor DNS con [Pi-hole](https://pi-hole.net/) que bloquea anuncios, rastreadores y ventanas emergentes, montado sobre una Raspberry Pi 1 Model B con 512 MB de RAM.

> **In short:** a network-level ad blocker running on a first-generation Raspberry Pi (ARMv6, 512 MB RAM). It includes scripts for an unattended install, for finding ads that slipped through, and for safe remote shutdown from an iPhone.

## Resultado

| | |
|---|---|
| Dominios bloqueados | 227.655 (86.049 con la lista inicial) |
| Memoria disponible con todo en marcha | unos 350 MB |
| Temperatura del procesador | 42 °C |
| Recuperación tras un corte de corriente | automática |

## Cómo funciona

```mermaid
flowchart LR
    A[Portátil / iPhone] -->|consulta DNS| B[Raspberry Pi<br/>Pi-hole]
    B -->|dominio de anuncios| C[0.0.0.0<br/>bloqueado]
    B -->|resto| D[DNS público<br/>1.1.1.1]
```

Solo usan el bloqueador los equipos que se configuran para ello. El DNS del router no se cambia, así que un fallo de la Raspberry no deja sin internet al resto de la casa.

## Contenido

| Archivo | Qué hace |
|---|---|
| `scripts/instalar-pihole.sh` | Instala Pi-hole sin diálogos y lo ajusta para poca memoria |
| `scripts/buscar-anuncios.sh` | Cruza las consultas permitidas de las últimas 24 h con listas públicas, muestra lo que se ha colado y ofrece añadirlas |
| `scripts/permitir-apagado.sh` | Permite apagar por SSH sin contraseña de administrador, solo ese comando |
| `windows/*.cmd` | Activa o desactiva el bloqueo en un equipo con Windows |

## Uso

Requisitos: una Raspberry Pi 1 con Raspberry Pi OS Lite de 32 bits, SSH activado y una IP reservada en el router.

```bash
scp scripts/*.sh usuario@192.168.1.10:
ssh -t usuario@192.168.1.10 'sudo bash instalar-pihole.sh'
ssh -t usuario@192.168.1.10 'sudo bash buscar-anuncios.sh'
```

Las direcciones son de ejemplo. En `windows/activar-bloqueo.cmd` hay que poner las de tu Raspberry.

## Decisiones técnicas

- **Raspberry Pi OS Lite de 32 bits:** la Pi 1 es ARMv6 y no admite la versión de 64 bits. Sin escritorio queda más memoria libre.
- **`gpu_mem=16`:** no usa pantalla. La memoria utilizable pasó de 426 a 474 MB.
- **Historial de 30 días:** menos escrituras en la tarjeta SD.
- **Permiso de `sudo` mínimo:** el atajo del móvil solo puede ejecutar `poweroff`, y la regla se valida con `visudo` antes de instalarla.

## Problemas encontrados

| Problema | Causa | Solución |
|---|---|---|
| La instalación automática terminaba con 0 dominios bloqueados | En modo desatendido, el instalador no añade listas ni contraseña | El script las configura después |
| Los anuncios podían colarse por IPv6 | El router también reparte un DNS por IPv6 | Configurar en el equipo las dos direcciones de Pi-hole |
| La Raspberry cambió de IP | Dos cifras de la MAC invertidas en la reserva DHCP | Comparar la reserva con la MAC real y corregirla |

## Limitaciones

- No bloquea anuncios servidos desde el mismo dominio que el contenido, como los de YouTube o Twitch.
- Una VPN o un DNS cifrado en el dispositivo pueden saltarse el bloqueo.

## Privacidad

Pi-hole guarda qué dominios consulta cada equipo. Conviene avisar a quienes usen la red y proteger el panel con contraseña.

## Herramientas

Pi-hole · Raspberry Pi OS (Debian 13) · Bash · PowerShell · SQLite · SSH · DNS y DHCP. Listas de [StevenBlack](https://github.com/StevenBlack/hosts) y [HaGeZi](https://github.com/hagezi/dns-blocklists).

Proyecto personal desarrollado con ayuda de Claude Code.
