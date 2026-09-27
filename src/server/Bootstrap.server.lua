--!strict
-- Server entry point: loads every sibling ModuleScript as a service and runs
-- its Init() then Start() lifecycle methods.

local services = {}

for _, child in script.Parent:GetChildren() do
    if child:IsA("ModuleScript") then
        local service = require(child)
        if type(service.Init) == "function" then
            service:Init()
            table.insert(services, service)
        end
    end
end

for _, service in services do
    if type(service.Start) == "function" then
        service:Start()
    end
end

print(`[Server] bootstrapped {#services} service(s)`)
