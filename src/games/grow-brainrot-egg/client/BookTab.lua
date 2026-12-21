--!strict
-- Renders the Collection Book tab (pet actions, toggles, milestones, and 3D pet previews).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local MilestoneCards = require(script.Parent.MilestoneCards)
local PetActions = require(script.Parent.PetActions)
local UiTheme = require(script.Parent.UiTheme)

type AddCard = (string, Color3, (() -> ())?, any?) -> ()

return function(state: any, remotes: { [string]: RemoteEvent }, t: (string) -> string, add: AddCard)
    PetActions.render(state, remotes, t, add)
    add(t("best"), UiTheme.GOLD, function()
        remotes.PetOptions:FireServer("best")
    end)
    if state.ownedPasses and state.ownedPasses.super_magnet then
        local sOn, aOn = state.autoSell == true, state.autoSmash == true
        add(t("sell") .. (if sOn then "\nON" else "\nOFF"), if sOn then UiTheme.GREEN else UiTheme.BG_TOP, function()
            remotes.PetOptions:FireServer(not sOn)
        end)
        add(
            t("auto_smash") .. (if aOn then "\nON" else "\nOFF"),
            if aOn then UiTheme.GREEN else UiTheme.BG_TOP,
            function()
                remotes.PetOptions:FireServer("autoSmash", not aOn)
            end
        )
    end
    MilestoneCards.render(state, remotes, t, add)
    for _, b in ipairs(Brainrots.list()) do
        local ok = state.collection and state.collection[b.id]
        local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
        local txt = (if ok then b.name else "???") .. "\n" .. b.rarity
        local preview = if ok then { kind = "pet", id = b.id, color = col } else nil
        local bg = if ok then col:Lerp(Color3.fromRGB(48, 34, 96), 0.35) else Color3.fromRGB(36, 30, 68)
        add(txt, bg, nil, preview)
    end
end
