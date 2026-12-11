local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef
local useEffect = React.useEffect

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Enemies = Assets:WaitForChild("Enemies")
local NewEnemies = Assets:WaitForChild("NewEnemies")
local random = Random.new()

local function getFitDistance(clone, current, current2) -- 1 equivalent call inferred from this helper
	local size = clone.PrimaryPart.Size
	local absoluteSize = current2.AbsoluteSize

	local v = math.min(1, absoluteSize.X / absoluteSize.Y)
	local v2 = math.atan(math.tan((math.rad(current.FieldOfView / 2))) * v)

	return size.Magnitude / 2 / math.sin(v2)
end

local function getBoundingBox(folder)
	local abs = math.abs

	local v = {
		11414179948,
		11414179991,
		11414180029,
		11414180002,
		10241770171,
		5748630830,
		215680403,
		4013414160
	}
	local v2 = 1e999
	local v3 = 1e999
	local v4 = 1e999
	local v5 = -1e999
	local v6 = -1e999
	local v7 = -1e999

	for _, part in pairs(folder:GetDescendants()) do
		if not (part:IsA("BasePart") and part.Transparency < 1) then
			continue
		end

		if part:IsA("MeshPart") then
			local match = part.MeshId:match("%d+$")

			if match and table.find(v, (tonumber(match))) then
				continue
			end
		end

		local cframe = part.CFrame
		local size = part.Size
		local x = size.X
		local y = size.Y
		local z = size.Z

		local components, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18 = cframe:components()

		local v19 = 0.5 * (abs(v10) * x + abs(v11) * y + abs(v12) * z)
		local v20 = 0.5 * (abs(v13) * x + abs(v14) * y + abs(v15) * z)
		local v21 = 0.5 * (abs(v16) * x + abs(v17) * y + abs(v18) * z)

		if components - v19 < v2 then
			v2 = components - v19
		end

		if v8 - v20 < v3 then
			v3 = v8 - v20
		end

		if v9 - v21 < v4 then
			v4 = v9 - v21
		end

		if v5 < components + v19 then
			v5 = components + v19
		end

		if v6 < v8 + v20 then
			v6 = v8 + v20
		end

		if v7 < v9 + v21 then
			v7 = v9 + v21
		end
	end

	local region = Region3.new(Vector3.new(v2, v3, v4), (Vector3.new(v5, v6, v7)))
	return region.CFrame, region.Size
end

local function createHitbox(clone) -- 1 equivalent call inferred from this helper
	local boundingBox, size = getBoundingBox(clone)

	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Anchored = true
	hitbox.CanCollide = false
	hitbox.Transparency = 1
	hitbox.CFrame = boundingBox
	hitbox.Size = size
	hitbox.Parent = clone

	clone.PrimaryPart = hitbox
	clone.WorldPivot = boundingBox

	return hitbox
end

local function EnemyPreview(props)
	local name = props.Name or "Wox"
	local damageColor = props.DamageColor or Color3.new(1, 1, 1)
	local visibility = props.Visibility or 1

	local ref = useRef(nil)
	local v = useRef(nil)

	useEffect(function()
		local v2 = (GameState.NewGameModes and NewEnemies or Enemies):FindFirstChild(name)
			or Enemies:FindFirstChild(name)

		assert(v2, "Enemy model not found: " .. name)

		local clone = v2:FindFirstChild("NewModel") and v2.NewModel:Clone() or v2.Model:Clone()
		local weapon = clone:FindFirstChild("Weapon")

		if weapon then
			weapon:Destroy()
		end

		if props.phase and props.phase == 2 then
			local model2 = clone:FindFirstChild("model2")

			if model2 then
				for _, part in clone:GetDescendants() do
					if part:IsA("BasePart") then
						part.Transparency = 1
					end
				end

				for _, part in model2:GetDescendants() do
					if part:IsA("BasePart") then
						part.Transparency = 0
					end
				end
			end
		end

		local hitbox = createHitbox(clone) -- inferred equivalent call
		clone:PivotTo(CFrame.Angles(-0.08726646259971647, 0.3490658503988659, 0))
		clone.Parent = ref.current

		local size = hitbox.Size
		local fitDistance = getFitDistance(clone, v.current, ref.current) -- inferred equivalent call

		v.current.CFrame = CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(0, size.Y * 0.42, (fitDistance - size.Z) * 0.3)

		return function()
			clone:Destroy()
		end
	end, { name })

	local element = createElement("ViewportFrame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		ImageTransparency = visibility:map(function(p)
			return 1 - p
		end),
		Position = UDim2.new(0, 25, 1, 0),
		Size = UDim2.fromOffset(80, 80),
		CurrentCamera = v,
		ref = ref
	}, {
		camera = createElement("Camera", { CFrame = CFrame.new(), FieldOfView = 10, ref = v })
	})

	local element2 = createElement("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = damageColor,
		BackgroundTransparency = visibility:map(function(p)
			return 1 - p
		end),
		BorderSizePixel = 0,
		Position = UDim2.new(0, -15, 1, 0),
		Size = UDim2.new(0, 220, 1, -2),
		ZIndex = 0
	}, {
		uIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		})
	})

	return React.createElement(React.Fragment, {}, { preview = element, gradient = element2 })
end

local function EnemyHealth(props)
	local healthPercent = props.HealthPercent or 1
	local shieldPercent = props.ShieldPercent or 0
	local visibility = props.Visibility or 1

	local shield = math.round(props.Shield or 0)
	local maxHealth = math.round(props.MaxHealth or 100)
	local health = math.round(props.Health or maxHealth)

	local damageColor = props.DamageColor or Color3.new(1, 1, 1)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = visibility:map(function(p)
			return 1 - p
		end),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.new(1, -88, 0, 24),
		ZIndex = 2
	}, {
		healthBar = createElement("ImageLabel", {
			Image = "rbxassetid://300134974",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = visibility:map(function(p)
				return 1 - 0.2 * p
			end),
			ScaleType = Enum.ScaleType.Tile,
			SliceCenter = Rect.new(0, 256, 0, 256),
			TileSize = UDim2.fromOffset(90, 90),
			BackgroundColor3 = Color3.fromRGB(170, 85, 255),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		}, {
			uIGradient = createElement("UIGradient", {
				Offset = healthPercent:map(function(value)
					return Vector2.new(math.clamp(value, 0, 1) - 0.5, 0)
				end),
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				}),
				Transparency = visibility:map(function(p)
					return NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1 - p),
						NumberSequenceKeypoint.new(0.5, 1 - p),
						NumberSequenceKeypoint.new(0.505, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				end)
			})
		}),
		shieldBar = createElement("ImageLabel", {
			Image = "rbxassetid://300134974",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = visibility:map(function(p)
				return 1 - 0.2 * p
			end),
			ScaleType = Enum.ScaleType.Tile,
			SliceCenter = Rect.new(0, 256, 0, 256),
			TileSize = UDim2.fromOffset(90, 90),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			Visible = shieldPercent:map(function(p): boolean
				return p > 0
			end),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}, {
			uIGradient = createElement("UIGradient", {
				Offset = shieldPercent:map(function(value)
					return Vector2.new(0.5 - math.clamp(value, 0, 1), 0)
				end),
				Rotation = 180,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 0))
				}),
				Transparency = visibility:map(function(p)
					return NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1 - p),
						NumberSequenceKeypoint.new(0.5, 1 - p),
						NumberSequenceKeypoint.new(0.505, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				end)
			})
		}),
		uIStroke = createElement("UIStroke", {
			Color = damageColor,
			Transparency = visibility:map(function(p)
				return 1 - p
			end),
			Thickness = 2
		}),
		uIGradient1 = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(113, 113, 113)),
				ColorSequenceKeypoint.new(0.451, Color3.fromRGB(52, 52, 52)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(29, 29, 29))
			}),
			Transparency = visibility:map(function(p)
				return NumberSequence.new(1 - p)
			end),
			Rotation = 90
		}),
		shape = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(71, 71, 71),
			BackgroundTransparency = visibility:map(function(p)
				return 1 - p
			end),
			Position = UDim2.fromScale(0, 0.5),
			Rotation = 45,
			Size = UDim2.fromOffset(32, 32),
			ZIndex = 4
		}, {
			uICorner = createElement("UICorner"),
			uIStroke1 = createElement("UIStroke", {
				Transparency = visibility:map(function(p)
					return 1 - p
				end),
				Color = Color3.fromRGB(255, 255, 255)
			})
		}),
		icon = createElement("ImageLabel", {
			Image = "rbxassetid://9666309147",
			ImageTransparency = visibility:map(function(p)
				return 1 - p
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = damageColor,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 5
		}),
		shadow = createElement("ImageLabel", {
			Image = "rbxassetid://405124116",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = visibility:map(function(p)
				return 1 - 0.4 * p
			end),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(12, 12, 115, 115),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = damageColor,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 28, 1, 28),
			ZIndex = -1
		}),
		name = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Name or "",
			Visible = props.Name ~= nil,
			TextTransparency = visibility:map(function(p)
				return 1 - p
			end),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -38, 1, 0),
			Position = UDim2.fromOffset(30, 0),
			ZIndex = 3
		}, {
			uIStroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = visibility:map(function(p)
					return 1 - p
				end)
			})
		}),
		health = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			TextTransparency = visibility:map(function(p)
				return 1 - p
			end),
			Text = string.format("%s / %s HP", Comma(health + shield), Comma(maxHealth)),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -8, 1, 0),
			ZIndex = 3
		}, {
			uIStroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = visibility:map(function(p)
					return 1 - p
				end)
			})
		})
	})
end

return function(props)
	local name = props.Name or "Wox"
	local displayName = props.DisplayName or name
	local compact = props.Compact == true

	local shield = props.Shield or 0
	local health = props.Health or 80
	local maxHealth = math.max(props.MaxHealth or 100, health)

	local v = shield > 0 and 1 or health / maxHealth
	local v2 = math.clamp(shield / maxHealth, 0, 1)

	local visible = props.Visible ~= false

	local visibility, v3 = useSpring(0, 1, 20, true)
	local healthPercent, v4 = useSpring(v, 1, 20, true)
	local shieldPercent, v5 = useSpring(v2, 1, 20, true)

	local v6, _, v7 = useSpring(0, 1, 20, true)
	local v8, _, _, v9 = useSpring(Vector2.zero, 0.2, 60, true)
	local v10 = 0.1 * (visible and 1 or 0)
	local mapped = v6:map(function(p)
		return Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(255, 255, 255), 1 - p * 0.7)
	end)

	useEffect(function()
		if healthPercent:getValue() - v > 0.15 and maxHealth >= 100 then
			local unit = random:NextUnitVector().Unit
			v9(Vector2.new(unit.X < 0 and 1 or -1, unit.Y < 0 and 1 or -1) * 50)
			v7(1)
		end

		v4(v)
		v5(v2)
	end, { health, shield })

	useEffect(function()
		v3(visible and 1 or 0)
	end, { visible })
	local preview

	if not compact then
		preview = createElement(EnemyPreview, {
			Name = name,
			Visibility = visibility,
			DamageColor = mapped,
			phase = props.phase
		})
	end

	local v11 = {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(768, 64),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Visible = visibility:map(function(p): boolean
			return p > 0.01
		end)
	}

	local v12 = {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = compact and 24 or 12
		}),
		uiScale = createElement("UIScale", {
			Scale = useScale(1.2) * (props.scale or 1)
		}),
		container = 0
	}

	local v13 = {
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = React.joinBindings({ visibility, v8 }):map(function(list)
			local v13, v14 = unpack(list)
			return UDim2.fromScale(0.5 + v14.X * v10, 1 - v13 * 0.5 + v14.Y * v10)
		end)
	}

	local v14 = {
		name = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = displayName,
			TextColor3 = mapped,
			TextTransparency = visibility:map(function(p)
				return 1 - p
			end),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			Visible = not compact,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.new(1, 0, 0, 16),
			Size = UDim2.new(1, -72, 1, -40),
			ZIndex = 2
		}, {
			uIStroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = visibility:map(function(p)
					return 1 - 0.5 * p
				end)
			})
		}),
		bars = 0,
		preview = 0
	}

	if not compact then
		displayName = nil
	end

	v14.bars = createElement(EnemyHealth, {
		Name = displayName,
		Health = math.max(0, health),
		Shield = shield,
		MaxHealth = maxHealth,
		HealthPercent = healthPercent,
		ShieldPercent = shieldPercent,
		Visibility = visibility,
		DamageColor = mapped
	})

	v14.preview = preview
	v12.container = createElement("Frame", v13, v14)
	return createElement("Frame", v11, v12)
end