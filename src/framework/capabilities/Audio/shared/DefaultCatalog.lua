--!strict
-- Curated default SFX catalog shared across all games.

export type SfxDef = {
    id: string,
    volume: number,
    pitch: number,
}

local DefaultCatalog = {}

DefaultCatalog.SFX = {
    UiClick = { id = "rbxassetid://6895079853", volume = 0.45, pitch = 1.05 },
    UiOpen = { id = "rbxassetid://9118823108", volume = 0.35, pitch = 1.15 },
    UiClose = { id = "rbxassetid://9118823108", volume = 0.30, pitch = 0.85 },
    CoinPop = { id = "rbxassetid://131961136", volume = 0.35, pitch = 1.18 },
    HatchTick = { id = "rbxassetid://6895079853", volume = 0.40, pitch = 1.35 },
    HatchRare = { id = "rbxassetid://12222200", volume = 0.55, pitch = 1.10 },
    HatchLegendary = { id = "rbxassetid://1843529634", volume = 0.60, pitch = 1.00 },
    ChestOpen = { id = "rbxassetid://12222200", volume = 0.55, pitch = 0.95 },
    LevelUp = { id = "rbxassetid://12222200", volume = 0.60, pitch = 1.25 },
    ErrorBuzz = { id = "rbxassetid://138081509", volume = 0.40, pitch = 0.90 },
} :: { [string]: SfxDef }

function DefaultCatalog.get(key: string): SfxDef?
    return DefaultCatalog.SFX[key]
end

function DefaultCatalog.listKeys(): { string }
    local keys: { string } = {}
    for k in pairs(DefaultCatalog.SFX) do
        table.insert(keys, k)
    end
    table.sort(keys)
    return keys
end

return DefaultCatalog
