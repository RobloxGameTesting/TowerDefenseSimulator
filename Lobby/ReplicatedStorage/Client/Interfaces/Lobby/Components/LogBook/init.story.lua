local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Time = require(ReplicatedStorage.Client.Modules.Time)

local parentModule = require(script.Parent)

local content = Content("NewEnemies")
local content2 = Content("Maps")

return function(p)
	local element = React.createElement(function()
		local state, setState = React.useState("Selection")
		local state2, setState2 = React.useState("Enemies")

		local state3, setState3 = React.useState(nil)
		local state4, setState4 = React.useState(nil)

		local enemies = React.useMemo(function()
			local random = Random.new()
			local result = {}

			for _, child in content:GetChildren() do
				local v = {
					name = child.Name,
					displayName = child.Name,
					locked = random:NextNumber() >= 0.5,
					icon = Icons.Enemies[child.Name] or Icons.LegacyEnemies[child.Name] or "rbxassetid://15913919212",
					legacy = Icons.Enemies[child.Name] == nil and Icons.LegacyEnemies[child.Name] ~= nil
				}
				table.insert(result, v)
			end

			return result
		end, {})

		local maps = React.useMemo(function()
			local result = {}

			for _, moduleScript in content2:GetChildren() do
				local v

				if moduleScript:IsA("ModuleScript") then
					v = require(moduleScript)
				else
					v = require(moduleScript.Data)
				end

				local v2, v3 = Time(Random.new():NextInteger(0, 3600))

				local scores = {
					{
						name = "Wins",
						value = Random.new():NextInteger(0, 1000)
					},
					{
						name = "Losses",
						value = Random.new():NextInteger(0, 1000)
					},
					{
						name = "W/L Ratio",
						value = string.format("%.1f", Random.new():NextNumber(0, 5))
					},
					{
						name = "Best Time",
						value = string.format("%02d:%02d", v2, v3)
					}
				}

				local modes = {
					{
						name = "Fallen",
						wave = Random.new():NextInteger(0, 40),
						maxWave = 40,
						icon = 18757025100,
						color = Color3.fromRGB(244, 117, 255)
					},
					{
						name = "Molten",
						wave = Random.new():NextInteger(0, 40),
						maxWave = 40,
						icon = 18757025100,
						color = Color3.fromRGB(245, 108, 45)
					},
					{
						name = "Intermediate",
						wave = Random.new():NextInteger(0, 40),
						maxWave = 40,
						icon = 18757025100,
						color = Color3.fromRGB(0, 100, 8)
					}
				}

				table.insert(result, {
					name = moduleScript.Name,
					icon = v.ImageID or "rbxassetid://15913919212",
					difficulty = v.Difficulty,
					scores = scores,
					modes = modes
				})
			end

			return result
		end, {})

		React.useEffect(function()
			if enemies then
				for _, v in enemies do
					if v.name == "Nerd Duck" then
						setState3(v)
						setState("Information")

						return
					end
				end
			end
		end, { enemies })

		return React.createElement(parentModule, {
			page = state,
			onEnemySelected = function(p2)
				setState3(p2)
				setState("Information")
			end,
			onMapSelected = function(p2)
				setState4(p2)
				setState("Selection")
			end,
			onBack = function()
				setState3(nil)
				setState4(nil)

				setState("Selection")
			end,
			onTabSelected = function(p2: string)
				if p2 == state2 then
					return
				end

				setState3(nil)
				setState4(nil)

				setState("Selection")
				setState2(p2)
			end,
			tab = state2,
			selectedEnemy = state3,
			selectedMap = state4,
			sortedAchievements = {},
			maps = maps,
			enemies = enemies
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end