--!strict
return function(add: any, theme: any)
    local rules = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
    local total = 0
    for _, spec in rules.list() do
        total += spec.weight
    end
    for _, spec in rules.list() do
        add(spec.label .. "\n" .. tostring(spec.weight / total * 100) .. "%", theme.BG_TOP, nil)
    end
end
