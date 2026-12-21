--!strict
-- DevConsole (client): binds Wally Cmdr to F2 when present.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DevConsoleClient = { Id = "DevConsole" }

function DevConsoleClient.Start(): any
    local ok, err = pcall(function()
        local cmdrClient = ReplicatedStorage:FindFirstChild("CmdrClient")
        if cmdrClient and cmdrClient:IsA("ModuleScript") then
            local Cmdr = require(cmdrClient)
            Cmdr:SetActivationKeys({ Enum.KeyCode.F2 })
        end
    end)
    if not ok then
        warn(`[DevConsole] CmdrClient unavailable: {err}`)
    end

    return {
        invoke = function(cmdName: string, args: { any }?): (boolean, string)
            local folder = ReplicatedStorage:FindFirstChild("DevConsoleRemotes")
            local rf = if folder then folder:FindFirstChild("Execute") else nil
            if rf and rf:IsA("RemoteFunction") then
                return rf:InvokeServer(cmdName, args or {})
            end
            return false, "DevConsole remote unavailable"
        end,
    }
end

return DevConsoleClient
