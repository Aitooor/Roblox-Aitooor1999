# Simulator UI

The shared `Ui` capability supplies a simulator palette, responsive sizing, visual feedback,
modal shells and confirmation surfaces. Grow a Brainrot Egg uses these components for its HUD,
menus and purchase confirmations. The HUD uses eight original MOKUVA icons
from `assets/ui/grow-brainrot-egg`, with procedural previews as fallbacks.
The migration adds no paid assets.

## Fixed pages and purchases

Grow a Brainrot Egg renders six cards per page using the shared PageModel and PageControls.
Eleven color-coded navigation tabs remain visible, including eggs, tools, rewards, trade and rebirth.
The modal header displays the current coin balance and each card distinguishes actions from status.
The page remains selected during state updates. Navigation supports touch and gamepad.
Coin-pack product IDs live in FallbackPacks and are scoped by universe ID. DEV and production each have six
amounts (50, 500, 5,000, 50,000, 500,000 and 5,000,000) with four prices each. The
first pack costs 5, 7, 9 or 12 Robux and the largest costs 100, 140, 180 or 240.
Each completed purchase advances the price tier up to the fourth tier. Each ID grants one fixed amount.
Unconfigured products remain unavailable. Test receipts without spending Robux.

## Configure a game

Set the preset in the game manifest and override individual theme fields when needed.

```lua
Config = {
    Ui = {
        Title = "My Simulator",
        Preset = "Simulator",
        Accent = { 73, 201, 255 },
    },
}
```

`Theme.normalise` validates fields and copies the preset before applying overrides. The default
palette remains available when no preset is specified. `ArcadePurple` selects the existing
arcade palette.

## Reuse the components

The shared realm exposes `Layout`, `SimulatorTheme` and `Theme`. Client modules under
`Framework.Capability.Ui` provide `Visual`, `Responsive`, `ModalSurface` and `DialogSurface`.
`Responsive` binds a screen's scale to the camera viewport and sets its `CompactHud` attribute.
`Visual` supplies corners, strokes, gloss and button feedback. Set `ReducedEffects` on the
screen to suppress feedback animation.

Modal and dialog factories accept colors and return their created instances. The game owns
navigation, callbacks, localization and server requests. Confirmation results must still be
validated by the server.

## Grow a Brainrot Egg

The desktop HUD uses a vertical menu rail. Compact viewports use a two-column rail below the
health indicator, leaving the movement and jump controls clear. Modal tabs support existing
LB/RB navigation, B to close and focus restoration during refresh.

For validation, run `scripts/verify.sh`, then playtest the DEV experience on desktop and a
landscape phone simulator. Check the health indicator, page navigation, confirmation buttons,
focus and the Studio output. Physical controller behavior requires a controller playtest.
