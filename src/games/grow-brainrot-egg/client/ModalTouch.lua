--!strict
return function(playerGui: Instance): (boolean) -> ()
    local hidden = false
    local active: ScreenGui? = nil
    local wasEnabled = false
    local watcher: RBXScriptConnection? = nil
    local function update(hide: boolean)
        hidden = hide
        local gui = playerGui:FindFirstChild("TouchGui")
        if hide and gui and gui:IsA("ScreenGui") then
            if active ~= gui then
                if watcher then
                    watcher:Disconnect()
                end
                active, wasEnabled = gui, gui.Enabled
                watcher = gui:GetPropertyChangedSignal("Enabled"):Connect(function()
                    if hidden and gui.Enabled then
                        wasEnabled = true
                        gui.Enabled = false
                    end
                end)
            end
            gui.Enabled = false
        elseif not hide and active then
            if watcher then
                watcher:Disconnect()
                watcher = nil
            end
            active.Enabled = wasEnabled
            active = nil
        end
    end
    playerGui.ChildAdded:Connect(function(child)
        if child.Name == "TouchGui" and hidden then
            update(true)
        end
    end)
    return update
end
