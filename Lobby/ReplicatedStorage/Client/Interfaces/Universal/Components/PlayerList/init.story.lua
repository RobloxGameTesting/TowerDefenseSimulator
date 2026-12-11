local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local parentModule = require(script.Parent)
local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

local useBinding = React.useBinding
local createElement = React.createElement

local count = 0

local random = Random.new()
local v = {
	"bark",
	"referee",
	"microphone",
	"conspiracy",
	"sick",
	"accurate",
	"fast",
	"salmon",
	"useful",
	"map"
}

local function generateRichText()
	local v2 = {
		"rainbow",
		"binary",
		"champion",
		"glitchy",
		"rich",
		"fallen",
		"polluted",
		"molten",
		"doge",
		"ocean",
		"sour",
		"sparkletime"
	}

	if random:NextInteger(1, 3) < 3 then
		return v2[random:NextInteger(1, #v2)]
	end
end

local function generateStatus() -- 1 equivalent call inferred from this helper
	local v2 = { "VIP", "Developer", "Owner" }

	return v2[random:NextInteger(1, #v2 + 1)]
end

local function generateStats()
	return {
		Triumphs = random:NextInteger(0, 69),
		Deaths = random:NextInteger(0, 420),
		Level = random:NextInteger(0, 256)
	}
end

local function generateMedals()
	return {
		Easy = random:NextInteger(0, 20),
		Normal = random:NextInteger(0, 40),
		Insane = random:NextInteger(0, 60)
	}
end

local function generateTowers() -- 1 equivalent call inferred from this helper
	return { "Elf Camp", "Ranger", "Military Base", "Mecha Base", "Scout" }
end

local function generatePlayer()
	local v2 = v[random:NextInteger(1, #v)] .. v[random:NextInteger(1, #v)]

	count += 1

	return {
		Username = v2,
		DisplayName = v2,
		UserId = count - 1 + 19004289,
		WinRatio = math.random() + math.random(),
		MapsCleared = math.random(1, 250),
		LoginStreak = math.random(0, 7),
		Map = "Grass Isle",
		Medals = generateMedals(),
		Stats = generateStats(),
		Towers = generateTowers(), -- inferred equivalent call
		Status = generateStatus(), -- inferred equivalent call
		Verified = random:NextInteger(1, 2) == 1,
		Tag = generateRichText()
	}
end

local function PlayerListPane(_)
	local visible, v2 = useBinding(true)
	local selectedPlayerId, v3 = useBinding(nil)

	useEvent(UserInputService.InputBegan, function(p, p2)
		if not p2 and p.UserInputType == Enum.UserInputType.Keyboard and p.KeyCode == Enum.KeyCode.V then
			v2(not visible:getValue())
		end
	end, { visible })

	return createElement(parentModule, {
		Visible = visible,
		ShowProfile = useBinding(false),
		SetShowProfile = function() end,
		SelectedPlayerId = selectedPlayerId,
		SetSelectedPlayerId = function(p: number)
			v3(p)
		end
	})
end

return function(p)
	local element = createElement(PlayerListPane, {})
	local root = ReactRoblox.createRoot(p)
	local v2 = {}
	local flag = true

	for _ = 1, 45 do
		tbl.insert(v2, generatePlayer())
	end

	tbl.sort(v2, function(p2, p3): boolean
		if p2.Stats.Level == p3.Stats.Level then
			return p2.Username < p3.Username
		end

		return p2.Stats.Level > p3.Stats.Level
	end)

	PlayerListStore.setPlayers(v2)

	local thread = task.spawn(function()
		while flag do
			task.wait(random:NextNumber(0.01, 0.05))

			if random:NextInteger(1, 2) == 1 and #v2 > 5 then
				tbl.remove(v2, random:NextInteger(1, #v2))
			else
				tbl.insert(v2, generatePlayer())
				tbl.sort(v2, function(p2, p3): boolean
					if p2.Stats.Level == p3.Stats.Level then
						return p2.Username < p3.Username
					end

					return p2.Stats.Level > p3.Stats.Level
				end)
			end

			PlayerListStore.setPlayers(v2)
		end
	end)

	root:render(element)

	return function()
		if thread then
			task.cancel(thread)
			thread = nil
		end

		flag = false
		root:unmount()
	end
end