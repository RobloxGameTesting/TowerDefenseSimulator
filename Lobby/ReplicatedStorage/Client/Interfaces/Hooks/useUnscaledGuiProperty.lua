local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)

local function nearlyEqualNumber(p: number, p2: number, p3: number): boolean -- 4 equivalent calls inferred from this helper
	return math.abs(p - p2) <= p3
end

local function nearlyEqualUDim(udim: UDim, udim2: UDim, p: number) -- 3 equivalent calls inferred from this helper
	return udim.Scale == udim2.Scale and nearlyEqualNumber(udim.Offset, udim2.Offset, p) -- inferred equivalent call
end

local function nearlyEqualValue(p, p2, p3: number)
	if p == p2 then
		return true
	end

	if p == nil or p2 == nil then
		return false
	end

	local typeName = typeof(p)

	if typeName ~= typeof(p2) then
		return false
	end

	if typeName == "number" then
		return nearlyEqualNumber(p, p2, p3) -- inferred equivalent call
	elseif typeName == "Vector2" then
		return nearlyEqualNumber(p.X, p2.X, p3) and nearlyEqualNumber(p.Y, p2.Y, p3) -- inferred equivalent call
	end

	if typeName == "UDim" then
		return nearlyEqualUDim(p, p2, p3) -- inferred equivalent call
	end

	return typeName == "UDim2" and nearlyEqualUDim(p.X, p2.X, p3) and nearlyEqualUDim(p.Y, p2.Y, p3) -- inferred equivalent call
end

local function canOwnUIScale(instance) -- 1 equivalent call inferred from this helper
	return instance:IsA("GuiObject") or instance:IsA("LayerCollector")
end

local function getGuiPivot(guiObject) -- 1 equivalent call inferred from this helper
	if not guiObject:IsA("GuiObject") then
		return Vector2.zero
	end

	local absoluteSize = guiObject.AbsoluteSize
	local anchorPoint = guiObject.AnchorPoint

	return guiObject.AbsolutePosition + Vector2.new(absoluteSize.X * anchorPoint.X, absoluteSize.Y * anchorPoint.Y)
end

local function getOwnUIScale(instance)
	local ownUIScale = 1

	for _, uiScale in instance:GetChildren() do
		if uiScale:IsA("UIScale") then
			ownUIScale *= uiScale.Scale
		end
	end

	return ownUIScale
end

local function getScaleOwners(current)
	local result = {}
	local v = 1
	local flag = false

	while current do
		if canOwnUIScale(current) then -- inferred equivalent call
			flag = true

			local ownUIScale = getOwnUIScale(current)
			v *= ownUIScale

			if ownUIScale ~= 1 then
				table.insert(result, { instance = current, scale = ownUIScale })
			end
		elseif flag then
			break
		end

		current = current.Parent
	end

	return result, v
end

local function unscaleAbsolutePosition(value: Vector2, items)
	for _, item in items do
		local scale = item.scale

		if scale == 0 then
			continue
		end

		local guiPivot = getGuiPivot(item.instance) -- inferred equivalent call
		value = guiPivot + (value - guiPivot) / scale
	end

	return value
end

local function unscaleValue(propertyName: string, value, p: number, scaleOwners)
	if propertyName == "AbsolutePosition" and typeof(value) == "Vector2" then
		return unscaleAbsolutePosition(value, scaleOwners)
	end

	if p == 0 then
		return value
	end

	if not (typeof(value) ~= "number" and typeof(value) ~= "Vector2") then
		return value / p
	end

	if typeof(value) == "UDim" then
		return UDim.new(value.Scale, value.Offset / p)
	end

	if typeof(value) == "UDim2" then
		return UDim2.new(value.X.Scale, value.X.Offset / p, value.Y.Scale, value.Y.Offset / p)
	end

	return value
end

local function useUnscaledGuiProperty(p, propertyName: string, options, flag: boolean?)
	local state, setState

	if flag then
		state, setState = React.useBinding(nil)
	else
		state, setState = React.useState(nil)
	end

	React.useLayoutEffect(function()
		debug.profilebegin("useUnscaledGuiProperty - LayoutEffect")
		local v = Maid.new()
		local v2 = true
		local v3 = nil

		local function update()
			debug.profilebegin("useUnscaledGuiProperty - Update")

			if not v2 then
				debug.profileend()
				return
			end

			local current = p.current

			if current then
				local v4 = current[propertyName]

				if nearlyEqualValue(v3, v4, 0.001) then
					debug.profileend()
					return
				end

				v3 = v4

				local scaleOwners, v5 = getScaleOwners(current)
				setState(unscaleValue(propertyName, v4, v5, scaleOwners))
				debug.profileend()
			else
				v3 = nil
				setState(nil)
				debug.profileend()
			end
		end

		local current = p.current

		if current then
			v:Mark(current:GetPropertyChangedSignal(propertyName):Connect(update))
			v:Mark(current.AncestryChanged:Connect(update))
		end

		update()

		debug.profileend()

		return function()
			v2 = false
			v:Sweep()
		end
	end, { p, propertyName, unpack(options or {}) })

	return state
end

return useUnscaledGuiProperty