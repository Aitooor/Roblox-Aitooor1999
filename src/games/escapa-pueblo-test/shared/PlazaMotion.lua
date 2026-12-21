--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local frame, rotate = CFrame.new, CFrame.Angles
local v = Vector3.new

type OffsetPart = { part: Part, offset: CFrame }
type ArmRig = { sleeve: Part, cuff: Part, glove: Part }
type LegRig = { leg: Part, boot: Part, buckle: Part }
type StatueEye = {
    lens: BasePart,
    glint: BasePart,
    lensColor: Color3,
    glintColor: Color3,
    glintCF: CFrame,
    glintSize: Vector3,
    sheen: Frame,
    lid: Frame,
    iris: Frame,
}

type NpcAgent = {
    model: Model,
    bodyParts: { OffsetPart },
    headParts: { OffsetPart },
    arms: { [number]: ArmRig },
    legs: { [number]: LegRig },
    bubble: BillboardGui,
    bubbleLabel: TextLabel,
    bubbleStroke: UIStroke,
    bubbleColor: Color3,
    prompt: ProximityPrompt,
    pos: Vector3,
    yaw: number,
    mode: string,
    waypointIdx: number,
    dirStep: number,
    patrolSpeed: number,
    targetPlayer: Player?,
    chatPartner: NpcAgent?,
    greetUntil: number,
    greetedAt: { [Player]: number },
    chatCooldown: number,
    nextScanAt: number,
    walkPhase: number,
    turnBias: number,
    stuckTime: number,
    greetIdx: number,
    pushVel: Vector3,
    pushCooldown: number,
    angryUntil: number,
    angryIdx: number,
}

type CitizenCfg = {
    name: string,
    coat: string,
    vest: string,
    accent: string,
    sleeve: string,
    pants: string,
    shoe: string,
    skin: string,
    hat: string,
    hatTop: string,
    bubbleColor: string,
    style: string,
    startIdx: number,
    dirStep: number,
    speed: number,
}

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

local PLAYER_LINES: { string } = {
    "6 7!! 🔥",
    "AURA 67!! ⚡",
    "Aura67Games GOD 🔥",
    "FULL AURA +6700 ✨",
    "SIGMA 6 7 😎",
    "AURA67 ON TOP 👑",
}

local ANGRY_LINES: { string } = {
    "¡OYE! ¡-6700 AURA! 😡",
    "¡NO ME EMPUJES, BRO! 💢",
    "¡CUIDADO CON EL AURA! 😤",
    "¡ZERO AURA, BRO! 💀😡",
    "¡EY! ¡QUE SOY DE AURA67! 🤬",
    "¡PIERDES 67 DE AURA! 😠",
}

local ANGRY_COLOR = Color3.fromHex("ff3b5c")

local NPC_CHATS: { { string } } = {
    { "AURA 67!! 🔥", "AURA67GAMES GOD!! ⚡" },
    { "¿6 7 O QUÉ? 😎", "SIEMPRE 6 7!! 🔥" },
    { "TU AURA: +6700 ✨", "NO TE REGALES 💀" },
    { "¡PURO AURA 67!", "AURA67 ON TOP 👑" },
}

local CITIZENS: { CitizenCfg } = {
    {
        name = "CiudadanoAura",
        coat = "5b2ea6",
        vest = "321a66",
        accent = "65ffda",
        sleeve = "4a238a",
        pants = "211b36",
        shoe = "ff497e",
        skin = "f7be8c",
        hat = "ff497e",
        hatTop = "65ffda",
        bubbleColor = "65ffda",
        style = "cap",
        startIdx = 4,
        dirStep = -1,
        speed = 9.0,
    },
    {
        name = "CiudadanoSigma",
        coat = "166b7a",
        vest = "0f4350",
        accent = "ffc949",
        sleeve = "ffc949",
        pants = "1b2236",
        shoe = "ffffff",
        skin = "e8a97a",
        hat = "ff576a",
        hatTop = "ffd24d",
        bubbleColor = "ff7ab3",
        style = "beanie",
        startIdx = 7,
        dirStep = 1,
        speed = 7.8,
    },
}

local function angleDelta(fromYaw: number, toYaw: number): number
    return (toYaw - fromYaw + math.pi) % (math.pi * 2) - math.pi
end

local function isEligible(pl: Player): (boolean, Vector3?)
    if not pl:GetAttribute("Activo") then
        return false, nil
    end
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

local function makeBubble(head: Part, name: string, strokeHex: string): (BillboardGui, TextLabel, UIStroke)
    local bubble = Instance.new("BillboardGui")
    bubble.Name = name
    bubble.Size = UDim2.fromOffset(172, 40)
    bubble.StudsOffsetWorldSpace = v(0, 2.95, 0)
    bubble.AlwaysOnTop = true
    bubble.MaxDistance = 68
    bubble.Enabled = false
    bubble.Parent = head

    local bubbleBg = Instance.new("Frame")
    bubbleBg.Size = UDim2.fromScale(1, 1)
    bubbleBg.BackgroundColor3 = Color3.fromHex("101829")
    bubbleBg.BackgroundTransparency = 0.1
    bubbleBg.BorderSizePixel = 0
    bubbleBg.Parent = bubble
    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 10)
    bCorner.Parent = bubbleBg
    local bStroke = Instance.new("UIStroke")
    bStroke.Color = Color3.fromHex(strokeHex)
    bStroke.Thickness = 2
    bStroke.Parent = bubbleBg
    local bLabel = Instance.new("TextLabel")
    bLabel.Size = UDim2.new(1, -10, 1, 0)
    bLabel.Position = UDim2.fromOffset(5, 0)
    bLabel.BackgroundTransparency = 1
    bLabel.Font = Enum.Font.GothamBlack
    bLabel.TextScaled = true
    bLabel.Text = "6 7!! 🔥"
    bLabel.TextColor3 = Color3.fromHex(strokeHex)
    bLabel.Parent = bubbleBg
    return bubble, bLabel, bStroke
end

local function makeTalkPrompt(torso: Part, objectText: string): ProximityPrompt
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "HablarPrompt"
    prompt.ActionText = "Hablar"
    prompt.ObjectText = objectText
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = torso
    return prompt
end

local function makePart(model: Model, size: Vector3, hex: string, mat: Enum.Material?, shape: Enum.PartType?): Part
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

local function buildMayor(parent: Instance): NpcAgent
    local model = Instance.new("Model")
    model.Name = "Mayor67"
    local bodyParts: { OffsetPart } = {}
    local headParts: { OffsetPart } = {}

    local function addBody(size: Vector3, hex: string, offset: CFrame, mat: Enum.Material?, shape: Enum.PartType?): Part
        local p = makePart(model, size, hex, mat, shape)
        table.insert(bodyParts, { part = p, offset = offset })
        return p
    end
    local function addHead(size: Vector3, hex: string, offset: CFrame, mat: Enum.Material?, shape: Enum.PartType?): Part
        local p = makePart(model, size, hex, mat, shape)
        table.insert(headParts, { part = p, offset = offset })
        return p
    end

    local navy, crimson, gold, cream, skin = "1b2247", "9f1f3a", "ffc949", "fff6e5", "ffca94"
    addBody(v(2.04, 2.05, 1.06), navy, frame())
    addBody(v(1.06, 1.88, 0.14), crimson, frame(0, -0.02, -0.51))
    addBody(v(0.76, 0.34, 0.18), cream, frame(0, 0.84, -0.52))
    addBody(v(0.46, 0.2, 0.2), gold, frame(0, 0.66, -0.56))
    addBody(v(0.38, 2.48, 0.11), gold, rotate(0, 0, 0.72) * frame(0, 0, -0.58), Enum.Material.SmoothPlastic)
    addBody(v(0.84, 0.9, 0.16), navy, frame(-0.5, -1.25, 0.52) * rotate(0.16, 0, 0))
    addBody(v(0.84, 0.9, 0.16), navy, frame(0.5, -1.25, 0.52) * rotate(0.16, 0, 0))
    for _, side in { -1, 1 } do
        for _, by in { 0.25, -0.35 } do
            addBody(v(0.18, 0.18, 0.12), gold, frame(side * 0.62, by, -0.55), Enum.Material.Metal, Enum.PartType.Ball)
        end
    end
    local medal = addBody(
        v(0.56, 0.56, 0.14),
        "ffe47a",
        frame(-0.24, -0.12, -0.62) * rotate(0, math.pi / 2, 0),
        Enum.Material.Neon,
        Enum.PartType.Cylinder
    )
    local medalGui = Instance.new("BillboardGui")
    medalGui.Size = UDim2.fromOffset(30, 18)
    medalGui.MaxDistance = 24
    medalGui.Parent = medal
    local medalLabel = Instance.new("TextLabel")
    medalLabel.Size = UDim2.fromScale(1, 1)
    medalLabel.BackgroundTransparency = 1
    medalLabel.Font = Enum.Font.GothamBlack
    medalLabel.TextSize = 13
    medalLabel.Text = "67"
    medalLabel.TextColor3 = Color3.fromHex(navy)
    medalLabel.Parent = medalGui

    local head = addHead(v(1.68, 1.32, 1.32), skin, frame(0, 1.66, 0))
    for _, side in { -1, 1 } do
        addHead(v(0.17, 0.24, 0.1), "18142a", frame(side * 0.34, 1.78, -0.67))
        addHead(v(0.32, 0.08, 0.1), "5a3228", frame(side * 0.34, 1.98, -0.67) * rotate(0, 0, -side * 0.14))
        addHead(v(0.24, 0.12, 0.06), "ff948a", frame(side * 0.56, 1.54, -0.65))
        addHead(v(0.56, 0.17, 0.14), "5a3228", frame(side * 0.24, 1.44, -0.69) * rotate(0, 0, -side * 0.22))
        addHead(v(0.22, 0.16, 0.14), "5a3228", frame(side * 0.52, 1.51, -0.7) * rotate(0, 0, side * 0.48))
    end
    addHead(v(0.46, 0.46, 0.08), gold, frame(0.34, 1.78, -0.71), Enum.Material.Metal, Enum.PartType.Ball)
    local lens = addHead(v(0.34, 0.34, 0.1), "72fff0", frame(0.34, 1.78, -0.73), Enum.Material.Glass)
    lens.Transparency = 0.45
    addHead(v(0.06, 0.85, 0.06), gold, frame(0.58, 1.38, -0.66) * rotate(0, 0, -0.18), Enum.Material.Metal)
    addHead(v(2.6, 0.18, 2.02), navy, frame(0, 2.34, 0))
    addHead(v(1.74, 1.12, 1.52), navy, frame(0, 2.94, 0))
    addHead(v(1.8, 0.22, 1.58), crimson, frame(0, 2.52, 0))
    addHead(v(0.34, 0.28, 0.09), gold, frame(0, 2.52, -0.82), Enum.Material.Metal)
    addHead(v(0.18, 0.68, 0.1), "65ffda", frame(0.92, 2.86, 0.06) * rotate(0, 0, -0.35), Enum.Material.Neon)

    local bubble, bubbleLabel, bubbleStroke = makeBubble(head, "MayorBubble", gold)
    local prompt = makeTalkPrompt(bodyParts[1].part, "Alcalde 67")
    local arms: { [number]: ArmRig } = {}
    local legs: { [number]: LegRig } = {}
    for _, side in { -1, 1 } do
        arms[side] = {
            sleeve = makePart(model, v(0.8, 1.38, 0.82), navy),
            cuff = makePart(model, v(0.86, 0.22, 0.88), gold, Enum.Material.Metal),
            glove = makePart(model, v(0.84, 0.52, 0.84), cream),
        }
        legs[side] = {
            leg = makePart(model, v(0.88, 1.56, 0.96), "1c1d33"),
            boot = makePart(model, v(0.92, 0.48, 1.18), "12121e"),
            buckle = makePart(model, v(0.32, 0.16, 0.08), gold, Enum.Material.Metal),
        }
    end
    model.Parent = parent

    return {
        model = model,
        bodyParts = bodyParts,
        headParts = headParts,
        arms = arms,
        legs = legs,
        bubble = bubble,
        bubbleLabel = bubbleLabel,
        bubbleStroke = bubbleStroke,
        bubbleColor = Color3.fromHex(gold),
        prompt = prompt,
        pos = WAYPOINTS[1],
        yaw = 0.62,
        mode = "patrol",
        waypointIdx = 2,
        dirStep = 1,
        patrolSpeed = 8.4,
        targetPlayer = nil,
        chatPartner = nil,
        greetUntil = 0,
        greetedAt = {},
        chatCooldown = 0,
        nextScanAt = 0,
        walkPhase = 0,
        turnBias = 1,
        stuckTime = 0,
        greetIdx = 0,
        pushVel = Vector3.zero,
        pushCooldown = 0,
        angryUntil = 0,
        angryIdx = 0,
    }
end

local function buildCitizen(parent: Instance, cfg: CitizenCfg): NpcAgent
    local model = Instance.new("Model")
    model.Name = cfg.name
    local bodyParts: { OffsetPart } = {}
    local headParts: { OffsetPart } = {}

    local function addBody(size: Vector3, hex: string, offset: CFrame, mat: Enum.Material?, shape: Enum.PartType?): Part
        local p = makePart(model, size, hex, mat, shape)
        table.insert(bodyParts, { part = p, offset = offset })
        return p
    end
    local function addHead(size: Vector3, hex: string, offset: CFrame, mat: Enum.Material?, shape: Enum.PartType?): Part
        local p = makePart(model, size, hex, mat, shape)
        table.insert(headParts, { part = p, offset = offset })
        return p
    end

    local head: Part
    local arms: { [number]: ArmRig } = {}
    local legs: { [number]: LegRig } = {}

    if cfg.style == "cap" then
        -- Aura67 Neon Festival Explorer
        local indigo, darkVest, cream, cyan, pink, pack = "3d1e78", "1f143d", "fff5e4", "65ffda", "ff497e", "18172b"
        addBody(v(1.98, 2.0, 1.04), indigo, frame())
        addBody(v(0.92, 1.82, 0.14), darkVest, frame(0, -0.02, -0.5))
        addBody(v(1.94, 0.34, 1.18), cream, frame(0, 0.92, -0.02), Enum.Material.Fabric)
        addBody(v(0.14, 1.78, 0.1), cyan, frame(0, -0.02, -0.58), Enum.Material.Neon)
        addBody(v(2.04, 0.2, 1.12), pack, frame(0, -0.82, 0))
        addBody(v(0.4, 0.24, 0.12), "ffc949", frame(0, -0.82, -0.58), Enum.Material.Metal)
        for _, side in { -1, 1 } do
            addBody(v(0.56, 0.44, 0.12), darkVest, frame(side * 0.58, -0.34, -0.54))
            addBody(
                v(0.12, 0.12, 0.08),
                "ffc949",
                frame(side * 0.58, -0.22, -0.6),
                Enum.Material.Metal,
                Enum.PartType.Ball
            )
        end
        local badge = addBody(v(0.44, 0.3, 0.09), cyan, frame(-0.56, 0.44, -0.56), Enum.Material.Neon)
        local badgeGui = Instance.new("BillboardGui")
        badgeGui.Size = UDim2.fromOffset(26, 16)
        badgeGui.MaxDistance = 24
        badgeGui.Parent = badge
        local badgeLbl = Instance.new("TextLabel")
        badgeLbl.Size = UDim2.fromScale(1, 1)
        badgeLbl.BackgroundTransparency = 1
        badgeLbl.Font = Enum.Font.GothamBlack
        badgeLbl.TextSize = 11
        badgeLbl.Text = "67"
        badgeLbl.TextColor3 = Color3.fromHex(pack)
        badgeLbl.Parent = badgeGui

        -- Cyber-explorer backpack with twin glowing energy tubes
        addBody(v(1.42, 1.44, 0.56), pack, frame(0, 0.08, 0.78))
        addBody(v(0.68, 0.14, 0.14), pack, frame(0, 0.88, 0.76))
        addBody(v(0.32, 0.94, 0.12), pink, frame(0, 0.08, 1.07), Enum.Material.Neon)
        for _, side in { -1, 1 } do
            addBody(
                v(0.28, 1.12, 0.28),
                cyan,
                frame(side * 0.5, 0.12, 1.08),
                Enum.Material.Neon,
                Enum.PartType.Cylinder
            )
            addBody(v(0.34, 0.16, 0.34), "ffc949", frame(side * 0.5, 0.68, 1.08), Enum.Material.Metal)
        end

        -- Head + detailed hyped face
        head = addHead(v(1.62, 1.32, 1.3), cfg.skin, frame(0, 1.64, 0))
        for _, side in { -1, 1 } do
            addHead(v(0.18, 0.24, 0.1), "18142a", frame(side * 0.32, 1.76, -0.66))
            addHead(v(0.07, 0.07, 0.06), "ffffff", frame(side * 0.36, 1.82, -0.71))
            addHead(v(0.3, 0.07, 0.09), "2b1b42", frame(side * 0.32, 1.98, -0.67) * rotate(0, 0, -side * 0.16))
            addHead(v(0.22, 0.1, 0.06), "ff948a", frame(side * 0.56, 1.52, -0.64))
        end
        addHead(v(0.5, 0.16, 0.08), "4a2520", frame(0, 1.4, -0.66))
        addHead(v(0.38, 0.07, 0.07), "ffffff", frame(0, 1.44, -0.68))

        -- Futuristic cyan visor shades
        addHead(v(1.52, 0.36, 0.14), pack, frame(0, 1.78, -0.7))
        local visor = addHead(v(1.4, 0.26, 0.1), cyan, frame(0, 1.78, -0.74), Enum.Material.Glass)
        visor.Transparency = 0.35
        for _, side in { -1, 1 } do
            addHead(v(0.08, 0.12, 0.96), pack, frame(side * 0.82, 1.78, -0.22))
        end

        -- Layered backwards snapback cap + front hair tuft
        addHead(v(1.68, 0.62, 1.4), pink, frame(0, 2.26, 0))
        addHead(v(0.92, 0.44, 0.12), cyan, frame(0, 2.26, -0.68))
        addHead(v(0.24, 0.16, 0.24), cyan, frame(0, 2.6, 0), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
        addHead(v(1.62, 0.14, 0.92), cyan, frame(0, 2.06, 0.94) * rotate(-0.14, 0, 0))
        addHead(v(0.78, 0.26, 0.26), "2b1b42", frame(-0.16, 2.04, -0.68) * rotate(0, 0, 0.22))

        for _, side in { -1, 1 } do
            arms[side] = {
                sleeve = makePart(model, v(0.76, 1.34, 0.78), indigo),
                cuff = makePart(model, v(0.82, 0.18, 0.84), cyan, Enum.Material.Neon),
                glove = makePart(model, v(0.78, 0.46, 0.78), cfg.skin),
            }
            legs[side] = {
                leg = makePart(model, v(0.84, 1.5, 0.92), "1e1836"),
                boot = makePart(model, v(0.9, 0.48, 1.16), pink),
                buckle = makePart(model, v(0.86, 0.14, 0.12), cyan, Enum.Material.Neon),
            }
        end
    else
        -- Cozy Winter-Festival Townsperson (CiudadanoSigma)
        local teal, deepTeal, cream, crimson, gold, leather, bootBrown =
            "145b68", "0f3e48", "f7ebd4", "c92a42", "ffc949", "6e4228", "5a3520"
        addBody(v(1.98, 2.02, 1.04), teal, frame(), Enum.Material.Fabric)
        addBody(v(2.04, 0.24, 1.1), cream, frame(0, -0.92, 0), Enum.Material.Fabric)
        addBody(v(0.84, 1.76, 0.14), deepTeal, frame(0, -0.02, -0.5), Enum.Material.Fabric)
        for _, ty in { 0.42, -0.04, -0.48 } do
            addBody(v(0.48, 0.12, 0.12), gold, frame(0, ty, -0.57), Enum.Material.Metal)
        end

        -- Cozy crimson & gold striped scarf + dangling tail
        addBody(v(2.1, 0.36, 1.24), crimson, frame(0, 0.88, -0.02), Enum.Material.Fabric)
        addBody(v(2.14, 0.12, 1.28), gold, frame(0, 0.82, -0.02), Enum.Material.Fabric)
        addBody(v(0.46, 0.96, 0.14), crimson, frame(0.42, 0.34, -0.62) * rotate(0, 0, -0.1), Enum.Material.Fabric)
        addBody(v(0.48, 0.14, 0.15), gold, frame(0.45, -0.04, -0.63) * rotate(0, 0, -0.1), Enum.Material.Fabric)

        -- Diagonal leather satchel strap + back/side pouch + warm hip mini-lantern
        addBody(v(0.24, 2.38, 1.14), leather, rotate(0, 0, -0.62) * frame(0, 0, 0.02))
        addBody(v(1.18, 0.98, 0.44), leather, frame(-0.18, -0.24, 0.72))
        addBody(v(0.24, 0.22, 0.1), gold, frame(-0.18, -0.06, 0.96), Enum.Material.Metal)
        addBody(v(0.32, 0.44, 0.32), "ffd24d", frame(0.86, -0.66, 0.56), Enum.Material.Neon)
        addBody(v(0.38, 0.1, 0.38), "24223e", frame(0.86, -0.42, 0.56), Enum.Material.Metal)
        addBody(v(0.38, 0.1, 0.38), "24223e", frame(0.86, -0.9, 0.56), Enum.Material.Metal)

        -- Head + warm winter face
        head = addHead(v(1.62, 1.32, 1.3), cfg.skin, frame(0, 1.64, 0))
        for _, side in { -1, 1 } do
            addHead(v(0.18, 0.22, 0.1), "18142a", frame(side * 0.32, 1.74, -0.66))
            addHead(v(0.07, 0.07, 0.06), "ffffff", frame(side * 0.36, 1.8, -0.71))
            addHead(v(0.28, 0.07, 0.08), "5a3228", frame(side * 0.32, 1.94, -0.67) * rotate(0, 0, side * 0.08))
            addHead(v(0.24, 0.12, 0.06), "ff8c82", frame(side * 0.54, 1.5, -0.64))
        end
        addHead(v(0.42, 0.11, 0.08), "5a3228", frame(0, 1.4, -0.66))

        -- Knitted crimson winter beanie with cream ribbed cuff, gold band & pom-pom
        addHead(v(1.7, 0.76, 1.42), crimson, frame(0, 2.32, 0), Enum.Material.Fabric)
        addHead(v(1.78, 0.28, 1.5), cream, frame(0, 2.04, 0), Enum.Material.Fabric)
        addHead(v(1.74, 0.1, 1.46), gold, frame(0, 2.22, 0), Enum.Material.Fabric)
        addHead(v(0.5, 0.5, 0.5), "ffd24d", frame(0, 2.82, 0), Enum.Material.Fabric, Enum.PartType.Ball)

        -- Chunky retro headphones/earmuffs with glowing gold rings
        addHead(v(1.82, 0.18, 0.24), "24223e", frame(0, 2.4, 0))
        for _, side in { -1, 1 } do
            addHead(
                v(0.26, 0.58, 0.58),
                crimson,
                frame(side * 0.9, 1.72, 0),
                Enum.Material.SmoothPlastic,
                Enum.PartType.Ball
            )
            addHead(v(0.12, 0.34, 0.34), "ffd24d", frame(side * 1.0, 1.72, 0), Enum.Material.Neon, Enum.PartType.Ball)
        end

        for _, side in { -1, 1 } do
            arms[side] = {
                sleeve = makePart(model, v(0.76, 1.34, 0.78), teal, Enum.Material.Fabric),
                cuff = makePart(model, v(0.84, 0.22, 0.86), cream, Enum.Material.Fabric),
                glove = makePart(model, v(0.78, 0.46, 0.78), crimson, Enum.Material.Fabric),
            }
            legs[side] = {
                leg = makePart(model, v(0.84, 1.5, 0.92), "1b2236"),
                boot = makePart(model, v(0.9, 0.48, 1.16), bootBrown),
                buckle = makePart(model, v(0.32, 0.16, 0.1), gold, Enum.Material.Metal),
            }
        end
    end

    local bubble, bubbleLabel, bubbleStroke = makeBubble(head, "NpcBubble", cfg.bubbleColor)
    local displayName = string.gsub(cfg.name, "Ciudadano", "Ciudadano ")
    local prompt = makeTalkPrompt(bodyParts[1].part, displayName)
    model.Parent = parent

    local nextIdx = ((cfg.startIdx - 1 + cfg.dirStep) % #WAYPOINTS) + 1
    return {
        model = model,
        bodyParts = bodyParts,
        headParts = headParts,
        arms = arms,
        legs = legs,
        bubble = bubble,
        bubbleLabel = bubbleLabel,
        bubbleStroke = bubbleStroke,
        bubbleColor = Color3.fromHex(cfg.bubbleColor),
        prompt = prompt,
        pos = WAYPOINTS[cfg.startIdx],
        yaw = 0,
        mode = "patrol",
        waypointIdx = nextIdx,
        dirStep = cfg.dirStep,
        patrolSpeed = cfg.speed,
        targetPlayer = nil,
        chatPartner = nil,
        greetUntil = 0,
        greetedAt = {},
        chatCooldown = 0,
        nextScanAt = 0,
        walkPhase = 0,
        turnBias = cfg.dirStep,
        stuckTime = 0,
        greetIdx = cfg.startIdx,
        pushVel = Vector3.zero,
        pushCooldown = 0,
        angryUntil = 0,
        angryIdx = cfg.startIdx,
    }
end

local function spawnPlazaNpcs(parent: Instance): (number, number) -> ()
    local agents: { NpcAgent } = { buildMayor(parent) }
    for _, cfg in CITIZENS do
        table.insert(agents, buildCitizen(parent, cfg))
    end

    local castParams = RaycastParams.new()
    castParams.FilterType = Enum.RaycastFilterType.Exclude
    castParams.RespectCanCollide = true
    local steerAngles = { 0, 35, -35, 68, -68, 102, -102, 138, -138 }
    local chatIdx = 0

    local function isClear(originPos: Vector3, dir: Vector3, probeDist: number): boolean
        local nextPt = originPos + dir * probeDist
        if math.abs(nextPt.X) > 44 or math.abs(nextPt.Z) > 44 then
            return false
        end
        if Vector2.new(nextPt.X, nextPt.Z).Magnitude < 14.5 then
            return false
        end
        local hit =
            workspace:Spherecast(v(originPos.X, originPos.Y + 0.4, originPos.Z), 1.45, dir * probeDist, castParams)
        return hit == nil
    end

    local function stepSafe(a: NpcAgent, desiredDir: Vector3, stepLen: number): (Vector3, Vector3, boolean)
        local excludes: { Instance } = {}
        for _, other in agents do
            table.insert(excludes, other.model)
        end
        for _, pl in Players:GetPlayers() do
            if pl.Character then
                table.insert(excludes, pl.Character)
            end
        end
        castParams.FilterDescendantsInstances = excludes

        local probeDist = math.max(stepLen + 2.4, 3.4)
        for _, deg in steerAngles do
            local ang = math.rad(deg * a.turnBias)
            local dir = rotate(0, ang, 0):VectorToWorldSpace(desiredDir)
            dir = v(dir.X, 0, dir.Z)
            if dir.Magnitude > 0.01 then
                dir = dir.Unit
                if isClear(a.pos, dir, probeDist) then
                    if deg < 0 then
                        a.turnBias = -1
                    elseif deg > 0 then
                        a.turnBias = 1
                    end
                    local nextPos = a.pos + dir * stepLen
                    return v(math.clamp(nextPos.X, -44, 44), a.pos.Y, math.clamp(nextPos.Z, -44, 44)), dir, true
                end
            end
        end
        return avoidStatue(a.pos, v(0, 0, 0)), desiredDir, false
    end

    local function findNextPlayer(a: NpcAgent, now: number): Player?
        local bestPl: Player? = nil
        local bestDist = math.huge
        for _, pl in Players:GetPlayers() do
            local ok, pPos = isEligible(pl)
            if ok and pPos and (now - (a.greetedAt[pl] or -999)) >= 14 then
                local d = (pPos - a.pos).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPl = pl
                end
            end
        end
        return bestPl
    end

    local function nextWaypoint(a: NpcAgent)
        a.waypointIdx = ((a.waypointIdx - 1 + a.dirStep) % #WAYPOINTS) + 1
    end

    local function setBubbleColor(a: NpcAgent, color: Color3)
        a.bubbleLabel.TextColor3 = color
        a.bubbleStroke.Color = color
    end

    local function clearChat(a: NpcAgent, now: number)
        local partner = a.chatPartner
        a.chatPartner = nil
        if partner then
            partner.chatPartner = nil
            partner.chatCooldown = now + 8
            if partner.mode == "chat" then
                setBubbleColor(partner, partner.bubbleColor)
                partner.mode = "patrol"
            end
        end
    end

    for _, a in agents do
        a.prompt.Triggered:Connect(function(pl: Player)
            local now = os.clock()
            clearChat(a, now)
            a.pushVel = Vector3.zero
            a.targetPlayer = pl
            a.mode = "greet"
            a.greetUntil = now + 4.8
            a.greetIdx = (a.greetIdx % #PLAYER_LINES) + 1
            a.bubbleLabel.Text = PLAYER_LINES[a.greetIdx]
            setBubbleColor(a, a.bubbleColor)
            a.bubble.Enabled = true
            a.stuckTime = 0
        end)
    end

    local bulkParts: { BasePart } = {}
    local bulkCFrames: { CFrame } = {}
    return function(t: number, dt: number)
        local stepDt = math.min(dt, 0.1)
        local localPl = Players.LocalPlayer
        local localInMenu = localPl ~= nil and not localPl:GetAttribute("Activo")
        local bulkCount = 0

        -- Check for NPC-to-NPC brainrot chat pairings
        for i = 1, #agents do
            local a = agents[i]
            if a.mode == "patrol" and t >= a.chatCooldown then
                for j = i + 1, #agents do
                    local b = agents[j]
                    if b.mode == "patrol" and t >= b.chatCooldown and (a.pos - b.pos).Magnitude <= 11.5 then
                        chatIdx = (chatIdx % #NPC_CHATS) + 1
                        local pair = NPC_CHATS[chatIdx]
                        a.mode, b.mode = "chat", "chat"
                        a.chatPartner, b.chatPartner = b, a
                        a.greetUntil, b.greetUntil = t + 3.8, t + 3.8
                        a.bubbleLabel.Text = pair[1]
                        b.bubbleLabel.Text = pair[2]
                        setBubbleColor(a, a.bubbleColor)
                        setBubbleColor(b, b.bubbleColor)
                        break
                    end
                end
            end
        end

        for _, a in agents do
            a.prompt.Enabled = not localInMenu
            local moving = false
            local moveSpeed = 0

            if a.pushVel.Magnitude > 0.35 then
                local newPos, _, moved = stepSafe(a, a.pushVel.Unit, a.pushVel.Magnitude * stepDt)
                if moved then
                    a.pos = newPos
                else
                    a.pushVel = Vector3.zero
                end
                a.pushVel *= math.max(0, 1 - stepDt * 6.5)
            end

            for _, pl in Players:GetPlayers() do
                local ok, pPos = isEligible(pl)
                if ok and pPos and math.abs(pPos.Y - a.pos.Y) < 4.5 then
                    local delta = v(a.pos.X - pPos.X, 0, a.pos.Z - pPos.Z)
                    local dist = delta.Magnitude
                    if dist < 1.95 then
                        local away = if dist > 0.05 then delta.Unit else v(1, 0, 0)
                        local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                        local vel = if root and root:IsA("BasePart")
                            then v(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
                            else Vector3.zero
                        if vel.Magnitude >= 8.5 and vel.Unit:Dot(away) >= 0.35 then
                            a.pushVel = away * math.clamp(vel.Magnitude * 0.9, 10, 16)
                            if t >= a.pushCooldown then
                                clearChat(a, t)
                                a.mode = "angry"
                                a.targetPlayer = pl
                                a.angryUntil = t + 3.6
                                a.pushCooldown = t + 3.2
                                a.angryIdx = (a.angryIdx % #ANGRY_LINES) + 1
                                a.bubbleLabel.Text = ANGRY_LINES[a.angryIdx]
                                setBubbleColor(a, ANGRY_COLOR)
                            end
                            break
                        end
                    end
                end
            end

            if a.mode == "patrol" then
                if t >= a.nextScanAt then
                    a.nextScanAt = t + 0.55
                    local foundPl = findNextPlayer(a, t)
                    if foundPl then
                        a.targetPlayer = foundPl
                        a.mode = "approach"
                    end
                end
                if a.mode == "patrol" then
                    local goal = WAYPOINTS[a.waypointIdx]
                    local delta = v(goal.X - a.pos.X, 0, goal.Z - a.pos.Z)
                    if delta.Magnitude < 2.2 then
                        nextWaypoint(a)
                        a.stuckTime = 0
                    else
                        moveSpeed = a.patrolSpeed
                        local stepLen = math.min(delta.Magnitude, moveSpeed * stepDt)
                        local newPos, chosenDir, moved = stepSafe(a, delta.Unit, stepLen)
                        if moved then
                            a.pos = newPos
                            a.stuckTime = 0
                            local wantYaw = math.atan2(-chosenDir.X, -chosenDir.Z)
                            a.yaw += angleDelta(a.yaw, wantYaw) * math.min(1, stepDt * 6.5)
                            moving = true
                        else
                            a.stuckTime += stepDt
                            if a.stuckTime > 1.2 then
                                nextWaypoint(a)
                                a.turnBias = -a.turnBias
                                a.stuckTime = 0
                            end
                        end
                    end
                end
            elseif a.mode == "approach" then
                local ok, pPos = false, nil
                if a.targetPlayer and a.targetPlayer.Parent == Players then
                    ok, pPos = isEligible(a.targetPlayer)
                end
                if not ok or not pPos then
                    a.targetPlayer = nil
                    a.mode = "patrol"
                else
                    local delta = v(pPos.X - a.pos.X, 0, pPos.Z - a.pos.Z)
                    local dist = delta.Magnitude
                    if dist <= 7.5 then
                        a.mode = "greet"
                        a.greetUntil = t + 4.5
                        a.greetIdx = (a.greetIdx % #PLAYER_LINES) + 1
                        a.bubbleLabel.Text = PLAYER_LINES[a.greetIdx]
                        setBubbleColor(a, a.bubbleColor)
                        a.stuckTime = 0
                    else
                        moveSpeed = a.patrolSpeed + 3.0
                        local stepLen = math.min(dist - 6, moveSpeed * stepDt)
                        local newPos, chosenDir, moved = stepSafe(a, delta.Unit, stepLen)
                        if moved then
                            a.pos = newPos
                            a.stuckTime = 0
                            local wantYaw = math.atan2(-chosenDir.X, -chosenDir.Z)
                            a.yaw += angleDelta(a.yaw, wantYaw) * math.min(1, stepDt * 8.5)
                            moving = true
                        else
                            a.stuckTime += stepDt
                            if a.stuckTime > 1.2 then
                                a.targetPlayer = nil
                                a.mode = "patrol"
                                a.turnBias = -a.turnBias
                                a.stuckTime = 0
                            end
                        end
                    end
                end
            elseif a.mode == "greet" then
                local ok, pPos = false, nil
                if a.targetPlayer and a.targetPlayer.Parent == Players then
                    ok, pPos = isEligible(a.targetPlayer)
                end
                if not ok or not pPos or (pPos - a.pos).Magnitude > 28 then
                    if a.targetPlayer then
                        a.greetedAt[a.targetPlayer] = t
                    end
                    a.targetPlayer = nil
                    a.mode = "patrol"
                else
                    local delta = v(pPos.X - a.pos.X, 0, pPos.Z - a.pos.Z)
                    local dist = delta.Magnitude
                    if dist > 0.1 then
                        local wantYaw = math.atan2(-delta.X, -delta.Z)
                        a.yaw += angleDelta(a.yaw, wantYaw) * math.min(1, stepDt * 11)
                    end
                    if dist > 11 and dist <= 22 then
                        moveSpeed = 8.0
                        local newPos, _, moved = stepSafe(a, delta.Unit, moveSpeed * stepDt)
                        if moved then
                            a.pos = newPos
                            moving = true
                        end
                    end
                    if t >= a.greetUntil then
                        if a.targetPlayer then
                            a.greetedAt[a.targetPlayer] = t
                        end
                        a.targetPlayer = nil
                        local nextPl = findNextPlayer(a, t)
                        if nextPl then
                            a.targetPlayer = nextPl
                            a.mode = "approach"
                        else
                            nextWaypoint(a)
                            a.mode = "patrol"
                        end
                    end
                end
            elseif a.mode == "chat" then
                local partner = a.chatPartner
                if partner then
                    local delta = v(partner.pos.X - a.pos.X, 0, partner.pos.Z - a.pos.Z)
                    if delta.Magnitude > 0.1 then
                        local wantYaw = math.atan2(-delta.X, -delta.Z)
                        a.yaw += angleDelta(a.yaw, wantYaw) * math.min(1, stepDt * 10)
                    end
                end
                if not partner or t >= a.greetUntil then
                    a.chatPartner = nil
                    a.chatCooldown = t + 18
                    nextWaypoint(a)
                    a.mode = "patrol"
                end
            elseif a.mode == "angry" then
                if a.targetPlayer and a.targetPlayer.Parent == Players then
                    local ok, pPos = isEligible(a.targetPlayer)
                    if ok and pPos then
                        local delta = v(pPos.X - a.pos.X, 0, pPos.Z - a.pos.Z)
                        if delta.Magnitude > 0.1 then
                            local wantYaw = math.atan2(-delta.X, -delta.Z)
                            a.yaw += angleDelta(a.yaw, wantYaw) * math.min(1, stepDt * 14)
                        end
                    end
                end
                if t >= a.angryUntil then
                    setBubbleColor(a, a.bubbleColor)
                    a.targetPlayer = nil
                    nextWaypoint(a)
                    a.mode = "patrol"
                end
            end

            local dancing = a.mode == "greet" or a.mode == "chat"
            local angry = a.mode == "angry"
            a.bubble.Enabled = dancing or angry
            if moving then
                a.walkPhase += stepDt * (moveSpeed * 0.95)
            end

            local bob = if angry
                then 0.24 * math.abs(math.sin(t * 16))
                elseif dancing then 0.18 * math.abs(math.sin(t * 8.4))
                elseif moving then 0.12 * math.abs(math.sin(a.walkPhase))
                else 0.04 * math.sin(t * 2.5)
            local rootCF = frame(a.pos + v(0, bob, 0)) * rotate(0, a.yaw, 0)
            local headTilt = if angry
                then rotate(0.14 * math.sin(t * 18), 0, 0.16 * math.cos(t * 18))
                elseif dancing then rotate(0.08 * math.sin(t * 8.4), 0, 0.09 * math.cos(t * 4.2))
                else rotate(0, 0, 0)
            local headCF = rootCF * headTilt

            for _, item in a.bodyParts do
                bulkCount += 1
                bulkParts[bulkCount] = item.part
                bulkCFrames[bulkCount] = rootCF * item.offset
            end
            for _, item in a.headParts do
                bulkCount += 1
                bulkParts[bulkCount] = item.part
                bulkCFrames[bulkCount] = headCF * item.offset
            end
            for side, arm in a.arms do
                local shoulder: CFrame
                if angry then
                    local shake = side * math.sin(t * 18)
                    shoulder = rootCF * frame(side * 1.44, 0.72, -0.1) * rotate(1.95 + 0.45 * shake, 0, side * 0.28)
                elseif dancing then
                    local lift = side * math.sin(t * 8.4)
                    shoulder = rootCF * frame(side * 1.44, 0.68, -0.08) * rotate(1.42 + 0.52 * lift, 0, side * 0.2)
                elseif moving then
                    local swing = side * math.sin(a.walkPhase) * 0.55
                    shoulder = rootCF * frame(side * 1.42, 0.66, 0) * rotate(swing, 0, side * 0.08)
                else
                    shoulder = rootCF
                        * frame(side * 1.42, 0.66, 0)
                        * rotate(0.06 * math.sin(t * 2 + side), 0, side * 0.12)
                end
                bulkCount += 1
                bulkParts[bulkCount] = arm.sleeve
                bulkCFrames[bulkCount] = shoulder * frame(0, -0.66, 0)
                bulkCount += 1
                bulkParts[bulkCount] = arm.cuff
                bulkCFrames[bulkCount] = shoulder * frame(0, -1.42, 0)
                bulkCount += 1
                bulkParts[bulkCount] = arm.glove
                bulkCFrames[bulkCount] = shoulder * frame(0, -1.74, 0)
            end
            for side, legRig in a.legs do
                local stride = if moving then -side * math.sin(a.walkPhase) * 0.6 else 0
                local hip = rootCF * frame(side * 0.5, -1.02, 0) * rotate(stride, 0, 0)
                bulkCount += 1
                bulkParts[bulkCount] = legRig.leg
                bulkCFrames[bulkCount] = hip * frame(0, -0.76, 0)
                bulkCount += 1
                bulkParts[bulkCount] = legRig.boot
                bulkCFrames[bulkCount] = hip * frame(0, -1.72, -0.1)
                bulkCount += 1
                bulkParts[bulkCount] = legRig.buckle
                bulkCFrames[bulkCount] = hip * frame(0, -1.66, -0.68)
            end
        end
        if bulkCount > 0 then
            for i = bulkCount + 1, #bulkParts do
                bulkParts[i] = nil
                bulkCFrames[i] = nil
            end
            workspace:BulkMoveTo(bulkParts, bulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
        end
    end
end

local function setupStatueWink(town: Instance): (number) -> ()
    local statue = town:FindFirstChild("El Señor Rojo", true)
    if not statue then
        return function(_t: number) end
    end

    for _, child in statue:GetChildren() do
        if child.Name == "StatueWinkPart" or child.Name == "StatueGlassFx" then
            child:Destroy()
        end
    end

    local lenses: { BasePart } = {}
    local glints: { BasePart } = {}
    for _, d in statue:GetDescendants() do
        if d:IsA("BasePart") then
            if d.Name == "Cristal" then
                table.insert(lenses, d)
            elseif d.Name == "Reflejo" then
                table.insert(glints, d)
            end
        end
    end

    local function makeLensFx(lens: BasePart, glint: BasePart): (Frame, Frame, Frame)
        local rawFront = v(glint.Position.X - lens.Position.X, 0, glint.Position.Z - lens.Position.Z)
        local front = if rawFront.Magnitude > 0.01 then rawFront.Unit else v(0, 0, 1)
        local diam = math.min(lens.Size.Y, lens.Size.Z)

        local fxPart = Instance.new("Part")
        fxPart.Name = "StatueGlassFx"
        fxPart.Anchored = true
        fxPart.CanCollide = false
        fxPart.CanTouch = false
        fxPart.CanQuery = false
        fxPart.CastShadow = false
        fxPart.Transparency = 1
        fxPart.Size = v(diam, diam, 0.02)
        fxPart.CFrame = CFrame.lookAt(lens.Position + front * 0.12, lens.Position + front * 1.12)
        fxPart.Parent = statue

        local gui = Instance.new("SurfaceGui")
        gui.Name = "GlassFxGui"
        gui.Face = Enum.NormalId.Front
        gui.LightInfluence = 0
        gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        gui.PixelsPerStud = 100
        gui.ClipsDescendants = true
        gui.Parent = fxPart

        local mask = Instance.new("Frame")
        mask.Name = "Mask"
        mask.Size = UDim2.fromScale(1, 1)
        mask.BackgroundTransparency = 1
        mask.BorderSizePixel = 0
        mask.ClipsDescendants = true
        mask.Parent = gui
        local maskCorner = Instance.new("UICorner")
        maskCorner.CornerRadius = UDim.new(1, 0)
        maskCorner.Parent = mask

        local sheen = Instance.new("Frame")
        sheen.Name = "Sheen"
        sheen.Size = UDim2.fromScale(0.36, 1.8)
        sheen.AnchorPoint = Vector2.new(0.5, 0.5)
        sheen.Position = UDim2.fromScale(-0.35, 0.5)
        sheen.Rotation = 28
        sheen.BackgroundColor3 = Color3.fromHex("fffdf0")
        sheen.BackgroundTransparency = 1
        sheen.BorderSizePixel = 0
        sheen.Parent = mask
        local grad = Instance.new("UIGradient")
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        })
        grad.Parent = sheen

        local lid = Instance.new("Frame")
        lid.Name = "Lid"
        lid.Size = UDim2.fromScale(1.15, 1.05)
        lid.AnchorPoint = Vector2.new(0.5, 1)
        lid.Position = UDim2.fromScale(0.5, 0)
        lid.BackgroundColor3 = Color3.fromHex("20182a")
        lid.BackgroundTransparency = 1
        lid.BorderSizePixel = 0
        lid.Parent = mask
        local lidCorner = Instance.new("UICorner")
        lidCorner.CornerRadius = UDim.new(0.35, 0)
        lidCorner.Parent = lid

        local iris = Instance.new("Frame")
        iris.Name = "Iris"
        iris.Size = UDim2.fromScale(0.34, 0.34)
        iris.AnchorPoint = Vector2.new(0.5, 0.5)
        iris.Position = UDim2.fromScale(0.5, 0.5)
        iris.BackgroundColor3 = Color3.fromHex("3b240c")
        iris.BackgroundTransparency = 1
        iris.BorderSizePixel = 0
        iris.Parent = mask
        local irisCorner = Instance.new("UICorner")
        irisCorner.CornerRadius = UDim.new(1, 0)
        irisCorner.Parent = iris

        return sheen, lid, iris
    end

    local eyes: { StatueEye } = {}
    for _, lens in lenses do
        local bestGlint: BasePart? = nil
        local bestDist = 1.0
        for _, glint in glints do
            local dist = (glint.Position - lens.Position).Magnitude
            if dist < bestDist then
                bestDist = dist
                bestGlint = glint
            end
        end
        if bestGlint then
            local sheen, lid, iris = makeLensFx(lens, bestGlint)
            table.insert(eyes, {
                lens = lens,
                glint = bestGlint,
                lensColor = lens.Color,
                glintColor = bestGlint.Color,
                glintCF = bestGlint.CFrame,
                glintSize = bestGlint.Size,
                sheen = sheen,
                lid = lid,
                iris = iris,
            })
        end
    end

    if #eyes == 0 then
        return function(_t: number) end
    end

    local WARM_TINT = Color3.fromHex("fff8d0")
    local MODE_DURS = { 0.58, 0.48, 0.76, 0.68 }
    local nextFx = os.clock() + math.random(14, 24)
    local fxStart = 0
    local activeMode = 0
    local lastMode = 0
    local activeEye = 1
    local peekDir = 1

    local function resetEye(eye: StatueEye)
        eye.lens.Color = eye.lensColor
        eye.glint.Color = eye.glintColor
        eye.glint.CFrame = eye.glintCF
        eye.glint.Size = eye.glintSize
        eye.sheen.BackgroundTransparency = 1
        eye.lid.BackgroundTransparency = 1
        eye.iris.BackgroundTransparency = 1
    end

    local function applySheen(eye: StatueEye, p: number, minAlpha: number, warmAmount: number)
        local eased = math.sin(p * math.pi)
        eye.sheen.Position = UDim2.fromScale(-0.35 + p * 1.7, 0.5)
        eye.sheen.BackgroundTransparency = 1 - eased * (1 - minAlpha)
        eye.lens.Color = eye.lensColor:Lerp(WARM_TINT, eased * warmAmount)
        eye.glint.Size =
            eye.glintSize:Lerp(v(eye.glintSize.X * 1.18, eye.glintSize.Y * 1.03, eye.glintSize.Z), eased * 0.6)
    end

    return function(t: number)
        if activeMode == 0 then
            if t >= nextFx then
                local mode = math.random(1, 4)
                if mode == lastMode then
                    mode = (mode % 4) + 1
                end
                activeMode = mode
                lastMode = mode
                activeEye = math.random(1, #eyes)
                peekDir = if math.random(1, 2) == 1 then 1 else -1
                fxStart = t
                nextFx = t + math.random(20, 36)
            end
            return
        end

        local dur = MODE_DURS[activeMode]
        local elapsed = t - fxStart
        local u = elapsed / dur
        if u >= 1 then
            for _, eye in eyes do
                resetEye(eye)
            end
            activeMode = 0
            return
        end

        local eye = eyes[activeEye]
        if activeMode == 1 then
            -- 1: silky diagonal glass sheen on one eye
            applySheen(eye, u, 0.38, 0.18)
        elseif activeMode == 2 then
            -- 2: circularly-clipped smooth eyelid wink + faint sheen on reopen
            local ease = math.sin(u * math.pi) ^ 1.5
            eye.lid.Position = UDim2.fromScale(0.5, ease * 0.82)
            eye.lid.BackgroundTransparency = 1 - math.min(1, ease * 1.65) * 0.92
            if u > 0.55 then
                local sp = (u - 0.55) / 0.45
                applySheen(eye, sp, 0.52, 0.14)
            end
        elseif activeMode == 3 then
            -- 3: double staggered sheen across both eyes
            local span = dur - 0.16
            for i, e in eyes do
                local localT = elapsed - (i - 1) * 0.16
                if localT >= 0 and localT <= span then
                    applySheen(e, localT / span, 0.45, 0.12)
                else
                    e.sheen.BackgroundTransparency = 1
                    e.lens.Color = e.lensColor
                    e.glint.Size = e.glintSize
                end
            end
        else
            -- 4: faint eerie pupil peek drifting sideways
            local fade = math.sin(u * math.pi)
            local xStart = if peekDir > 0 then 0.44 else 0.58
            local xEnd = if peekDir > 0 then 0.58 else 0.44
            eye.iris.Position = UDim2.fromScale(xStart + (xEnd - xStart) * u, 0.5)
            eye.iris.BackgroundTransparency = 1 - fade * 0.44
        end
    end
end

return function(state: Instance)
    local town = workspace:WaitForChild("Pueblo")
    local current: Instance? = nil
    local cachedFair: Instance? = nil
    local poses: { [Model]: CFrame } = {}
    local updateNpcs: ((number, number) -> ())? = nil
    local updateStatueWink: ((number) -> ())? = nil
    local poseTickAt = 0
    RunService.RenderStepped:Connect(function(dt: number)
        if state:GetAttribute("Fase") ~= "Plaza" then
            return
        end
        if not cachedFair or not cachedFair.Parent then
            cachedFair = town:FindFirstChild("Feria")
        end
        local fair = cachedFair
        if not fair then
            return
        end
        if current ~= fair then
            current = fair
            table.clear(poses)
            updateNpcs = spawnPlazaNpcs(fair)
            updateStatueWink = setupStatueWink(town)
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
        if updateNpcs then
            updateNpcs(t, dt)
        end
        if updateStatueWink then
            updateStatueWink(t)
        end
        if t >= poseTickAt then
            poseTickAt = t + 0.033
            local camPos = workspace.CurrentCamera.CFrame.Position
            for model, origin in poses do
                if (camPos - origin.Position).Magnitude <= 135 then
                    local beat = t * 2 + origin.X
                    local targetCF = origin
                        * frame(0, 0.19 * math.sin(beat), 0)
                        * rotate(0, 0.24 * math.sin(beat * 0.6), 0.045 * math.cos(beat))
                    if model.Name == "Alas" then
                        local centro = model:FindFirstChild("Centro")
                        local alaIzq = model:FindFirstChild("AlaIzq")
                        local alaDer = model:FindFirstChild("AlaDer")
                        if
                            centro
                            and centro:IsA("Model")
                            and alaIzq
                            and alaIzq:IsA("Model")
                            and alaDer
                            and alaDer:IsA("Model")
                        then
                            local scale = (model:GetAttribute("Tam") :: number?) or model:GetScale()
                            local phase = t * 2.8
                            local flap = 0.24 + math.sin(phase) * 0.22
                            local lift = math.cos(phase) * 0.05
                            centro:PivotTo(targetCF)
                            alaIzq:PivotTo(
                                targetCF
                                    * frame(-0.34 * scale, 0.14 * scale, 0.06 * scale)
                                    * rotate(lift, flap, -flap * 0.16)
                            )
                            alaDer:PivotTo(
                                targetCF
                                    * frame(0.34 * scale, 0.14 * scale, 0.06 * scale)
                                    * rotate(lift, -flap, flap * 0.16)
                            )
                        else
                            model:PivotTo(targetCF)
                        end
                    else
                        model:PivotTo(targetCF)
                    end
                end
            end
        end
    end)
end
