--!strict
-- SkillDraft (client): themed 3-card roguelike draft modal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Keys = require(script.Keys)
local Offer = require(script.Offer)
local Panel = require(script.Panel)

local SkillDraft = { Id = "SkillDraft" }
local DEFINITION = { Folder = "SkillDraft", Events = { "Offer", "Pick" }, Functions = {} }

function SkillDraft.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local api: any = Panel.build(Players.LocalPlayer, theme)
    api.offerEvent = remotes.Offer :: RemoteEvent
    api.pickEvent = remotes.Pick :: RemoteEvent
    api.currentCards = {}
    return api
end

function SkillDraft.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")

    api.pickCard = function(card: any)
        if not api.backdrop.Visible then
            return
        end
        api.backdrop.Visible = false
        api.currentCards = {}
        api.pickEvent:FireServer(card.Id)
        if feedback then
            feedback.notify(`Picked {card.Title}!`)
        end
    end

    Keys.bind(api)
    Offer.bind(api, api.theme)
end

function SkillDraft.Destroy(_ctx: any, api: any)
    if api.inputConn then
        api.inputConn:Disconnect()
        api.inputConn = nil
    end
    api.gui:Destroy()
end

return SkillDraft
