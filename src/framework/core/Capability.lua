--!strict
-- Pure capability registry maths: contract types, validation, dependency
-- ordering, realm module resolution and boot. The realm runners bind Roblox and
-- call Capability.assemble + Capability.boot with the modules they loaded.

local Boot = require("./CapabilityBoot")
local Order = require("./CapabilityOrder")
local Resolve = require("./CapabilityResolve")
local Types = require("./CapabilityTypes")

export type Composition = Types.Composition
export type Part = Types.Part
export type Reporter = Types.Reporter
export type Lookups = Types.Lookups

local Capability = {}

Capability.validate = Order.validate
Capability.order = Order.order
Capability.resolveModule = Resolve.resolveModule
Capability.assemble = Resolve.assemble
Capability.boot = Boot.boot
Capability.destroy = Boot.destroy

return Capability
