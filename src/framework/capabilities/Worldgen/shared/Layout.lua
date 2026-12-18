--!strict
-- Pure world layout facade. Re-exports the public types and planners while
-- delegating to focused submodules under Worldgen/shared.

local BoundedLayout = require("./BoundedLayout")
local ChunkLayout = require("./ChunkLayout")
local LayoutSettings = require("./LayoutSettings")
local LayoutTypes = require("./LayoutTypes")

local Layout = {}

export type Helpers = LayoutTypes.Helpers
export type Platform = LayoutTypes.Platform
export type ChunkPlan = LayoutTypes.ChunkPlan
export type Area = LayoutTypes.Area
export type Mode = LayoutTypes.Mode

Layout.settings = LayoutSettings.resolve
Layout.mode = LayoutSettings.mode
Layout.chunk = ChunkLayout.generate
Layout.bounded = BoundedLayout.generate

return Layout
