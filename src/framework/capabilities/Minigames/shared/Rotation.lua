--!strict
-- Pure Minigames rotation math: default modes, deterministic mode selection, and banner formatting.

local Rotation = {}

export type ModeSpec = { Id: string, Title: string, Subtitle: string, Duration: number, Reward: number }

local DEFAULT_MODES: { ModeSpec } = {
    {
        Id = "CoinFrenzy",
        Title = "Coin Frenzy",
        Subtitle = "Collect bonus coins around the arena!",
        Duration = 60,
        Reward = 50,
    },
    {
        Id = "ZoneControl",
        Title = "Zone Control",
        Subtitle = "Hold the central zone to score!",
        Duration = 60,
        Reward = 75,
    },
    {
        Id = "SpeedTrial",
        Title = "Speed Trial",
        Subtitle = "Race through the course before time runs out!",
        Duration = 60,
        Reward = 60,
    },
}

Rotation.DEFAULT_MODES = DEFAULT_MODES

function Rotation.resolve(config: any): { ModeSpec }
    local raw = if type(config) == "table" then config.Minigames else nil
    local list = if type(raw) == "table" then raw.Modes else nil
    if type(list) == "table" then
        local valid: { ModeSpec } = {}
        for _, e: any in ipairs(list) do
            if
                type(e) == "table"
                and type(e.Id) == "string"
                and e.Id ~= ""
                and type(e.Title) == "string"
                and e.Title ~= ""
                and type(e.Duration) == "number"
                and e.Duration > 0
            then
                table.insert(valid, {
                    Id = e.Id,
                    Title = e.Title,
                    Subtitle = if type(e.Subtitle) == "string" then e.Subtitle else "",
                    Duration = e.Duration,
                    Reward = if type(e.Reward) == "number" and e.Reward >= 0 then e.Reward else 50,
                })
            end
        end
        if #valid > 0 then
            return valid
        end
    end
    local out: { ModeSpec } = {}
    for _, mode in ipairs(DEFAULT_MODES) do
        table.insert(out, table.clone(mode))
    end
    return out
end

function Rotation.pickMode(modes: { ModeSpec }, index: number): ModeSpec?
    local count = #modes
    if count == 0 then
        return nil
    end
    return modes[((math.floor(index) - 1) % count) + 1]
end

function Rotation.formatBanner(mode: ModeSpec?, remaining: number): (string, string)
    if not mode then
        return "Intermission", "Waiting for next minigame"
    end
    return mode.Title, `{mode.Subtitle} ({math.max(0, math.ceil(remaining))}s)`
end

return Rotation
