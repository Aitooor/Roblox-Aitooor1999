--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local frame, rotate = CFrame.new, CFrame.Angles
local v = Vector3.new

type OffsetPart = { part: Part, offset: CFrame }
type ArmRig = { sleeve: Part, cuff: Part, glove: Part }
type LegRig = { leg: Part, boot: Part, buckle: Part }

local WAYPOINTS: { Vector3 } = {
    v(6, 3.25, 36),
    v(-16, 3.25, 32),
    v(-28, 3.25, 16),
    v(-28, 3.25, -16),
    v(-14, 3.25, -28),
    v(14, 3.25, -28),
    v(28, 3.25, -14),
    v(28, 3.25, 16),
    v(18, 3.25, 32),
}

local function angleDelta(fromYaw: number, toYaw: number): number
    local diff = (toYaw - fromYaw + math.pi) % (math.pi * 2) - math.pi
    return diff
end

local function isEligible(pl: Player): (boolean, Vector3?)
    local ch = pl.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp:IsA("BasePart") then
        return false, nil
    end
    if pl:GetAttribute("EnCiudad") or pl:GetAttribute("EnCeredy") then
        return false, nil
    end
    local pos = hrp.Position
    if math.abs(pos.X) > 46 or math.abs(pos.Z) > 46 or pos.Y > 20 then
        return false, nil
    end
    return true, pos
end

local function avoidStatue(pos: Vector3, stepVec: Vector3): Vector3
    local candidate = pos + stepVec
    local flat = Vector2.new(candidate.X, candidate.Z)
    local dist = flat.Magnitude
    local minR = 14.5
    if dist < minR then
        local radial = if dist > 0.01 then flat / dist else Vector2.new(0, 1)
        local tangent = Vector2.new(-radial.Y, radial.X)
        local move2 = Vector2.new(stepVec.X, stepVec.Z)
        if move2:Dot(tangent) < 0 then
            tangent = -tangent
        end
        local slid = radial * minR + tangent * math.max(move2.Magnitude, 0.05)
        return v(slid.X, pos.Y, slid.Y)
    end
    return candidate
end

local function mayor(parent: Instance): (number, number) -> ()
    local model = Instance.new("Model")
    model.Name = "Mayor67"

    local bodyParts: { OffsetPart } = {}
    local headParts: { OffsetPart } = {}

    local function makePart(size: Vector3, hex: string, mat: Enum.Material?, shape: Enum.PartType?): Part
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Size = size
        p.Color = Color3.fromHex(hex)
        if mat then
            p.Material = mat
        end
        if shape then
            p.Shape = shape
        end
        p.Parent = model
        return p
    end

    local function addBody(
        size: Vector3,
        hex: string,
        offset: CFrame,
        mat: Enum.Material?,
        shape: Enum.PartType?
    ): Part
        local p = makePart(size, hex, mat, shape)
        table.insert(bodyParts, { part = p, offset = offset })
        return p
    end

    local function addHead(
        size: Vector3,
        hex: string,
        offset: CFrame,
        mat: Enum.Material?,
        shape: Enum.PartType?
    ): Part
        local p = makePart(size, hex, mat, shape)
        table.insert(headParts, { part = p, offset = offset })
        return p
    end

    local navy = "1b2247"
    local crimson = "9f1f3a"
    local gold = "ffc949"
    local cream = "fff6e5"
    local skin = "ffca94"
    local trousers = "1c1d33"
    local bootHex = "12121e"

    -- Torso: royal navy coat, crimson inner vest, shirt collar, bow tie, coat tails & sash
    addBody(v(2.04, 2.05, 1.06), navy, frame())
    addBody(v(1.06, 1.88, 0.14), crimson, frame(0, -0.02, -0.51))
    addBody(v(0.76, 0.34, 0.18), cream, frame(0, 0.84, -0.52))
    addBody(v(0.46, 0.2, 0.2), gold, frame(0, 0.66, -0.56))
    addBody(v(0.38, 2.48, 0.11), gold, rotate(0, 0, 0.72) * frame(0, 0, -0.58), Enum.Material.SmoothPlastic)
    -- Coat tails at the back
    addBody(v(0.84, 0.9, 0.16), navy, frame(-0.5, -1.25, 0.52) * rotate(0.16, 0, 0))
    addBody(v(0.84, 0.9, 0.16), navy, frame(0.5, -1.25, 0.52) * rotate(0.16, 0, 0))
    -- 4 gold coat buttons
    for _, side in { -1, 1 } do
        for _, by in { 0.25, -0.35 } do
            addBody(
                v(0.18, 0.18, 0.12),
                gold,
                frame(side * 0.62, by, -0.55),
                Enum.Material.Metal,
                Enum.PartType.Ball
            )
        end
    end
    -- Glowing "67" chest medallion
    local medal = addBody(
        v(0.56, 0.56, 0.14),
        "ffe47a",
        frame(-0.22, -0.1, -0.62),
        Enum.Material.Neon,
        Enum.PartType.Cylinder
    )
    medal.CFrame = rotate(0, math.pi / 2, 0)
    -- Update cylinder orientation offset for clean flat face forward
    bodyParts[#bodyParts].offset = frame(-0.24, -0.12, -0.62) * rotate(0, math.pi / 2, 0)

    local medalGui = Instance.new("BillboardGui")
    medalGui.Size = UDim2.fromOffset(30, 18)
    medalGui.StudsOffsetWorldSpace = v(0, 0, 0)
    medalGui.AlwaysOnTop = false
    medalGui.MaxDistance = 24
    medalGui.Parent = medal
    local medalLabel = Instance.new("TextLabel")
    medalLabel.Size = UDim2.fromScale(1, 1)
    medalLabel.BackgroundTransparency = 1
    medalLabel.Font = Enum.Font.GothamBlack
    medalLabel.TextSize = 13
    medalLabel.Text = "67"
    medalLabel.TextColor3 = Color3.fromHex("1b2247")
    medalLabel.Parent = medalGui

    -- Head: face, eyebrows, rosy cheeks, monocle, curled handlebar moustache & royal top hat
    local head = addHead(v(1.68, 1.32, 1.32), skin, frame(0, 1.66, 0))
    for _, side in { -1, 1 } do
        addHead(v(0.17, 0.24, 0.1), "18142a", frame(side * 0.34, 1.78, -0.67))
        addHead(v(0.32, 0.08, 0.1), "5a3228", frame(side * 0.34, 1.98, -0.67) * rotate(0, 0, -side * 0.14))
        addHead(v(0.24, 0.12, 0.06), "ff948a", frame(side * 0.56, 1.54, -0.65))
        -- Handlebar moustache
        addHead(v(0.56, 0.17, 0.14), "5a3228", frame(side * 0.24, 1.44, -0.69) * rotate(0, 0, -side * 0.22))
        addHead(v(0.22, 0.16, 0.14), "5a3228", frame(side * 0.52, 1.51, -0.7) * rotate(0, 0, side * 0.48))
    end
    -- Golden-rimmed monocle with cyan translucent lens on right eye
    addHead(v(0.46, 0.46, 0.08), gold, frame(0.34, 1.78, -0.71), Enum.Material.Metal, Enum.PartType.Ball)
    local lens = addHead(v(0.34, 0.34, 0.1), "72fff0", frame(0.34, 1.78, -0.73), Enum.Material.Glass)
    lens.Transparency = 0.45
    -- Monocle chain
    addHead(v(0.06, 0.85, 0.06), gold, frame(0.58, 1.38, -0.66) * rotate(0, 0, -0.18), Enum.Material.Metal)

    -- Royal Top Hat (brim, crown, crimson band, gold buckle & mint/gold feather)
    addHead(v(2.6, 0.18, 2.02), navy, frame(0, 2.34, 0))
    addHead(v(1.74, 1.12, 1.52), navy, frame(0, 2.94, 0))
    addHead(v(1.8, 0.22, 1.58), crimson, frame(0, 2.52, 0))
    addHead(v(0.34, 0.28, 0.09), gold, frame(0, 2.52, -0.82), Enum.Material.Metal)
    addHead(v(0.18, 0.68, 0.1), "65ffda", frame(0.92, 2.86, 0.06) * rotate(0, 0, -0.35), Enum.Material.Neon)

    -- Floating greeting bubble
    local bubble = Instance.new("BillboardGui")
    bubble.Name = "MayorBubble"
    bubble.Size = UDim2.fromOffset(128, 38)
    bubble.StudsOffsetWorldSpace = v(0, 2.85, 0)
    bubble.AlwaysOnTop = true
    bubble.MaxDistance = 65
    bubble.Enabled = false
    bubble.Parent = head

    local bubbleBg = Instance.new("Frame")
    bubbleBg.Size = UDim2.fromScale(1, 1)
    bubbleBg.BackgroundColor3 = Color3.fromHex("101829")
    bubbleBg.BackgroundTransparency = 0.12
    bubbleBg.BorderSizePixel = 0
    bubbleBg.Parent = bubble
    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 10)
    bCorner.Parent = bubbleBg
    local bStroke = Instance.new("UIStroke")
    bStroke.Color = Color3.fromHex(gold)
    bStroke.Thickness = 2
    bStroke.Parent = bubbleBg
    local bLabel = Instance.new("TextLabel")
    bLabel.Size = UDim2.fromScale(1, 1)
    bLabel.BackgroundTransparency = 1
    bLabel.Font = Enum.Font.GothamBlack
    bLabel.TextSize = 20
    bLabel.Text = "6 7!! 🔥"
    bLabel.TextColor3 = Color3.fromHex(gold)
    bLabel.Parent = bubbleBg

    -- Articulated arms (navy sleeves, gold cuffs, white gloves)
    local arms: { [number]: ArmRig } = {}
    local legs: { [number]: LegRig } = {}
    for _, side in { -1, 1 } do
        arms[side] = {
            sleeve = makePart(v(0.8, 1.38, 0.82), navy),
            cuff = makePart(v(0.86, 0.22, 0.88), gold, Enum.Material.Metal),
            glove = makePart(v(0.84, 0.52, 0.84), cream),
        }
        legs[side] = {
            leg = makePart(v(0.88, 1.56, 0.96), trousers),
            boot = makePart(v(0.92, 0.48, 1.18), bootHex),
            buckle = makePart(v(0.32, 0.16, 0.08), gold, Enum.Material.Metal),
        }
    end

    model.Parent = parent

    -- Roaming & player-tracking 6-7 state
    local pos = WAYPOINTS[1]
    local yaw = 0.62
    local mode = "patrol"
    local waypointIdx = 2
    local targetPlayer: Player? = nil
    local greetUntil = 0
    local greetedAt: { [Player]: number } = {}
    local nextScanAt = 0
    local walkPhase = 0
    local turnBias = 1
    local stuckTime = 0

    local castParams = RaycastParams.new()
    castParams.FilterType = Enum.RaycastFilterType.Exclude
    castParams.RespectCanCollide = true

    local steerAngles = { 0, 35, -35, 68, -68, 102, -102, 138, -138 }

    local function isClear(originPos: Vector3, dir: Vector3, probeDist: number): boolean
        local nextPt = originPos + dir * probeDist
        if math.abs(nextPt.X) > 44 or math.abs(nextPt.Z) > 44 then
            return false
        end
        if Vector2.new(nextPt.X, nextPt.Z).Magnitude < 14.5 then
            return false
        end
        local hit = workspace:Spherecast(v(originPos.X, originPos.Y + 0.4, originPos.Z), 1.45, dir * probeDist, castParams)
        return hit == nil
    end

    local function stepSafe(curPos: Vector3, desiredDir: Vector3, stepLen: number): (Vector3, Vector3, boolean)
        local excludes: { Instance } = { model }
        for _, pl in Players:GetPlayers() do
            if pl.Character then
                table.insert(excludes, pl.Character)
            end
        end
        castParams.FilterDescendantsInstances = excludes

        local probeDist = math.max(stepLen + 2.4, 3.4)
        for _, deg in steerAngles do
            local ang = math.rad(deg * turnBias)
            local dir = rotate(0, ang, 0):VectorToWorldSpace(desiredDir)
            dir = v(dir.X, 0, dir.Z)
            if dir.Magnitude > 0.01 then
                dir = dir.Unit
                if isClear(curPos, dir, probeDist) then
                    if deg < 0 then
                        turnBias = -1
                    elseif deg > 0 then
                        turnBias = 1
                    end
                    local nextPos = curPos + dir * stepLen
                    return v(math.clamp(nextPos.X, -44, 44), curPos.Y, math.clamp(nextPos.Z, -44, 44)), dir, true
                end
            end
        end
        return avoidStatue(curPos, v(0, 0, 0)), desiredDir, false
    end

    local function findNextPlayer(now: number): (Player?, Vector3?)
        local bestPl: Player? = nil
        local bestPos: Vector3? = nil
        local bestDist = math.huge
        for _, pl in Players:GetPlayers() do
            local ok, pPos = isEligible(pl)
            if ok and pPos and (now - (greetedAt[pl] or -999)) >= 14 then
                local d = (pPos - pos).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPl = pl
                    bestPos = pPos
                end
            end
        end
        return bestPl, bestPos
    end

    return function(t: number, dt: number)
        local stepDt = math.min(dt, 0.1)
        local moving = false
        local moveSpeed = 0

        if mode == "patrol" then
            if t >= nextScanAt then
                nextScanAt = t + 0.5
                local foundPl = findNextPlayer(t)
                if foundPl then
                    targetPlayer = foundPl
                    mode = "approach"
                end
            end
            if mode == "patrol" then
                local goal = WAYPOINTS[waypointIdx]
                local delta = v(goal.X - pos.X, 0, goal.Z - pos.Z)
                if delta.Magnitude < 2.2 then
                    waypointIdx = (waypointIdx % #WAYPOINTS) + 1
                    stuckTime = 0
                else
                    moveSpeed = 8.5
                    local stepLen = math.min(delta.Magnitude, moveSpeed * stepDt)
                    local newPos, chosenDir, moved = stepSafe(pos, delta.Unit, stepLen)
                    if moved then
                        pos = newPos
                        stuckTime = 0
                        local wantYaw = math.atan2(-chosenDir.X, -chosenDir.Z)
                        yaw += angleDelta(yaw, wantYaw) * math.min(1, stepDt * 6.5)
                        moving = true
                    else
                        stuckTime += stepDt
                        if stuckTime > 1.2 then
                            waypointIdx = (waypointIdx % #WAYPOINTS) + 1
                            turnBias = -turnBias
                            stuckTime = 0
                        end
                    end
                end
            end
        elseif mode == "approach" then
            local ok, pPos = false, nil
            if targetPlayer and targetPlayer.Parent == Players then
                ok, pPos = isEligible(targetPlayer)
            end
            if not ok or not pPos then
                targetPlayer = nil
                mode = "patrol"
            else
                local delta = v(pPos.X - pos.X, 0, pPos.Z - pos.Z)
                local dist = delta.Magnitude
                if dist <= 7.5 then
                    mode = "greet"
                    greetUntil = t + 4.5
                    stuckTime = 0
                else
                    moveSpeed = 11.5
                    local stepLen = math.min(dist - 6, moveSpeed * stepDt)
                    local newPos, chosenDir, moved = stepSafe(pos, delta.Unit, stepLen)
                    if moved then
                        pos = newPos
                        stuckTime = 0
                        local wantYaw = math.atan2(-chosenDir.X, -chosenDir.Z)
                        yaw += angleDelta(yaw, wantYaw) * math.min(1, stepDt * 8.5)
                        moving = true
                    else
                        stuckTime += stepDt
                        if stuckTime > 1.2 then
                            targetPlayer = nil
                            mode = "patrol"
                            turnBias = -turnBias
                            stuckTime = 0
                        end
                    end
                end
            end
        elseif mode == "greet" then
            local ok, pPos = false, nil
            if targetPlayer and targetPlayer.Parent == Players then
                ok, pPos = isEligible(targetPlayer)
            end
            if not ok or not pPos or (pPos - pos).Magnitude > 28 then
                if targetPlayer then
                    greetedAt[targetPlayer] = t
                end
                targetPlayer = nil
                mode = "patrol"
            else
                local delta = v(pPos.X - pos.X, 0, pPos.Z - pos.Z)
                local dist = delta.Magnitude
                if dist > 0.1 then
                    local wantYaw = math.atan2(-delta.X, -delta.Z)
                    yaw += angleDelta(yaw, wantYaw) * math.min(1, stepDt * 11)
                end
                if dist > 11 and dist <= 22 then
                    moveSpeed = 8.0
                    local newPos, _, moved = stepSafe(pos, delta.Unit, moveSpeed * stepDt)
                    if moved then
                        pos = newPos
                        moving = true
                    end
                end
                if t >= greetUntil then
                    if targetPlayer then
                        greetedAt[targetPlayer] = t
                    end
                    targetPlayer = nil
                    local nextPl = findNextPlayer(t)
                    if nextPl then
                        targetPlayer = nextPl
                        mode = "approach"
                    else
                        waypointIdx = (waypointIdx % #WAYPOINTS) + 1
                        mode = "patrol"
                    end
                end
            end
        end

        local greeting = mode == "greet"
        bubble.Enabled = greeting

        if moving then
            walkPhase += stepDt * (moveSpeed * 0.95)
        end

        local bob = if greeting
            then 0.18 * math.abs(math.sin(t * 8.4))
            elseif moving then 0.12 * math.abs(math.sin(walkPhase))
            else 0.04 * math.sin(t * 2.5)
        local rootCF = frame(pos + v(0, bob, 0)) * rotate(0, yaw, 0)
        local headTilt = if greeting then rotate(0.08 * math.sin(t * 8.4), 0, 0.09 * math.cos(t * 4.2)) else rotate(0, 0, 0)
        local headCF = rootCF * headTilt

        for _, item in bodyParts do
            item.part.CFrame = rootCF * item.offset
        end
        for _, item in headParts do
            item.part.CFrame = headCF * item.offset
        end

        for side, arm in arms do
            local shoulder: CFrame
            if greeting then
                -- Classic 6-7 alternating palms-up weighing motion toward the player
                local lift = side * math.sin(t * 8.4)
                shoulder = rootCF * frame(side * 1.46, 0.68, -0.08) * rotate(1.42 + 0.52 * lift, 0, side * 0.2)
            elseif moving then
                local swing = side * math.sin(walkPhase) * 0.55
                shoulder = rootCF * frame(side * 1.44, 0.66, 0) * rotate(swing, 0, side * 0.08)
            else
                shoulder = rootCF * frame(side * 1.44, 0.66, 0) * rotate(0.06 * math.sin(t * 2 + side), 0, side * 0.12)
            end
            arm.sleeve.CFrame = shoulder * frame(0, -0.68, 0)
            arm.cuff.CFrame = shoulder * frame(0, -1.44, 0)
            arm.glove.CFrame = shoulder * frame(0, -1.78, 0)
        end

        for side, legRig in legs do
            local stride = if moving then -side * math.sin(walkPhase) * 0.6 else 0
            local hip = rootCF * frame(side * 0.52, -1.02, 0) * rotate(stride, 0, 0)
            legRig.leg.CFrame = hip * frame(0, -0.78, 0)
            legRig.boot.CFrame = hip * frame(0, -1.74, -0.1)
            legRig.buckle.CFrame = hip * frame(0, -1.68, -0.7)
        end
    end
end

return function(state: Instance)
    local town = workspace:WaitForChild("Pueblo")
    local current: Instance? = nil
    local poses: { [Model]: CFrame } = {}
    local dance: ((number, number) -> ())? = nil
    RunService.RenderStepped:Connect(function(dt: number)
        local fair = town:FindFirstChild("Feria")
        if not fair or state:GetAttribute("Fase") ~= "Plaza" then
            return
        end
        if current ~= fair then
            current = fair
            table.clear(poses)
            dance = mayor(fair)
            for _, item in fair:GetChildren() do
                if
                    item:IsA("Model")
                    and (
                        tonumber(item.Name)
                        or table.find({ "Alas", "Zorro", "Buho", "Rey", "Corona", "Alfombra" }, item.Name)
                    )
                then
                    poses[item] = item:GetPivot()
                end
            end
        end
        local t = os.clock()
        if dance then
            dance(t, dt)
        end
        for model, origin in poses do
            local beat = t * 2 + origin.X
            model:PivotTo(
                origin
                    * frame(0, 0.19 * math.sin(beat), 0)
                    * rotate(0, 0.24 * math.sin(beat * 0.6), 0.045 * math.cos(beat))
            )
        end
    end)
end
