--!strict
-- Live 3D BillboardGui countdown labels for plaza FreeChest and VipChest (Spanish-first, 0 mojibake).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ChestRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.ChestRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local ClientLocale = require(script.Parent.ClientLocale)
local NumberFormat = require(script.Parent.NumberFormat)

local ChestTimers = {}

local CHEST_PARTS = {
    { part = "FreeChest", id = "free_chest", fallback = "COFRE GRATIS" },
    { part = "VipChest", id = "vip_chest", fallback = "COFRE VIP" },
}
local COLOR_READY = Color3.fromRGB(82, 255, 168)
local COLOR_WAIT = Color3.fromRGB(255, 212, 68)

local started = false
local chestClaims: { [string]: number } = {}

local function findLabel(partName: string): TextLabel?
    local world = Workspace:FindFirstChild("BrainrotWorld")
    local body = if world then world:FindFirstChild(partName) else nil
    local gui = if body then body:FindFirstChildWhichIsA("BillboardGui") else nil
    if gui then
        gui.Size = UDim2.fromOffset(180, 28)
        gui.MaxDistance = 18
    end
    return if gui then gui:FindFirstChildWhichIsA("TextLabel") else nil
end

local function refreshLabels()
    local locale = ClientLocale.get()
    local now = os.time()
    for _, entry in ipairs(CHEST_PARTS) do
        local lbl = findLabel(entry.part)
        local spec = ChestRules.byId(entry.id)
        if lbl and spec then
            local left = ChestRules.timeLeft(chestClaims[entry.id], now, spec.cooldown)
            local rawTitle = LocalePack.t(locale, entry.id)
            local title = if rawTitle == entry.id then entry.fallback else rawTitle
            local rawReady = LocalePack.t(locale, "chest_ready")
            local readyText = if rawReady == "chest_ready" then "\u{00A1}LISTO!" else rawReady
            if left <= 0 then
                lbl.Text = `{title} \u{2022} {readyText}`
                lbl.TextColor3 = COLOR_READY
            else
                lbl.Text = `{title} \u{2022} {NumberFormat.timer(left)}`
                lbl.TextColor3 = COLOR_WAIT
            end
        end
    end
end

function ChestTimers.start(remotes: { [string]: RemoteEvent })
    if started then
        return
    end
    started = true
    ClientLocale.onChange(refreshLabels)
    local sync = remotes.StateSync
    if sync then
        sync.OnClientEvent:Connect(function(state: any)
            if type(state) == "table" and type(state.chestClaims) == "table" then
                chestClaims = state.chestClaims
                refreshLabels()
            end
        end)
    end
    task.spawn(function()
        while true do
            refreshLabels()
            task.wait(1)
        end
    end)
end

return ChestTimers
