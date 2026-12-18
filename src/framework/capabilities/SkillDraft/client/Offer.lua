--!strict
-- Shows an incoming draft: clears the row, builds each card and opens the window.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Card = require(script.Parent.Card)
local Style = require(script.Parent.Style)

local Offer = {}

local function clearCards(row: Frame)
    for _, child in ipairs(row:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

function Offer.bind(api: any, theme: Theme.Spec)
    api.offerEvent.OnClientEvent:Connect(function(cards: { any })
        clearCards(api.row)
        api.currentCards = cards
        local font = Style.font(theme.Font)
        for index, card in ipairs(cards) do
            Card.build(api.row, card, index, theme, font, api.pickCard)
        end
        api.backdrop.Visible = true
    end)
end

return Offer
