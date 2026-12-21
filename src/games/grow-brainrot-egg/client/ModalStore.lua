--!strict
-- Renders Avatars, Store, and Rewards tabs inside the Arcade Purple modal.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Avatars = require(ReplicatedStorage.Games.GrowBrainrotEgg.Avatars)
local GiftPanel = require(script.Parent.GiftPanel)
local MasteryCards = require(script.Parent.MasteryCards)
local MonetizationIds = require(ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)
local NumberFormat = require(script.Parent.NumberFormat)
local QuestCards = require(script.Parent.QuestCards)
local UiTheme = require(script.Parent.UiTheme)

local ModalStore = {}
local MILESTONES = { "2m", "5m", "10m", "15m", "25m", "45m" }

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
                addCard(a.name .. "\n—", UiTheme.BG_DARK, nil)
                continue
            end
            local owned = state.ownedAvatars and state.ownedAvatars[tostring(a.id)]
            local equipped = state.equippedAvatar == a.id
            local status = if equipped
                then t("owned")
                elseif owned then t("equip")
                elseif a.source == "coins" then NumberFormat.compact(a.cost) .. " / R$" .. tostring(a.robux)
                else "R$ " .. tostring(a.robux)
            local color = if equipped
                then UiTheme.GREEN
                elseif owned then UiTheme.BG_TOP
                else Color3.fromRGB(112, 48, 146)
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
    elseif tab == "store" then
        for _, prod in ipairs(MonetizationIds.list()) do
            local owned = prod.kind == "pass" and state.ownedPasses and state.ownedPasses[prod.key]
            local label = prod.label .. "\n" .. (if owned then t("purchased") else "R$ " .. tostring(prod.robux))
            addCard(label, if owned then UiTheme.GREEN else Color3.fromRGB(122, 72, 186), function()
                if not owned then
                    remotes.BuyRobuxItem:FireServer(prod.key)
                end
            end)
        end
        GiftPanel.render(state, remotes, t, addCard)
        return true
    elseif tab == "rewards" then
        local spins = state.freeSpins or 0
        addCard(t("spin_now") .. "\nx" .. tostring(spins), UiTheme.GOLD, function()
            remotes.SpinWheel:FireServer()
        end)
        QuestCards.render(state, remotes, t, addCard)
        MasteryCards.render(state, remotes, t, addCard)
        for i, label in ipairs(MILESTONES) do
            local claimed = state.claimedPlaytime and state.claimedPlaytime[tostring(i)]
            local txt = label .. "\n" .. (if claimed then t("claimed") else t("claim"))
            addCard(txt, if claimed then UiTheme.GREEN else UiTheme.BG_TOP, function()
                remotes.ClaimPlaytime:FireServer(i)
            end)
        end
        require(script.Parent.SeasonCards).render(state, remotes, t, addCard)
        return true
    end
    return false
end

return ModalStore
