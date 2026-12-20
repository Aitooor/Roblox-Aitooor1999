-- La presencia en el porche, verificada por el servidor, determina el grupo.
local VoteMath = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Framework")
        :WaitForChild("Capability")
        :WaitForChild("RoomVote")
        :WaitForChild("VoteMath")
)
local M = { replayGroup = VoteMath.replayGroup }

function M.inside(pos, door)
    return VoteMath.insideZone(pos, door, 10.5, 7)
end

function M.poll(players, root, door, state)
    local count = 0
    local votes = { 0, 0, 0 }
    for p, d in players do
        local r = root(p)
        local humanoid = r and r.Parent and r.Parent:FindFirstChildOfClass("Humanoid")
        local near = humanoid and humanoid.Health > 0 and M.inside(r.Position, door) or false
        if not near then
            d.vote = nil
        end
        if near then
            count += 1
            if d.vote then
                votes[d.vote] += 1
            end
        end
        if d.queued ~= near then
            d.queued = near
            p:SetAttribute("EnPuerta", near)
            p:SetAttribute("Voto", nil)
        end
    end
    local level = VoteMath.tally(votes, 2)
    for i, n in votes do
        if state:GetAttribute("Votos" .. i) ~= n then
            state:SetAttribute("Votos" .. i, n)
        end
    end
    if state:GetAttribute("Grupo") ~= count then
        state:SetAttribute("Grupo", count)
    end
    if state:GetAttribute("Nivel") ~= level then
        state:SetAttribute("Nivel", level)
    end
    return count, level
end

function M.rules(level, count)
    local normal = math.clamp(1 + math.ceil(count / 2), 2, 4)
    if level == 1 then
        return {
            total = math.clamp(math.ceil(count / 2), 1, 3),
            guards = 1,
            scent = 6,
            charge = 1.3,
            delay = 5,
            base = 10.9,
            run = 15.5,
            vision = 36,
            hearing = 17,
            shield = 4.5,
        }
    elseif level == 3 then
        return {
            total = math.clamp(count + 1, 3, 4),
            guards = math.min(5, 2 + math.floor(count / 2)),
            scent = 10,
            charge = 2.4,
            delay = 9,
            base = 13.15,
            run = 19.1,
            vision = 55,
            hearing = 27,
            shield = 0,
        }
    end
    return {
        total = normal,
        guards = math.clamp(math.ceil(count / 2), 1, 3),
        scent = 8,
        charge = 1.85,
        delay = 7,
        base = 13,
        run = 18,
        vision = 47,
        hearing = 22,
        shield = 2.5,
    }
end

return M
