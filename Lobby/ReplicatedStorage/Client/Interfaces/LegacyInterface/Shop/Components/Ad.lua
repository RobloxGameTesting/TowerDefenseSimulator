local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Elements = require(script.Parent.Elements)
local Fusion = require(Shared.UI.Fusion)
local value = Fusion.Value
local New = Fusion.New
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
local Spring = Fusion.Spring
local Computed = Fusion.Computed
local Children = Fusion.Children

local Ads = Elements.Ads

return function(props)
	local v = value(false)
	local visible = value(false)

	local adType = props.AdType or "Ad1"
	local clone = Ads[adType]:Clone()

	local description = clone:FindFirstChild("Description")
	local frame = clone:FindFirstChild("Frame")

	local title = clone.Title
	local imageLabel = title:FindFirstChild("ImageLabel")
	local udim = props.IsLarge and UDim2.new(0.5, -8, 0, 180) or clone.Size

	local new = New("Frame")
	local v2 = {
		["BackgroundTransparency"] = nil,
		BackgroundTransparency = 1,
		Background = props.Background,
		Position = clone.Position,
		Size = udim
	}

	local hydrate = Hydrate(clone)
	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		[OnEvent("MouseEnter")] = function()
			visible:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			visible:set(false)
		end
	}

	local v4 = New("UIScale")({
		Scale = Spring(Computed(function(): number
			if v:get() then
				return 0.95
			end

			return if visible:get() then 1.1 else 1
		end), 50, 0.8)
	})
	local v5

	if description then
		v5 = Hydrate(description)({ Text = props.Description }) or nil
	end

	local v6

	if frame then
		v6 = Hydrate(frame)({ [Children] = props[Children] }) or nil
	end

	local hydrate2 = Hydrate(title)

	local v7 = Hydrate(title.TextLabel)({ Text = props.Title })
	local v8

	if imageLabel then
		v8 = Hydrate(title.ImageLabel)({ Image = props.Icon }) or nil
	end

	v3[Children] = {
		v4,
		v5,
		v6,
		hydrate2({
			[Children] = { v7, v8 }
		}),
		Hydrate(clone.Glow)({ Visible = visible }),
		Hydrate(clone.DropShadow)({
			Visible = Computed(function(): boolean
				return not visible:get()
			end)
		}),
		Hydrate(clone.ImageLabel)({ Image = props.Background }),
		Hydrate(clone.Detector)({
			[OnEvent("Activated")] = props.Clicked,
			[OnEvent("MouseButton1Down")] = function()
				v:set(true)
			end,
			[OnEvent("MouseButton1Up")] = function()
				v:set(false)

				if props.Clicked then
					props.Clicked()
				end
			end
		})
	}
	v2[Children] = { hydrate(v3) }
	return new(v2)
end