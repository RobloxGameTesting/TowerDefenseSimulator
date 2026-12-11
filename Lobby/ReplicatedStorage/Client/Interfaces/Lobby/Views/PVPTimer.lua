local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useChild = require(ReplicatedStorage.Client.Interfaces.Hooks.useChild)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useServerTick = require(ReplicatedStorage.Client.Interfaces.Hooks.useServerTick)

local createElement = React.createElement

local part = Instance.new("Part")
part:PivotTo(CFrame.new(0, 100000, 0))

return function()
	local v = useChild(useChild(Workspace, "PvP", part), "Root", part)

	local v2 = useFFlag("pvp.enabled", false, { isBinding = true })

	local v3 = {
		useFFlag("pvp.starts_at", 1715984307, { isBinding = true }),
		useFFlag("pvp.ends_at", 1716220800, { isBinding = true }),
		(useServerTick():map(function(p)
			return p + 1000
		end))
	}
	local joinBindings = React.joinBindings(v3)

	local v4 = {
		v2,
		(joinBindings:map(function(list): boolean
			local v4

			if list[3] < list[1] then
				v4 = list[1] - list[3]
			else
				v4 = list[2] - list[3]
			end

			return v4 <= 0
		end))
	}
	local mapped = React.joinBindings(v4):map(function(list)
		return list[1] and not list[2]
	end)

	local element = createElement("BillboardGui", {
		ExtentsOffset = Vector3.new(0, 0, 1),
		MaxDistance = 60,
		Enabled = mapped,
		Size = UDim2.fromScale(4, 2),
		StudsOffsetWorldSpace = Vector3.new(0, 10, 0)
	}, {
		status = createElement(
			"Frame",
			{
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1.48, 1),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1
			},
			{
				banner = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 0.4,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(2.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				}, {
					gradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.05, 0.5),
							NumberSequenceKeypoint.new(0.2, 0.2),
							NumberSequenceKeypoint.new(0.8, 0.2),
							NumberSequenceKeypoint.new(0.95, 0.5),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}),
				timer = createElement("TextLabel", {
					Font = Enum.Font.GothamBlack,
					Size = UDim2.fromScale(2, 0.5),
					Position = UDim2.fromScale(0.5, -0.45),
					AnchorPoint = Vector2.new(0.5, 0),
					TextScaled = true,
					BackgroundTransparency = 1,
					TextColor3 = Color3.fromRGB(255, 170, 0),
					Text = joinBindings:map(function(list)
						local v5 = list[3] < list[1]
						local v6

						if v5 then
							v6 = list[1] - list[3]
						else
							v6 = list[2] - list[3]
						end

						local v7 = math.floor(v6 / 86400)
						local v8 = math.floor(v6 / 3600)
						local v9 = math.ceil(v6 / 60)
						local v10 = v7 > 0 and "day" or v8 > 0 and "hour" or "minute"

						if v10 == "day" then
							v9 = v7
						elseif v10 == "hour" then
							v9 = v8
						end

						return `{v5 and "Starts" or "Ends"} in {v9} {v10}{v9 > 1 and "s" or ""}!`
					end)
				}, {
					padding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 30),
						PaddingRight = UDim.new(0, 30)
					}),
					gradient = createElement("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(0.6, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
						})
					}),
					stroke = createElement("UIStroke", {
						Thickness = 2,
						LineJoinMode = Enum.LineJoinMode.Round,
						Transparency = 0.35
					})
				}),
				title = createElement("TextLabel", {
					Font = Enum.Font.GothamBlack,
					Size = UDim2.fromScale(2, 0.8),
					Position = UDim2.fromScale(0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					TextScaled = true,
					BackgroundTransparency = 1,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					Text = "⚔️ PVP TESTING ⚔️"
				}, {
					padding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 30),
						PaddingRight = UDim.new(0, 30)
					}),
					gradient = createElement("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(0.6, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
						})
					}),
					stroke = createElement("UIStroke", {
						Thickness = 2,
						LineJoinMode = Enum.LineJoinMode.Round,
						Transparency = 0.35
					})
				})
			}
		)
	})

	return ReactRoblox.createPortal({ timer = element }, v, "PVPTimer")
end