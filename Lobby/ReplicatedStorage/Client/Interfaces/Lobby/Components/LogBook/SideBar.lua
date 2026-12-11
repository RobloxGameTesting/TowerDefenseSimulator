local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sidebars = script.Parent.Sidebars

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local EnemySidebar = require(Sidebars.EnemySidebar)
local MapSidebar = require(Sidebars.MapSidebar)

local memo = React.memo
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useSpring = ReactFlow.useSpring

local function SideBar(props)
	local selectedEnemy = props.selectedEnemy
	local selectedMap = props.selectedMap
	local tab = props.tab

	local state, setState = useState(true)
	local transparency, v = useSpring({ start = 1, target = 0, damper = 0.6, speed = 20 })

	local v2, v3 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 16 })

	local v4, v5 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 20 })

	useEffect(function()
		v3({ force = 10 })

		v5({
			target = tab == "Maps" and 1 or 0
		})
	end, { tab })

	useEffect(function()
		if state then
			v3({ force = 10 })
		end

		v({
			target = state and 1 or 0
		})
	end, { state })

	if tab == "Achievements" then
		return nil
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.6,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromScale(0.392, 0.906)
	}, {
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2
		}),
		enemyPreview = tab == "Enemies" and selectedEnemy and createElement(EnemySidebar, {
			selectedEnemy = selectedEnemy,
			setIsLoading = setState,
			transparency = transparency
		}),
		mapPreview = tab == "Maps" and selectedMap and createElement(MapSidebar, {
			selectedMap = selectedMap,
			setIsLoading = setState,
			transparency = transparency
		}),
		holder = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = state and not selectedEnemy and not selectedMap
		}, {
			thinking = createElement("ImageLabel", {
				Size = UDim2.fromScale(0.6, 0.6),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = "rbxassetid://85032210421620",
				ScaleType = Enum.ScaleType.Fit,
				ImageTransparency = 0.9
			}, {
				uIScale = createElement("UIScale", {
					Scale = v2:map(function(p)
						return 1 + p * 0.5
					end)
				})
			}),
			enemyText = createElement("TextLabel", {
				Text = "select an enemy to preview",
				Font = Enum.Font.GothamMedium,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Position = v4:map(function(p)
					local v6 = 1 - p
					return UDim2.fromScale(0.5, 0.4 + v6 * 0.1)
				end),
				Size = UDim2.fromScale(1, 0.04),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				TextTransparency = v4:map(function(p)
					return p
				end),
				ZIndex = 9
			}),
			mapText = createElement("TextLabel", {
				Text = "select a map to view",
				Font = Enum.Font.GothamMedium,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Position = v4:map(function(p)
					return UDim2.fromScale(0.5, 0.4 + p * 0.1)
				end),
				Size = UDim2.fromScale(1, 0.04),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				TextTransparency = v4:map(function(p)
					return 1 - p
				end),
				ZIndex = 9
			})
		}),
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 0.649 })
	})
end

return memo(SideBar)