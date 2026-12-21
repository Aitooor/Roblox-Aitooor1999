--!strict
-- Renders player-to-player gift selector and gift cards inside the Store tab.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GiftCatalog = require(ReplicatedStorage.Games.GrowBrainrotEgg.GiftCatalog)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local GiftPanel = {}
local selectedIndex = 1

local function otherPlayers(): { Player }
    local list: { Player } = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Players.LocalPlayer then
            table.insert(list, plr)
        end
    end
    return list
end

function GiftPanel.render(
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?) -> ()
)
    local others = otherPlayers()
    local target: Player? = nil
    if #others > 0 then
        selectedIndex = ((selectedIndex - 1) % #others) + 1
        target = others[selectedIndex]
        addCard(`{t("gift_to")}: {target.DisplayName}`, UiTheme.GOLD, function()
            selectedIndex = (selectedIndex % #others) + 1
        end)
    else
        addCard("\u{1F381} Regalar\nCon amigos", Color3.fromRGB(72, 58, 128), nil)
    end
    local coins = tonumber(state and state.coins) or 0
    for _, gift in ipairs(GiftCatalog.list()) do
        local label = `{gift.label}\n{NumberFormat.compact(gift.cost)} {t("coins")}`
        local canAfford = coins >= gift.cost
        local color = if target and canAfford then Color3.fromRGB(190, 74, 152) else UiTheme.BG_DARK
        addCard(
            label,
            color,
            if target
                then function()
                    remotes.SendGift:FireServer(target.UserId, gift.id)
                end
                else nil
        )
    end
end

return GiftPanel
