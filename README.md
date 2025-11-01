# rv_safezone

- Restricts **non‑police** inside Safe Zones (police exempt).
- Clean **ox_lib** banner with configurable prefix (UI name).
- Strong **anti‑flicker** weapon handling (holster + hide model).
- **ox_inventory** hook to block drawing via inventory.
- Dynamic job updates (**ESX/QBCore**).
- **Persistent** `/setsafezone <radius>` saved to `zones.json` (server‑wide).
- **Chat suggestion**: `/setsafezone [radius]` (removes old `/setjob` hint).

## Install
1. Put the folder in your resources, e.g. `resources/[local]/rv_safezone`.
2. `server.cfg`:
   ```cfg
   ensure ox_lib
   ensure rv_safezone
   ```

## Usage
- `/setsafezone 150` → creates a zone at your current position with radius 150.
- `/setsafezone` → radius defaults to 100.

The zone is saved to **zones.json** and loaded on restart. All clients receive the update immediately.

> To restrict who can use the command, add **ACE** permissions on your server (this resource doesn’t enforce permissions by itself).

## Config
See `config.lua` for police jobs list, banner text/UI name, anti‑flicker timing, and defaults.

## Peview
YouTube link: [RV SCRIPTS | FIVEM SAFE ZONE FREE ESX\QBCORE](https://youtu.be/CMwlIaNnxbo)
