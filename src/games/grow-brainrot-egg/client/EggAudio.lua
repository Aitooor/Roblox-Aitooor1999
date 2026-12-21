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

    local zone = 0
    remotes.StateSync.OnClientEvent:Connect(function()
        local char = game.Players.LocalPlayer.Character
        if not char then
            return
        end
        local z = char:GetPivot().Z
        local region = if z < -269 then 3 elseif z < -171 then 2 elseif z < -88 then 1 else 0
        if region ~= zone and region > 0 then
            play(({ "Coin", "Pulse", "Alarm" })[region])
        end
        zone = region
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

    local onColor = Color3.fromRGB(64, 178, 255)
    local offColor = Color3.fromRGB(168, 56, 92)
    local button = Theme.pillButton(gui, "\u{266B} ON", onColor, UDim2.new(1, -96, 0.15, 0), UDim2.fromOffset(78, 38))
    button.Name = "MusicToggle"
    button.ZIndex = 10
    local muted = false
    button.Activated:Connect(function()
        muted = not muted
        button.Text = if muted then "\u{266B} OFF" else "\u{266B} ON"
        button.BackgroundColor3 = if muted then offColor else onColor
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
