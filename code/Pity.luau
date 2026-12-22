--!strict
-- Pity for a rare drop. AlterioProductions. See LICENSE: do not share or sell.
-- Put this ModuleScript in ServerScriptService and roll on the server only.
--
--   local Pity = require(game.ServerScriptService.Pity)
--   local won, misses = Pity.roll(data.misses)
--   data.misses = misses          -- save this with the player's data, one count per item
--
-- With these numbers, after 25 rolls about 99 in 100 players have the item.
-- With a flat 5% it is about 72 in 100.

local Pity = {}

Pity.BASE = 0.05        -- 5% on a normal roll
Pity.STARTS_AFTER = 12  -- misses in a row before the chance starts to rise
Pity.STEP = 0.03        -- +3 percentage points on every roll after that

local rng = Random.new()

-- The real chance of the NEXT roll, from 0 to 1. Show this number to the player.
function Pity.chance(misses: number): number
	local extra = math.max(0, misses - Pity.STARTS_AFTER + 1)
	return math.min(1, Pity.BASE + Pity.STEP * extra)
end

-- Returns whether they won, and the new miss count to save.
function Pity.roll(misses: number): (boolean, number)
	if rng:NextNumber() < Pity.chance(misses) then
		return true, 0
	end
	return false, misses + 1
end

return Pity

-- Before you ship it:
-- * Pity raises the overall drop rate: about 8.2% on average here, not 5%. Tune BASE if your economy needs 5%.
-- * If a roll can be bought with Robux, or with currency bought with Robux, Roblox counts it as a paid random item.
--   Show every outcome's percentage before the purchase, and update it when pity changes it: use Pity.chance(misses).
--   Check PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted and give those players another way.
--   Rules: https://create.roblox.com/docs/production/monetization/paid-random-items
