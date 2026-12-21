--!strict
local State = require(script.Parent.PlayerState)
local Confirm = require(script.Parent.ConfirmAction)
local Actions = require(script.Parent.FloorPadActions)
local Eggs = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)

return function(player: Player, egg: any, r: any, count: number, pad: BasePart)
    local p = State.get(player)
    if count == 1 and p.starterEgg and egg.id == "meteor_egg" and (p.eggs[egg.id] or 0) > 0 then
        Actions.hatch(player, egg, r, 1)
        return
    end
    local cost = Eggs.quote(egg, workspace:GetServerTimeNow()) * count
    Confirm.ask(
        player,
        r,
        { kind = "egg", name = egg.nameKey, count = count, cost = cost, balance = p.coins },
        function()
            local root = player.Character and player.Character.PrimaryPart
            if
                root
                and (root.Position - pad.Position).Magnitude <= 20
                and cost == Eggs.quote(egg, workspace:GetServerTimeNow()) * count
            then
                Actions.hatch(player, egg, r, count)
            end
        end
    )
end
