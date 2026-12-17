--!strict
-- Shared state shape for the Feedback client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

export type State = {
    gui: ScreenGui,
    theme: Theme.Spec,
    queue: any,
    stack: ScrollingFrame,
    labels: { [string]: TextLabel },
    suffixes: { [string]: string },
    rendered: { [number]: TextLabel },
    hpFill: Frame,
    hpText: TextLabel,
    hpTween: Tween?,
    bannerFrame: Frame,
    bannerTitle: TextLabel,
    bannerSubtitle: TextLabel,
    bannerGen: number,
    connections: { RBXScriptConnection },
    charConnections: { RBXScriptConnection },
    running: boolean,
}

return {}
