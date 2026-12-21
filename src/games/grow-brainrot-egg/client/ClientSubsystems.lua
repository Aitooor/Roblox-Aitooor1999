--!strict
-- Starts client visual subsystems and hides unused framework chrome.

local Players = game:GetService("Players")

local function hideOwnBadge(character: Model)
    local function hide(item: Instance)
        if item.Name == "EggVIP" and item:IsA("BillboardGui") then
            item.Enabled = false
        end
    end
    for _, item in character:GetDescendants() do
        hide(item)
    end
    character.DescendantAdded:Connect(hide)
end

local function startAll(gui: ScreenGui, remotes: { [string]: RemoteEvent })
    local player = Players.LocalPlayer
    player.CharacterAdded:Connect(hideOwnBadge)
    if player.Character then
        hideOwnBadge(player.Character)
    end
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
    task.spawn(function()
        local feedback = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Feedback", 10)
        if not feedback then
            return
        end
        for _, name in { "Stats", "HealthBar" } do
            local chrome = feedback:WaitForChild(name, 10)
            if chrome and chrome:IsA("GuiObject") then
                chrome.Visible = false
            end
        end
    end)
end

return startAll
