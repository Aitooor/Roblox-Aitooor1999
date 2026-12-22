--!strict
-- Avatar collection and gifting.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Avatars = require(ReplicatedStorage.Games.GrowBrainrotEgg.Avatars)
local GiftPanel = require(script.Parent.GiftPanel)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local ModalStore = {}

function ModalStore.render(
    tab: string,
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?, any?) -> ()
): boolean
    if tab == "avatars" then
        for _, a in ipairs(Avatars.list()) do
            local skins = ReplicatedStorage:FindFirstChild("SkinsR15")
            if not skins or not skins:FindFirstChild(tostring(a.id)) then
                addCard(a.name .. "\n-", UiTheme.BG_DARK, nil)
                continue
            end
            local owned = state.ownedAvatars and state.ownedAvatars[tostring(a.id)]
            local equipped = state.equippedAvatar == a.id
            local status = if equipped
                then t("owned")
                elseif owned then t("equip")
                elseif a.source == "coins" then NumberFormat.compact(a.cost)
                else t("robux_fast")
            local color = if equipped
                then Color3.fromRGB(46, 196, 128)
                elseif owned then Color3.fromRGB(82, 124, 244)
                else Color3.fromRGB(168, 62, 196)
            addCard(a.name .. "\n" .. status, color, function()
                if owned then
                    remotes.EquipAvatar:FireServer(a.id)
                else
                    remotes.BuyAvatar:FireServer(a.id)
                end
            end, { kind = "avatar", id = a.id })
        end
        GiftPanel.render(state, remotes, t, addCard)
        return true
    end
    return false
end

return ModalStore
