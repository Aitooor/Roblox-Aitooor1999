# Ciudad • Puerta Azul

This recovery copy adds Ciudad to Aldo's local Ceredy v6 export. The exact original
XML SHA-256 is e4480080b48ca3dc75c0bb68ff433faf5f9de86129a19174a79da8c4cc4d1801.
Use studio-backups/Pueblo.rbxlx to test the complete map in Studio. Keep this
private test copy separate from the published place. The Rojo source project
alone does not include the Pueblo scenery. To reproduce the combined XML from
the exact original, run `python -I tests/ciudad/assemble.py INPUT.rbxlx NEW.rbxlx`.
The adapter refuses a different input hash or an existing output.

## Pánico 67

Enter the blue gate at Casa 7. Collect toast in a chain with gaps under 3.6 s.
Three pieces power the next generator instantly, seven grant a 6.7 s overdrive.
Use Q, gamepad X or the touch button to sprint and stun the monster up close.
The three event types change scoring, movement and monster speed.
Score and best score are local to the session. Get four circuits running, gather
the survivors in the center and touch three pink seals. A dark station resets
the seals. At four minutes multiplayer switches to sudden death.

Captures use the shared Suspenso screen, Tienda inventory and existing Continuacion product.
The ReceiptLedger SecondChance module validates the offer identity and deadline.
A valid return restores the player to the center with five seconds of protection.
Studio only simulates the transaction. Never publish backup refs directly.
Run luau tests/ciudad/check.lua. Verify real multiplayer, controls and receipts
in a controlled test before release.

## Pueblo DEV (Aura67 Games)

- Private Team Create experience: universe `10791055759`, place `78512411467281`.
- Official production experience (never overwrite from DEV): universe `10790258069`, place `90894382439911`.
- `Catalogo.lua` keeps `ventas = false` outside the official experience and sets `simulacion = true` in both Studio and `Pueblo DEV` so Aitor and Aldo can test the full shop/continuation flow from the live Roblox client without real Robux charges.
- `Progreso.lua` and `Tienda.lua` also guard pass ownership checks and `ProcessReceipt` to `game.GameId == 10790258069`.
- Never publish directly from `backup/*` refs or untested `Pueblo DEV` states. Verify privacy, sound asset access and multiplayer in `Pueblo DEV` before promoting changes to the official place.
