--!strict
-- Starts client visual subsystems and hides unused framework chrome.

local Players = game:GetService("Players")

local function startAll(gui: ScreenGui, remotes: { [string]: RemoteEvent })
    require(script.Parent.ToolVisual).start(remotes)
    require(script.Parent.PetFollowCombat).start(remotes)
    require(script.Parent.HatchReveal)(gui, remotes.Hatched)
    require(script.Parent.PetMotion)()
    require(script.Parent.HitFeedback).start(remotes, gui)
    require(script.Parent.WheelSpinVfx).start(remotes)
    require(script.Parent.SkyMeteors).start()
    require(script.Parent.BossVictoryVfx).start(remotes)
    require(script.Parent.ChestTimers).start(remotes)
    require(script.Parent.CoinOrbs).start(remotes)
    require(script.Parent.PlazaLocalizer).start()
    require(script.Parent.GuideBeam).start()
    require(script.Parent.TutorialFlow).start(gui)
    task.spawn(require(script.Parent.PlazaShowcase))
    task.defer(function()
        local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
        local stats = pg and pg:FindFirstChild("Feedback") and pg.Feedback:FindFirstChild("Stats")
        if stats and stats:IsA("GuiObject") then
            stats.Visible = false
        end
    end)
end

return startAll
