--!strict
-- Keyboard shortcuts: 1/2/3 pick the matching draft card.

local UserInputService = game:GetService("UserInputService")

local Style = require(script.Parent.Style)

local Keys = {}

function Keys.bind(api: any)
    api.inputConn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
        if gameProcessed or not api.backdrop.Visible then
            return
        end
        local index = Style.indexFor(input.KeyCode)
        if index and api.currentCards[index] then
            api.pickCard(api.currentCards[index])
        end
    end)
end

return Keys
