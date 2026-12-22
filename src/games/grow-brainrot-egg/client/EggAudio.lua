--!strict
local Brainrots = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.Brainrots)
local buildMusicButton = require(script.Parent.MusicButton)
local buildLanguageButton = require(script.Parent.LanguageButton)
local WorldLocalizer = require(script.Parent.WorldLocalizer)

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

    buildMusicButton(gui, audio)
    buildLanguageButton(gui, remotes.SetLanguage)
    WorldLocalizer.start()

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
