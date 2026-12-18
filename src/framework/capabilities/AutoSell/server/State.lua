--!strict
-- AutoSell (server state): per-player filter configs, Economy payouts, and remote push.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Filter = require(ReplicatedStorage.Framework.Capability.AutoSell.Filter)

local State = {}

function State.new(deps: any): any
    local byPlayer: { [Player]: any } = {}
    local persistence: any = nil
    local economy: any = nil

    local function forPlayer(player: Player): any
        local st = byPlayer[player]
        if not st then
            st = Filter.new(deps.config)
            if persistence and type(persistence.get) == "function" then
                st.hydrate(persistence.get(player, "AutoSell"))
            end
            byPlayer[player] = st
        end
        return st
    end

    local function saveAndPush(player: Player)
        local st = forPlayer(player)
        if persistence and type(persistence.set) == "function" then
            persistence.set(player, "AutoSell", st.serialize())
        end
        deps.stateEvent:FireClient(player, st.snapshot())
    end

    local function shouldSell(player: Player, item: any): (boolean, string)
        local decision = forPlayer(player).shouldSell(item)
        return decision.Sell, decision.Reason
    end

    local function tryAutoSell(player: Player, item: any, value: number, currency: string?): (boolean, string)
        local ok, reason = shouldSell(player, item)
        if not ok then
            return false, reason
        end
        local curr = currency or "Coins"
        local amount = math.max(0, math.floor(tonumber(value) or 0))
        if amount > 0 and economy and type(economy.add) == "function" then
            economy.add(player, curr, amount, "AutoSell")
        end
        deps.soldEvent:FireClient(player, { Rarity = item.Rarity, Value = amount, Currency = curr })
        deps.soldSignal:fire(player, item, amount, curr)
        return true, "Sold"
    end

    return {
        setPersistence = function(api: any)
            persistence = api
        end,
        setEconomy = function(api: any)
            economy = api
        end,
        toggleEnabled = function(player: Player): boolean
            local st = forPlayer(player)
            st.setEnabled(not st.isEnabled())
            saveAndPush(player)
            return true
        end,
        toggleKeepLocked = function(player: Player): boolean
            local st = forPlayer(player)
            st.setKeepLocked(not st.isKeepLocked())
            saveAndPush(player)
            return true
        end,
        toggleRarity = function(player: Player, rarity: any): boolean
            if type(rarity) ~= "string" then
                return false
            end
            forPlayer(player).toggleRarity(rarity)
            saveAndPush(player)
            return true
        end,
        shouldSell = shouldSell,
        tryAutoSell = tryAutoSell,
        push = function(player: Player)
            deps.stateEvent:FireClient(player, forPlayer(player).snapshot())
        end,
        clear = function(player: Player)
            byPlayer[player] = nil
        end,
    }
end

return State
