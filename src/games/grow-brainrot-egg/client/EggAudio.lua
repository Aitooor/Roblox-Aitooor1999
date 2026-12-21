--!strict
local Brainrots = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.Brainrots)
local Theme = require(script.Parent.UiTheme)

return function(gui: ScreenGui, remotes: any, audio: any)
    local play = audio.play
    local lastHit = -math.huge
    local combo = 0
    remotes.HitVfx.OnClientEvent:Connect(function(_, _, _, broken: boolean)
        local now = os.clock()
        combo = if now - lastHit < 1.4 then math.min(6, combo + 1) else 0
        lastHit = now
        audio.spec.Sfx.Hit.Pitch = 1 + combo * 0.055
        play("Hit")
        if broken then
            play("Break")
            task.delay(0.25, play, "Coin")
        end
    end)

    local active = false
    remotes.BossSync.OnClientEvent:Connect(function(boss: any)
        if boss.active and not active then
            play("Alarm")
        end
        active = boss.active == true
    end)

    remotes.Hatched.OnClientEvent:Connect(function(items: { any })
        for _, item in items do
            local pet = Brainrots.byId(item.id)
            if pet and (pet.rarity == "Mythic" or pet.rarity == "Secret") then
                play("Pulse")
                task.delay(0.44, play, "Win")
                break
            end
        end
    end)

    local button = Theme.pillButton(gui, "♫ ON", Theme.BG_TOP, UDim2.new(1, -82, 0, 80), UDim2.fromOffset(72, 38))
    button.Name = "MusicToggle"
    local muted = false
    button.Activated:Connect(function()
        muted = not muted
        button.Text = if muted then "♫ OFF" else "♫ ON"
        if muted then
            audio.ambient:Pause()
        else
            audio.ambient:Resume()
        end
    end)

    local function bind(child: Instance)
        if child:IsA("GuiButton") then
            child.Activated:Connect(function()
                play("Click")
            end)
        end
    end
    gui.DescendantAdded:Connect(bind)
    for _, child in gui:GetDescendants() do
        bind(child)
    end
end
