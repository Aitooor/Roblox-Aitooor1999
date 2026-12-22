--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local eggs = require(shared.Eggs)
local pack = require(shared.LocalePack)
local ClientLocale = require(script.Parent.ClientLocale)
local journeyText = require(script.Parent.JourneyText)
return function(pads: Instance, starter: boolean)
    local locale = ClientLocale.get()
    local gift = journeyText("gift")
    for _, egg in eggs.list() do
        local pad = pads:FindFirstChild("Pad_Egg_" .. egg.id)
        if not pad then
            continue
        end
        local price = eggs.quote(egg, workspace:GetServerTimeNow())
        local name = pack.t(locale, egg.nameKey)
        local free = starter and egg.id == "meteor_egg"
        local sign = pad:FindFirstChildWhichIsA("TextLabel", true)
        if sign then
            sign.Text = if free then "🎁 " .. gift else name .. " • " .. price
        end
        for _, n in { 1, 3 } do
            local prompt = pad:FindFirstChild("PromptX" .. n)
            if prompt and prompt:IsA("ProximityPrompt") then
                prompt.ObjectText = name
                prompt.ActionText = if free and n == 1 then gift else "×" .. n .. " • " .. n * price
            end
        end
    end
end
