local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)

local ItemController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ItemController)
local ItemPreview = require(ReplicatedStorage.Client.Interfaces.Components.ItemPreview)
local useOneShot = require(ReplicatedStorage.Client.Interfaces.Hooks.useOneShot)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useEffect = React.useEffect

local v = {
	Coins = { Icons.CoinsTiny, Icons.CoinsSmall, Icons.CoinsChest, Icons.CoinsChestBig },
	Gems = { Icons.GemsTiny, Icons.GemsSmall, Icons.GemsChest, Icons.GemsChestBig },
	Experience = Icons.Experience,
	Timescale = Icons.Timescale,
	Spin = Icons.Spin,
	Revive = Icons.Revive,
	Elo = 132096928338544
}

local function mapRewardType(p: string, value: number)
	local v2 = v[p]

	if not v2 then
		return
	end

	if not v2 or typeof(v2) ~= "table" then
		return v2
	end

	local v3 = v2[1]

	if typeof(value) ~= "number" then
		return v3
	end

	if value >= 1000 then
		return v2[4]
	end

	if value >= 100 then
		return v2[3]
	end

	return if value >= 10 then v2[2] else v3
end

return function(props)
	local index = props.Index or 1
	local visible = props.Visible ~= false
	local kind = props.Type
	local v2 = props.Value
	local icon2 = nil

	if kind == "Tower" then
		v2 = props.Tower or "Scout"

		local skin = props.Skin or "Default"
		icon2 = createElement("ImageLabel", {
			Image = ItemController:skin(v2, skin).info.Icon,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9)
		})

		if skin ~= "Default" then
			v2 = skin
		end
	elseif kind == "TowerExp" then
		local tower = props.Tower or "Scout"
		local skin = props.Skin or "Default"
		local skin2 = ItemController:skin(tower, skin)

		v2 = props.Value

		icon2 = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.9, 0.9)
			},
			{
				towerNameLabel = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = tower,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 11,
					TextWrapped = true,
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.new(1, 0, 0, 14),
					ZIndex = 2
				}, {
					uIStroke = createElement("UIStroke", {
						Thickness = 0.2,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
					})
				}),
				icon = createElement("ImageLabel", {
					Image = skin2.info.Icon,
					ScaleType = Enum.ScaleType.Fit,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.55),
					Size = UDim2.fromScale(0.8, 0.8)
				})
			}
		)
	elseif kind == "Consumable" then
		v2 = props.Label

		icon2 = createElement("ImageLabel", {
			Image = `rbxassetid://{ItemController:consumable(v2).info.Icon}`,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9)
		})
	elseif kind == "Tag" then
		v2 = props.Label

		icon2 = createElement("ImageLabel", {
			Image = "rbxassetid://6053790285",
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9)
		})
	elseif kind == "Crate" then
		v2 = props.Label

		icon2 = createElement(ItemPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(3.5, 3.5),
			Flat = true,
			PauseAnimation = true,
			IgnoreAnimation = true,
			IgnoreShadow = true,
			CameraOffset = CFrame.new(0, 3.6, 40),
			HidePreviewText = true,
			Preview = { Type = "Crates", Item = v2 }
		})
	elseif kind == "Emote" then
		v2 = props.Label
		icon2 = createElement(ItemPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(3.5, 3.5),
			Flat = true,
			IgnoreShadow = true,
			CameraOffset = CFrame.new(-3, 0, -15),
			HidePreviewText = true,
			Preview = { Type = "Emotes", Item = v2 }
		})
	elseif kind or props.Icon then
		local success, result = pcall(function()
			return HttpService:JSONDecode(v2)
		end)
		local icon

		if success and typeof(result) == "table" then
			v2 = result.Value
			icon = result.Icon
		end

		local v3 = props.Icon

		if not v3 then
			local v4 = v2
			local v5 = v[kind]
			local v6

			if v5 then
				if v5 and typeof(v5) == "table" then
					v6 = v5[1]

					if typeof(v4) == "number" then
						if v4 >= 1000 then
							v6 = v5[4]
						elseif v4 >= 100 then
							v6 = v5[3]
						elseif v4 >= 10 then
							v6 = v5[2]
						end
					end
				else
					v6 = v5
				end
			end

			v3 = v6 or 0
		end

		if typeof(v3) == "number" then
			v3 = `rbxassetid://{v3}`
		end

		icon2 = createElement("ImageLabel", {
			Image = icon or v3,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9)
		})
	end

	local v3 = typeof(v2) == "number"

	local v4, v5 = useSpring(0, 1, 10, true)
	local scale, v6, _, v7 = useSpring(0, 0.6, 15, true)

	local imageTransparency, v8 = useOneShot(0, 1, TweenInfo.new(0.2, Enum.EasingStyle.Sine), nil, true)

	useEffect(function()
		if visible then
			local v9 = true

			task.delay(0.5 + 0.5 * (index - 1), function()
				if not v9 then
					return
				end

				v6(1)
				v7(20)

				task.delay(0.1, function()
					if not v9 then
						return
					end

					v8()
				end)

				if v3 then
					v5(v2)
				end
			end)

			return function()
				v9 = false
			end
		end

		v5(0)
		v6(0)
	end, { visible })

	local v9 = {
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.fromOffset(112, 112),
		LayoutOrder = props.LayoutOrder
	}
	local v10 = {
		particle = createElement("ImageLabel", {
			Image = "rbxassetid://1057939773",
			ImageColor3 = Color3.new(1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			ImageTransparency = imageTransparency,
			Size = imageTransparency:map(function(p)
				return UDim2.fromScale(p * 2, p * 2)
			end)
		}),
		content = 0
	}

	local v11 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.9,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5)
	}
	local v12 = {
		uiScale = createElement("UIScale", { Scale = scale }),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(62, 62, 62) }),
		textLabel = 0,
		icon = 0
	}
	local textLabel

	if v2 then
		local v13 = {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextWrapped = true,
			Text = 0,
			TextColor3 = 0,
			TextSize = 18,
			AnchorPoint = 0,
			BackgroundColor3 = 0,
			BackgroundTransparency = 1,
			Position = 0,
			Size = 0,
			ZIndex = 2
		}
		local text

		if v3 then
			text = v4:map(function(p)
				return (math.round(p))
			end)
		else
			text = v2
		end

		v13.Text = text

		v13.TextColor3 = Color3.fromRGB(255, 255, 255)

		v13.AnchorPoint = Vector2.new(0.5, 1)
		v13.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

		v13.Position = UDim2.new(0.5, 0, 1, -4)
		v13.Size = UDim2.new(0, 110, 1, -4)
		textLabel = createElement("TextLabel", v13, {
			uIStroke1 = createElement("UIStroke", { Thickness = 4 })
		}) or nil
	end

	v12.textLabel = textLabel

	v12.icon = icon2
	v10.content = createElement("Frame", v11, v12)
	return createElement("Frame", v9, v10, props.children)
end