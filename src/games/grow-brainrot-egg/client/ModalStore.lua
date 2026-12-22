--!strict
-- Renders Avatars, Store, and Rewards tabs inside the Arcade Purple modal (vibrant colors + 3D previews).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Avatars = require(ReplicatedStorage.Games.GrowBrainrotEgg.Avatars)
local GiftPanel = require(script.Parent.GiftPanel)
local MasteryCards = require(script.Parent.MasteryCards)
local MonetizationIds = require(ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)
local NumberFormat = require(script.Parent.NumberFormat)
local Prices = require(script.Parent.ProductPrices)
local QuestCards = require(script.Parent.QuestCards)
local UiTheme = require(script.Parent.UiTheme)

local ModalStore = {}
local MILESTONES = { "2m", "5m", "10m", "15m", "25m", "45m" }
local PASS_COLOR = Color3.fromRGB(116, 66, 224)
local PROD_COLOR = Color3.fromRGB(224, 118, 42)

function ModalStore.render(
    tab: string,
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?, any?) -> (),
    navigate: (string) -> (),
    refresh: () -> ()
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
    elseif tab == "coin_packs" then
        require(script.Parent.CoinShop)(state, remotes, t, addCard, refresh)
        return true
    elseif tab == "store" then
        addCard(t("coins_pack") .. "\n" .. "R$", UiTheme.GOLD, function()
            navigate("coin_packs")
        end)
        for _, prod in ipairs(MonetizationIds.list(game.GameId)) do
            local owned = prod.kind == "pass" and state.ownedPasses and state.ownedPasses[prod.key]
            local price = Prices.get(prod.id, prod.kind, refresh)
            local label = prod.label
                .. "\n"
                .. (if owned then t("purchased") elseif price then "R$ " .. tostring(price) else t("unavailable"))
            local cardColor = if owned
                then Color3.fromRGB(46, 196, 128)
                elseif prod.kind == "pass" then PASS_COLOR
                else PROD_COLOR
            addCard(
                label,
                cardColor,
                if not owned and price
                    then function()
                        navigate("product:" .. prod.key)
                    end
                    else nil
            )
        end
        GiftPanel.render(state, remotes, t, addCard)
        return true
    elseif tab == "rewards" then
        local spins = state.freeSpins or 0
        addCard(t("odds") .. "\n" .. t("spin_now"), UiTheme.BG_TOP, function()
            navigate("spin_odds")
        end)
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
