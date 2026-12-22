--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Emotes.Catalog)
local Responsive = require(script.Parent.Ui.Responsive)
local Animator = require(script.Animator)
local buildHudButton = require(script.HudButton)
local bindInput = require(script.InputBind)
local buildMenuUi = require(script.MenuUi)
local buildWheelUi = require(script.WheelUi)

local Emotes = { Id = "Emotes", Depends = { "Ui" } }
local DEFINITION = { Folder = "Emotes", Events = { "State", "Play" }, Functions = { "Action", "Trigger" } }

function Emotes.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent, playEvent = remotes.State :: RemoteEvent, remotes.Play :: RemoteEvent
    local actionFn, catalog = remotes.Action :: RemoteFunction, Catalog.catalog(ctx.Config)
    local api: any = { feedback = nil }

    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.ScreenInsets, gui.DisplayOrder =
        "EmotesGui", false, Enum.ScreenInsets.CoreUISafeInsets, 25
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    Responsive(gui)

    local function invoke(op: string, a1: any, a2: any)
        local ok, reason = actionFn:InvokeServer(op, a1, a2)
        if not ok and type(reason) == "string" and api.feedback and type(api.feedback.notify) == "function" then
            api.feedback.notify(reason)
        end
    end
    local animator = Animator.new(function()
        task.spawn(invoke, "stop", nil, nil)
    end)

    local menu: any, wheel: any
    local function toggleWheel()
        if menu.isOpen() then
            menu.setOpen(false)
        end
        wheel.setOpen(not wheel.isOpen())
        if wheel.isOpen() then
            task.spawn(invoke, "state", nil, nil)
        end
    end
    local function send(op: string)
        return function(arg: any)
            task.spawn(invoke, op, arg, nil)
        end
    end
    local hudBtn = buildHudButton(gui, toggleWheel)
    wheel = buildWheelUi(gui, {
        onPlay = send("play"),
        onStop = send("stop"),
        onOpenMenu = function()
            menu.setOpen(true)
        end,
    })
    menu = buildMenuUi(gui, {
        onPlay = send("play"),
        onUnlock = send("unlock"),
        onToggleEquip = function(id: string, slot: number?)
            task.spawn(invoke, if slot then "unequip" else "equip", if slot then slot else id, nil)
        end,
    })

    local unbindInput = bindInput({ wheel = wheel, menu = menu, toggleWheel = toggleWheel })
    local stateConn = stateEvent.OnClientEvent:Connect(function(state: any)
        wheel.render(state)
        menu.render(state)
        hudBtn.setActive(state and state.ActiveId ~= nil)
    end)
    local playConn = playEvent.OnClientEvent:Connect(function(target: Player, id: any, dur: number?, loop: boolean?)
        if type(id) ~= "string" then
            animator.stop(target)
            return
        end
        local spec = Catalog.getEmote(catalog, id)
        animator.play(target, id, dur or 0, loop == true, if spec then spec.Accent else { 120, 200, 255 })
    end)
    api.cleanup = function()
        stateConn:Disconnect()
        playConn:Disconnect()
        unbindInput()
        animator.destroy()
        gui:Destroy()
    end
    return api
end
function Emotes.Start(ctx: any, api: any)
    api.feedback = ctx.get("Feedback")
end
function Emotes.Destroy(_ctx: any, api: any)
    if api and type(api.cleanup) == "function" then
        api.cleanup()
    end
end
return Emotes
