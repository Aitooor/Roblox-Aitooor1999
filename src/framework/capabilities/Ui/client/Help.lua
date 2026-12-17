--!strict
-- Help: a menu that can only ever be empty is a dead button, so it always carries a HOW TO PLAY tab,
-- drawn from the game's `Config.Help` when it has one. It needs no server and no capability.

local DEFAULT_LINES = {
    "Move with WASD, jump with Space.",
    "Run into the glowing things to collect them.",
    "Spend coins on upgrades, claim the daily reward, climb the ranking.",
}

local Help = {}

function Help.install(config: any, render: (string, string, { any }, (string) -> ()) -> ())
    local help = if type(config) == "table" then config.Help else nil
    local lines = if type(help) == "table" and type(help.Lines) == "table" then help.Lines else DEFAULT_LINES
    local helpRows: { any } = {}
    for index, line in ipairs(lines) do
        table.insert(helpRows, {
            Id = `help_{index}`,
            Label = tostring(line),
            Value = "",
            Action = "none",
            Enabled = false,
        })
    end
    render(
        "help",
        if type(help) == "table" and type(help.Title) == "string" then help.Title else "HOW TO PLAY",
        helpRows,
        function() end
    )
end

return Help
