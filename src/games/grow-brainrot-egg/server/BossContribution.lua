--!strict
local Journey = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.Journey)
return function(player: Player, profile: any, rank: any, damage: number, remotes: any)
    Journey.record(profile, "boss")
    remotes.ToastMsg:FireClient(player, string.format("#%d • %d DMG • +%d", rank.rank, damage, rank.coins))
end
