--!strict
local Eggs = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local Controls = require(script.Parent.EggControls)
local Format = require(script.Parent.NumberFormat)
local Theme = require(script.Parent.UiTheme)
local text = require(script.Parent.UiText)
local ClientLocale = require(script.Parent.ClientLocale)

local function preview(egg: any)
    return { kind = "egg", id = egg.id, color = Color3.fromRGB(egg.color[1], egg.color[2], egg.color[3]) }
end

local function nameOf(label: string): string
    local locale = ClientLocale.get()
    if locale == "es" then
        return (label:gsub("^Huevo ", ""))
    elseif locale == "en" then
        return (label:gsub(" Egg$", ""))
    end
    return label
end

return function(tab: string, state: any, remotes: any, t: any, add: any, refresh: () -> (), navigate: (string) -> ())
    if tab == "eggs" then
        for _, egg in ipairs(Eggs.list()) do
            local qty = (state.eggs or {})[egg.id] or 0
            local art = preview(egg)
            add(nameOf(t(egg.nameKey)) .. (if qty > 0 then "\n×" .. qty else ""), art.color, function()
                navigate("egg:" .. egg.id)
            end, art)
        end
        return true
    end
    if tab == "egg_options" then
        Controls.render(state, remotes, t, add, refresh)
        return true
    end
    if tab:sub(1, 4) ~= "egg:" then
        return false
    end
    local egg = Eggs.byId(tab:sub(5))
    if not egg then
        return true
    end
    Controls.update(state, refresh)
    local qty = (state.eggs or {})[egg.id] or 0
    local art = preview(egg)
    if qty > 0 then
        add(Controls.hatchLabel(t) .. "\n" .. nameOf(t(egg.nameKey)) .. " ×" .. qty, Theme.GREEN, function()
            Controls.hatch(remotes, egg.id)
        end, art)
    end
    local buyQty = Controls.getQty()
    local price, sale = Eggs.quote(egg, workspace:GetServerTimeNow())
    local total = "$ " .. Format.compact(price * buyQty)
    if sale > 0 then
        total ..= string.format(" · -20%% %02d:%02d", math.floor(sale / 60), sale % 60)
    end
    add(t("buy") .. " ×" .. buyQty .. "\n" .. total, Theme.GOLD, function()
        remotes.BuyEgg:FireServer(egg.id, price, buyQty)
    end, art)
    add(t("odds"), Theme.BG_TOP, function()
        require(script.Parent.OddsView).select(egg.id)
        navigate("odds")
    end, "book")
    add(text("egg_options"), Theme.BG_TOP, function()
        navigate("egg_options")
    end, "auto")
    return true
end
