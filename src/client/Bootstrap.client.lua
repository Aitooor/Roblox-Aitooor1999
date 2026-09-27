--!strict
-- Client entry point: loads every sibling ModuleScript as a controller and runs
-- its Init() then Start() lifecycle methods.

local controllers = {}

for _, child in script.Parent:GetChildren() do
    if child:IsA("ModuleScript") then
        local controller = require(child)
        if type(controller.Init) == "function" then
            controller:Init()
            table.insert(controllers, controller)
        end
    end
end

for _, controller in controllers do
    if type(controller.Start) == "function" then
        controller:Start()
    end
end

print(`[Client] bootstrapped {#controllers} controller(s)`)
