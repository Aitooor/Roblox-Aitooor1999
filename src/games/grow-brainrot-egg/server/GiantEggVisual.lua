--!strict
local shared = game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg
local Mutations = require(shared.Mutations)
local GiantEggRules = require(shared.GiantEggRules)

return function(n: any, p: any)
    if not n or not n.model.Parent then
        return
    end
    local lv, en, mutId = p.giantEggLevel or 1, p.giantEggEnergy or 0, p.giantEggMutation or "normal"
    local mut, goal = Mutations.byId(mutId) or Mutations.list()[1], GiantEggRules.energyGoal(lv)
    local stage, scale = GiantEggRules.stageFor(en, goal)
    local col = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    pcall(function()
        if n.egg:IsA("Model") then
            n.egg:ScaleTo(scale * 0.85)
        elseif n.egg:IsA("BasePart") then
            n.egg.Size = Vector3.new(3.2, 4.2, 3.2) * scale
        end
    end)
    n.hl.FillColor, n.light.Color, n.lbl.TextColor3 = col, col, col:Lerp(Color3.new(1, 1, 1), 0.35)
    n.lbl.Text =
        string.format("\u{1F95A} HUEVO Nv.%d\nFase %d/5 • %d/%d \u{26A1} • %s", lv, stage, en, goal, mut.id)
end
