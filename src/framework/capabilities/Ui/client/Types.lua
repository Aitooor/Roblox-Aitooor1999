--!strict
-- Shared shapes of the screen: what one row view holds and what the single screen state carries.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Menu = require(ReplicatedStorage.Framework.Capability.Ui.Menu)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

export type RowView = {
    frame: Frame,
    label: TextLabel,
    value: TextLabel,
    button: TextButton,
}

export type State = {
    gui: ScreenGui,
    scale: UIScale,
    backdrop: TextButton,
    toggle: TextButton,
    closeBtn: TextButton,
    panel: Frame,
    strip: ScrollingFrame,
    list: ScrollingFrame,
    title: TextLabel,
    theme: Theme.Spec,
    tabs: { Menu.Tab },
    tabButtons: { [string]: TextButton },
    views: { [string]: { [string]: RowView } },
    handlers: { [string]: (string) -> () },
    selected: string?,
    open: boolean,
    inputConn: RBXScriptConnection?,
}

return {}
