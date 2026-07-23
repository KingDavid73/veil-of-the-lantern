# Asset Placeholder Log

This project is currently using rough placeholder art while mechanics are being proven out. Anything listed here must be replaced, relicensed, or explicitly cleared before a commercial build.

## Active Placeholders

| File | Used For | Replacement Notes |
| --- | --- | --- |
| `src/textures/STNWALL.png` | Test wall and floor source texture | Replace with original environment material set. |
| `src/textures/PORTAL_A.png` | Hub/spoke portal marker A | Replace with original portal/door art. |
| `src/textures/PORTAL_B.png` | Hub/spoke portal marker B | Replace with original portal/door art. |
| `src/textures/PORTAL_C.png` | Hub/spoke portal marker C | Replace with original portal/door art. |
| `src/textures/SWITCH_GATE.png` | Third-gate wall switch texture | Replace with original switch art. |
| `src/textures/SWITCH_DOOR.png` | Hub-door wall switch texture | Replace with original switch art. |
| `src/textures/SWITCH_END.png` | End-level wall switch texture | Replace with original switch art. |
| `src/textures/SWITCH_SECRET.png` | Secret-door wall switch texture | Replace with original switch art. |
| `src/textures/HUBDOOR.png` | Physical hub sector door texture | Replace with original door/wall art. |
| `src/textures/CLDSKY.png` | Open-sky test ceiling | Replace with original skybox/sky texture. |
| `src/sprites/VKEYA0.png` | Hub key pickup | Replace with original key/item sprite. |
| `src/sprites/VBTNA0.png` | Inactive gate switch | Replace with original wall switch sprite. |
| `src/sprites/VBTNB0.png` | Active gate switch | Replace with original wall switch sprite. |
| `src/sprites/VFSTA0.png`, `src/sprites/VFSTB0.png`, `src/sprites/VFSTC0.png` | Melee weapon test frames | Replace with original first-person melee art. |
| `src/sprites/VPISA0.png`, `src/sprites/VPISB0.png` | Pistol weapon test frames and pickup | Replace with original first-person/world ranged weapon art. |
| `src/sprites/VAMOA0.png` | Test ammo icon | Replace with original ammo/item icon. |
| `src/sprites/VMLY*.png` | Melee enemy placeholder frames | Replace with original enemy art/model renders. |
| `src/sprites/VRNG*.png` | Ranged enemy placeholder frames | Replace with original enemy art/model renders. |
| `src/sprites/VORB*.png` | Ranged enemy projectile frames | Replace with original projectile/VFX art. |
| `src/graphics/*.png` | Temporary title, menu, cursor, and border graphics | Replace with original UI art and final menu/title treatment. |

## Cleared / Removed

| File | Notes |
| --- | --- |
| `src/sprites/VPORA0.png` | Removed from the build; portal actors are invisible interaction zones and portal art is now on map walls. |
| `src/sprites/VDRRA0.png` | Removed from the build; hub door is now a real tagged sector with `src/textures/HUBDOOR.png`. |
