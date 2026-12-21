--!strict
local Players = game:GetService("Players")
local chat = game:GetService("TextChatService")
chat.OnIncomingMessage = function(message: TextChatMessage)
    local source = message.TextSource
    local player = source and Players:GetPlayerByUserId(source.UserId)
    if player and player:GetAttribute("EggVIP") then
        local props = Instance.new("TextChatMessageProperties")
        props.PrefixText = '<font color="#ffca3f">[VIP]</font> ' .. message.PrefixText
        return props
    end
    return nil
end
