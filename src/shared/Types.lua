--!strict
-- Shared type definitions. Require this module to reference the exported types.

export type PlayerData = {
	coins: number,
	level: number,
}

export type Service = {
	Init: (self: Service) -> (),
	Start: ((self: Service) -> ())?,
}

return {}
