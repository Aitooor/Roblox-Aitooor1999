--!strict
-- Default talent nodes used when the game supplies none.

local Types = require("./TreeTypes")

local nodes: { Types.Node } = {
    {
        Id = "power",
        Title = "Power",
        Branch = "Combat",
        MaxRank = 5,
        BaseCost = 50,
        CostScale = 1.5,
        Requires = {},
        Bonuses = { Damage = 2 },
    },
    {
        Id = "crit",
        Title = "Precision",
        Branch = "Combat",
        MaxRank = 3,
        BaseCost = 100,
        CostScale = 2,
        Requires = { power = 2 },
        Bonuses = { CritChance = 0.05 },
    },
    {
        Id = "swift",
        Title = "Swiftness",
        Branch = "Mobility",
        MaxRank = 5,
        BaseCost = 40,
        CostScale = 1.4,
        Requires = {},
        Bonuses = { Speed = 1 },
    },
    {
        Id = "greed",
        Title = "Greed",
        Branch = "Economy",
        MaxRank = 4,
        BaseCost = 80,
        CostScale = 1.8,
        Requires = { swift = 1 },
        Bonuses = { CoinMult = 0.1 },
    },
}

return nodes
