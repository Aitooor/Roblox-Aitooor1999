--!strict
-- Builds the public API table (notify / setStat / announce) bound to one HUD state.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Util = require(ReplicatedStorage.Framework.Core.Util)
local Store = require(script.Parent.Store)
local Types = require(script.Parent.Types)

local ANNOUNCE_SECONDS = 2.6

return function(current: Types.State): any
    return {
        notify = function(text: string)
            if Store.get() == current then
                current.queue:push(text)
            end
        end,
        setStat = function(id: string, value: number)
            if Store.get() ~= current then
                return
            end
            local label = current.labels[id]
            local suffix = current.suffixes[id]
            if label and suffix then
                label.Text = `{Util.formatNumber(value)} {suffix}`
            end
        end,
        announce = function(title: string, subtitle: string?)
            if Store.get() ~= current then
                return
            end
            current.bannerGen += 1
            local gen = current.bannerGen
            current.bannerTitle.Text = title
            local sub = subtitle or ""
            current.bannerSubtitle.Text = sub
            current.bannerSubtitle.Visible = sub ~= ""
            current.bannerFrame.Visible = true
            task.delay(ANNOUNCE_SECONDS, function()
                if Store.get() == current and current.bannerGen == gen then
                    current.bannerFrame.Visible = false
                end
            end)
        end,
    }
end
