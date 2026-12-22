--!strict
-- Eight independent MOKUVA images use full-size Roblox thumbnails.
local ContentProvider = game:GetService("ContentProvider")
local IDS: { [string]: number } = {
    auto = 77976579102489,
    avatars = 87435314389463,
    book = 98828650059004,
    boss = 112679318310711,
    coins = 115143189374802,
    pets = 137865531681876,
    plot = 108477946947687,
    store = 117208201964268,
}
local status: { [string]: boolean } = {}
local waiting: { [string]: { () -> () } } = {}

local function load(key: string, url: string)
    local success = false
    local ok = pcall(function()
        ContentProvider:PreloadAsync({ url }, function(_, result)
            success = result == Enum.AssetFetchStatus.Success
        end)
    end)
    status[key] = ok and success
    local callbacks = waiting[key] or {}
    waiting[key] = nil
    if status[key] then
        for _, reveal in callbacks do
            reveal()
        end
    end
end

return function(fallback: GuiObject, key: string)
    local id = IDS[key]
    if not id then
        return
    end
    local url = "rbxthumb://type=Asset&id=" .. tostring(id) .. "&w=420&h=420"
    local icon = Instance.new("ImageLabel")
    icon.Name = "Art_" .. key
    icon.BackgroundTransparency, icon.ImageTransparency = 1, 1
    icon.Image, icon.ScaleType = url, Enum.ScaleType.Fit
    icon.Size, icon.Position, icon.ZIndex = fallback.Size, fallback.Position, fallback.ZIndex + 1
    icon.Parent = fallback.Parent
    local function reveal()
        if icon.Parent and fallback.Parent then
            icon.ImageTransparency, fallback.Visible = 0, false
        end
    end
    fallback.Destroying:Connect(function()
        icon:Destroy()
    end)
    if status[key] then
        reveal()
    elseif status[key] == nil then
        if not waiting[key] then
            waiting[key] = { reveal }
            task.spawn(load, key, url)
        else
            table.insert(waiting[key], reveal)
        end
    end
end
