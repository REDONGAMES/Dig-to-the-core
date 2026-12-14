-- Run from Roblox Studio in Edit mode before applying lobby changes.
local placeId = 85006610134536
local universeId = 10786765218
assert(game.PlaceId == placeId and game.GameId == universeId,
    ("Wrong lobby target. Expected place %s in universe %s, got %s in %s")
        :format(placeId, universeId, game.PlaceId, game.GameId))
assert(not game:GetService("RunService"):IsRunning(), "Stop the play test before editing")
return game.PlaceId, game.GameId, game.PlaceVersion
