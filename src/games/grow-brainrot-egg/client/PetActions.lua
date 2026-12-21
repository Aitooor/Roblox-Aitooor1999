--!strict
-- Renders Equip Best 12 and Sell Weak action cards for pet management.

local UiTheme = require(script.Parent.UiTheme)

local PetActions = {}

function PetActions.render(
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?) -> ()
)
    local count = state.creatureCount or 0
    local equipLabel = "EQUIP BEST 12\n" .. tostring(math.min(12, count)) .. " / " .. tostring(count)
    addCard(
        equipLabel,
        if count > 0 then UiTheme.GREEN else UiTheme.BG_DARK,
        if count > 0
            then function()
                remotes.ManagePets:FireServer("equip_best")
            end
            else nil
    )

    local extras = math.max(0, count - 12)
    local sellLabel = "SELL WEAK\n" .. tostring(extras) .. " " .. t("pets")
    addCard(
        sellLabel,
        if extras > 0 then UiTheme.GOLD else UiTheme.BG_DARK,
        if extras > 0
            then function()
                remotes.ManagePets:FireServer("sell_weak")
            end
            else nil
    )
end

return PetActions
