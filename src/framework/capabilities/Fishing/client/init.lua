--!strict
-- Fishing (client): cast button starts the timing bar; one click reels and shows the catch toast.

local Players = game:GetService("Players")

local TimingBar = require(script.TimingBar)

local Fishing = { Id = "Fishing", Depends = { "Economy" } }
local DEFINITION = { Folder = "Fishing", Events = { "Caught" }, Functions = { "Reel" } }

function Fishing.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local reelFunction = remotes.Reel :: RemoteFunction
    local feedback: any = nil

    local screen = Instance.new("ScreenGui")
    screen.Name = "Fishing"
    screen.ResetOnSpawn = false
    screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

    local bar = TimingBar.new(screen, 0.2, function(cursor: number)
        local ok, result = reelFunction:InvokeServer(cursor)
        if not feedback or type(feedback.notify) ~= "function" then
            return
        end
        if ok and type(result) == "table" then
            local shiny = result.Shiny and "Shiny " or ""
            feedback.notify(
                string.format("%s%s %.1fkg +%d", shiny, result.Fish.Name, result.WeightKg, result.ValueCoins)
            )
        else
            feedback.notify("The fish got away!")
        end
    end)

    local cast = Instance.new("TextButton")
    cast.Name = "Cast"
    cast.AnchorPoint = Vector2.new(0.5, 1)
    cast.Position = UDim2.new(0.5, 0, 1, -90)
    cast.Size = UDim2.fromOffset(120, 36)
    cast.Text = "CAST"
    cast.Parent = screen
    cast.Activated:Connect(bar.start)

    return {
        gui = screen,
        bar = bar,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Fishing.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Fishing.Destroy(_ctx: any, api: any)
    if api and api.bar then
        api.bar.destroy()
        api.gui:Destroy()
    end
end

return Fishing
