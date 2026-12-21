# External Asset Drop Zone (`assets/incoming/`)

Place manually downloaded free Roblox/3D packs here before importing into `AssetKit` / `ReplicatedStorage.FrameworkAssets`:

- **Recommended CC0 sources (free, commercial-safe, no attribution needed):**
  - [Kenney.nl](https://kenney.nl/assets) (City, Nature, Platformer, Furniture, Food, UI)
  - [Quaternius](https://quaternius.com) (Animated Animals, Monsters, Stylized Nature, Fantasy)
  - [Poly Pizza](https://poly.pizza) (search low-poly `.glb` / `.fbx` models)
- **Manual BuiltByBit downloads:**
  - Any free `.rbxm`, `.rbxmx`, `.rbxl`, `.rbxlx` you download yourself.

## Safe Import & Backdoor Scan
Run from the repo root:
```powershell
node scripts/import-kit.mjs assets/incoming
```
- XML files (`.rbxmx`, `.rbxlx`) are scanned for `Script`, `LocalScript`, `ModuleScript`, and suspicious patterns (`require(id)`, `getfenv`, `setfenv`, `loadstring`, `HttpService`).
- Unsafe scripts are stripped into `<name>.sanitized.<ext>` and a JSON catalog snippet is printed for `src/framework/capabilities/AssetKit/shared/Catalog.lua`.
- Do NOT commit raw third-party archives to Git unless their license allows redistribution.
