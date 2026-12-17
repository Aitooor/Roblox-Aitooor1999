--!strict
-- Pure obby course maths: deterministic stage layout (platforms, killbricks,
-- jump pads, checkpoints), checkpoint advancement rules, and spawn positions.

local Course = {}

Course.STAGE_COUNTER = "obby_checkpoint"

export type Platform = {
    Id: string,
    Position: { number },
    Size: { number },
    Color: { number },
}

export type Killbrick = {
    Id: string,
    Position: { number },
    Size: { number },
}

export type JumpPad = {
    Id: string,
    Position: { number },
    Size: { number },
    BoostVelocity: number,
}

export type Checkpoint = {
    Index: number,
    Position: { number },
    Size: { number },
    Reward: number,
    IsFinish: boolean,
}

export type CourseData = {
    Platforms: { Platform },
    Killbricks: { Killbrick },
    JumpPads: { JumpPad },
    Checkpoints: { Checkpoint },
}

local DEFAULT_COURSE: CourseData = {
    Platforms = {
        { Id = "stage1_start", Position = { 0, 2, -20 }, Size = { 16, 2, 16 }, Color = { 70, 130, 180 } },
        { Id = "stage1_bridge", Position = { 0, 3, -36 }, Size = { 8, 2, 12 }, Color = { 85, 145, 195 } },
        { Id = "stage2_pad_a", Position = { 0, 4, -52 }, Size = { 10, 2, 10 }, Color = { 90, 160, 210 } },
        { Id = "stage2_pad_b", Position = { 0, 6, -72 }, Size = { 12, 2, 14 }, Color = { 90, 160, 210 } },
        { Id = "stage3_high", Position = { 0, 16, -94 }, Size = { 14, 2, 16 }, Color = { 120, 105, 220 } },
        { Id = "stage4_finish", Position = { 0, 16, -120 }, Size = { 20, 2, 20 }, Color = { 255, 200, 65 } },
    },
    Killbricks = {
        { Id = "lava_1", Position = { 0, 4.2, -36 }, Size = { 8, 0.8, 2.5 } },
        { Id = "lava_2", Position = { 0, 7.2, -72 }, Size = { 12, 0.8, 3 } },
        { Id = "lava_pit", Position = { 0, -4, -70 }, Size = { 40, 1, 130 } },
    },
    JumpPads = {
        { Id = "jump_1", Position = { 0, 7.3, -78 }, Size = { 6, 0.8, 6 }, BoostVelocity = 95 },
    },
    Checkpoints = {
        { Index = 1, Position = { 0, 3.5, -20 }, Size = { 6, 1, 6 }, Reward = 0, IsFinish = false },
        { Index = 2, Position = { 0, 5.5, -52 }, Size = { 6, 1, 6 }, Reward = 25, IsFinish = false },
        { Index = 3, Position = { 0, 17.5, -94 }, Size = { 6, 1, 6 }, Reward = 50, IsFinish = false },
        { Index = 4, Position = { 0, 17.5, -120 }, Size = { 8, 1, 8 }, Reward = 150, IsFinish = true },
    },
}

local function nonEmpty(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

local function vec3(value: any, label: string, fallback: { number }, positiveOnly: boolean): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be a 3-number table`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local n = value[index]
        if type(n) ~= "number" or n ~= n or (positiveOnly and n <= 0) then
            error(`{label}[{index}] is invalid`, 3)
        end
        out[index] = n
    end
    return out
end

local function rgb(value: any, label: string, fallback: { number }): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be an RGB table of 3 numbers`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel ~= channel or channel < 0 or channel > 255 then
            error(`{label}[{index}] must be between 0 and 255`, 3)
        end
        out[index] = math.floor(channel)
    end
    return out
end

local function normalisePlatforms(rawList: any): { Platform }
    local out: { Platform } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("platform entry must be a table", 3)
        end
        local id = nonEmpty(raw.Id, "platform Id")
        if seen[id] then
            error(`duplicate platform id: {id}`, 3)
        end
        seen[id] = true
        table.insert(out, {
            Id = id,
            Position = vec3(raw.Position, `platform {id} Position`, { 0, 2, 0 }, false),
            Size = vec3(raw.Size, `platform {id} Size`, { 10, 2, 10 }, true),
            Color = rgb(raw.Color, `platform {id} Color`, { 85, 145, 195 }),
        })
    end
    return out
end

local function normaliseKillbricks(rawList: any): { Killbrick }
    local out: { Killbrick } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("killbrick entry must be a table", 3)
        end
        local id = nonEmpty(raw.Id, "killbrick Id")
        if seen[id] then
            error(`duplicate killbrick id: {id}`, 3)
        end
        seen[id] = true
        table.insert(out, {
            Id = id,
            Position = vec3(raw.Position, `killbrick {id} Position`, { 0, 3, 0 }, false),
            Size = vec3(raw.Size, `killbrick {id} Size`, { 8, 1, 2 }, true),
        })
    end
    return out
end

local function normaliseJumpPads(rawList: any): { JumpPad }
    local out: { JumpPad } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("jump pad entry must be a table", 3)
        end
        local id = nonEmpty(raw.Id, "jump pad Id")
        if seen[id] then
            error(`duplicate jump pad id: {id}`, 3)
        end
        seen[id] = true
        local boost = if raw.BoostVelocity == nil then 90 else raw.BoostVelocity
        if type(boost) ~= "number" or boost ~= boost or boost <= 0 then
            error(`jump pad {id} BoostVelocity must be positive`, 3)
        end
        table.insert(out, {
            Id = id,
            Position = vec3(raw.Position, `jump pad {id} Position`, { 0, 3, 0 }, false),
            Size = vec3(raw.Size, `jump pad {id} Size`, { 6, 1, 6 }, true),
            BoostVelocity = boost,
        })
    end
    return out
end

local function normaliseCheckpoints(rawList: any): { Checkpoint }
    local out: { Checkpoint } = {}
    local seen: { [number]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("checkpoint entry must be a table", 3)
        end
        local index = whole(raw.Index, "checkpoint Index", 1)
        if seen[index] then
            error(`duplicate checkpoint index: {index}`, 3)
        end
        seen[index] = true
        local reward = whole(if raw.Reward == nil then 0 else raw.Reward, `checkpoint {index} Reward`, 0)
        table.insert(out, {
            Index = index,
            Position = vec3(raw.Position, `checkpoint {index} Position`, { 0, 3.5, 0 }, false),
            Size = vec3(raw.Size, `checkpoint {index} Size`, { 6, 1, 6 }, true),
            Reward = reward,
            IsFinish = raw.IsFinish == true,
        })
    end
    if #out == 0 then
        error("obby course must have at least one checkpoint", 3)
    end
    table.sort(out, function(a: Checkpoint, b: Checkpoint): boolean
        return a.Index < b.Index
    end)
    return out
end

function Course.normalise(config: any): CourseData
    local rawObby = if type(config) == "table" and type(config.Obby) == "table" then config.Obby else {}
    local platformsSrc = if type(rawObby.Platforms) == "table" then rawObby.Platforms else DEFAULT_COURSE.Platforms
    local killbricksSrc = if type(rawObby.Killbricks) == "table" then rawObby.Killbricks else DEFAULT_COURSE.Killbricks
    local jumpPadsSrc = if type(rawObby.JumpPads) == "table" then rawObby.JumpPads else DEFAULT_COURSE.JumpPads
    local checkpointsSrc = if type(rawObby.Checkpoints) == "table"
        then rawObby.Checkpoints
        else DEFAULT_COURSE.Checkpoints

    return {
        Platforms = normalisePlatforms(platformsSrc),
        Killbricks = normaliseKillbricks(killbricksSrc),
        JumpPads = normaliseJumpPads(jumpPadsSrc),
        Checkpoints = normaliseCheckpoints(checkpointsSrc),
    }
end

function Course.findCheckpoint(course: CourseData, index: number): Checkpoint?
    for _, cp in ipairs(course.Checkpoints) do
        if cp.Index == index then
            return cp
        end
    end
    return nil
end

function Course.checkpointPosition(course: CourseData, index: number): { number }
    local cp = Course.findCheckpoint(course, index) or course.Checkpoints[1]
    return { cp.Position[1], cp.Position[2] + 4, cp.Position[3] }
end

function Course.canAdvanceCheckpoint(currentHighest: number, touchedIndex: number): boolean
    return touchedIndex > currentHighest
end

function Course.checkpointReward(course: CourseData, index: number): number
    local cp = Course.findCheckpoint(course, index)
    return if cp then cp.Reward else 0
end

return Course
