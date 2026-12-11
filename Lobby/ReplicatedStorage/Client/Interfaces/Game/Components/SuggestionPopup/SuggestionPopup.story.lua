local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CommunicationConfig = require(ReplicatedStorage.Shared.Data.CommunicationConfig)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local parentModule = require(script.Parent)

local createElement = React.createElement
local Type = CommunicationConfig.Type
local useEffect = React.useEffect
local useState = React.useState

local controls = {
	Flipped = false,
	Lifetime = 10,
	NameColor = Color3.fromRGB(1, 162, 255),
	SourceName = "Player2",
	StaggerTime = 0.2
}

local v = {
	[Type.PlaceTower] = "Place Scout",
	[Type.SellTower] = "Sell Minigunner",
	[Type.UpgradeTower] = "Upgrade Accelerator",
	[Type.UseAbility] = "Use Call to Arms",
	[Type.UseConsumable] = "Use Air Strike"
}

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
	story = function(p)
		local state, setState = useState(workspace:GetServerTimeNow())
		local state2, setState2 = useState({})
		local v2 = math.max(p.controls.Lifetime, 0)
		local v3 = math.max(p.controls.StaggerTime, 0)

		useEffect(function()
			setState2({})
			local v4 = true
			local threads = {}

			for k, v5 in CommunicationConfig.TypeOrder do
				local v6 = (k - 1) * v3
				threads[k] = task.delay(v6, function()
					if not v4 then
						return
					end

					local serverTimeNow = workspace:GetServerTimeNow()

					setState2(function(p2)
						local clone = table.clone(p2)
						clone[v5] = { createdAt = serverTimeNow, exiting = false }

						return clone
					end)

					if v2 <= 0 then
						return
					end

					table.insert(threads, task.delay(v2, function()
						if not v4 then
							return
						end

						setState2(function(p2)
							if p2[v5] == nil then
								return p2
							end

							local clone = table.clone(p2)
							clone[v5] = table.clone(clone[v5])
							clone[v5].exiting = true
							return clone
						end)
					end))
				end)
			end

			return function()
				v4 = false

				for _, v5 in threads do
					pcall(task.cancel, v5)
				end
			end
		end, { p.controls.Lifetime, p.controls.StaggerTime })

		useEffect(function()
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				setState(workspace:GetServerTimeNow())
			end)

			return function()
				heartbeatConnection:Disconnect()
			end
		end, {})
		local children = {}

		for k, v4 in CommunicationConfig.TypeOrder do
			local v5 = state2[v4]

			if v5 ~= nil then
				children[v4] = createElement(parentModule, {
					createdAt = v5.createdAt,
					currentTime = state,
					detail = v[v4],
					exiting = v5.exiting,
					icon = CommunicationConfig.TypeIcons[v4],
					layoutOrder = k,
					lifetime = p.controls.Lifetime,
					nameColor = p.controls.NameColor,
					showView = CommunicationConfig.MarkerTypes[v4] == true,
					slideDirection = p.controls.Flipped and -1 or 1,
					sourceName = p.controls.SourceName,
					zIndex = k,
					onDismiss = function()
						print(`Dismissed {v4}`)
					end,
					onExited = function()
						setState2(function(p2)
							if p2[v4] == nil then
								return p2
							end

							local clone = table.clone(p2)
							clone[v4] = nil
							return clone
						end)
					end,
					onView = function()
						print(`Viewed {v4}`)
					end
				})
			end
		end

		return createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(390, 740)
			},
			{
				list = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 24),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				popups = createElement(React.Fragment, {}, children)
			}
		)
	end
}