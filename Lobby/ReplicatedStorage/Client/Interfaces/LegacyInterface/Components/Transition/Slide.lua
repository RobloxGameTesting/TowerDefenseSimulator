local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

ReplicatedStorage:WaitForChild("Shared")
local Packages = ReplicatedStorage:WaitForChild("Packages")

local Fusion = require(Packages.Fusion)
local SpringScheduler = require(Packages.Fusion.Animation.SpringScheduler)
local value = Fusion.Value
local Observer = Fusion.Observer
local Spring = Fusion.Spring

local Fade = require(script.Parent.Fade)
local Stagger = require(script.Parent.Utils.Stagger)

local v = {
	Offset = 40,
	Duration = 0.2,
	FadeDuration = 0.2,
	Staggered = true,
	UseCenter = false,
	Direction = "Right",
	Tween = { Type = "Spring", Speed = 15, Damping = 0.4 }
}

local v2 = {}
local v3 = {}

local function addUDim(udim: UDim2, udim2: UDim2) -- 1 equivalent call inferred from this helper
	return UDim2.new(
		udim.X.Scale + udim2.X.Scale,
		udim.X.Offset + udim2.X.Offset,
		udim.Y.Scale + udim2.Y.Scale,
		udim.Y.Offset + udim2.Y.Offset
	)
end

local function getActiveSpring(p, p2: string)
	for k, v4 in pairs(v2) do
		if v4.Instance == p and v4.Property == p2 then
			return k, v4
		end
	end
end

local function getActiveTween(p, p2: string) -- 1 equivalent call inferred from this helper
	for activeTween, v4 in pairs(v3) do
		if v4.Instance == p and v4.Property == p2 then
			return activeTween
		end
	end
end

local function getSpringVelocity(spring) -- 1 equivalent call inferred from this helper
	local total = 0

	for _, springVelocity in ipairs(spring._springVelocities) do
		total += springVelocity
	end

	return (math.abs(total))
end

local function cancelLastAnimation(p, p2: string) -- 1 equivalent call inferred from this helper
	local v4 = nil
	local v5 = nil

	for k, v6 in pairs(v2) do
		if v6.Instance == p and v6.Property == p2 then
			v4, v5 = k, v6 -- parallel
			break
		end
	end

	local activeTween = getActiveTween(p, p2) -- inferred equivalent call

	if v4 then
		v5.Disconnect()
		v2[v4] = nil
	end

	if activeTween then
		v3[activeTween] = nil
		activeTween:Cancel()
	end
end

local function useSpring(instance, property: string, p, p2, speed: number, damping: number)
	local v4 = value(p)
	local spring = Spring(v4, speed, damping)

	local fn
	local v5 = Observer(spring):onChange(function()
		local v5 = spring:get(false)

		if getSpringVelocity(spring) < 0.001 and fn then -- inferred equivalent call
			fn()
		end

		instance[property] = v5
	end)

	fn = function()
		SpringScheduler.remove(spring)
		v2[spring] = nil
		v5()
	end

	v2[spring] = {
		Instance = instance,
		Property = property,
		Disconnect = fn,
		Callback = function()
			instance[property] = spring.p
		end
	}

	v4:set(p2)
end

local function useTween(instance, property: string, p, duration: number, data)
	local tween = TweenService:Create(instance, TweenInfo.new(duration, data.EasingStyle, data.EasingDirection), {
		[property] = p
	})

	v3[tween] = { Instance = instance, Property = property }

	tween.Completed:Connect(function()
		v3[tween] = nil
	end)

	tween:Play()
end

local function useAnimation(instance, property: string, p, p2, duration: number, tween)
	cancelLastAnimation(instance, property) -- inferred equivalent call

	if p == p2 then
		return
	end

	if tween.Type == "Spring" then
		useSpring(instance, property, p, p2, tween.Speed, tween.Damping)
	else
		useTween(instance, property, p2, duration, tween)
	end
end

return function(p, instance, p2)
	local v4 = p2 or v
	local duration = v4.Duration or v.Duration
	local fadeDuration = v4.FadeDuration or duration
	local staggered = v4.Staggered or v.Staggered
	local direction = v4.Direction or v.Direction
	local offset = v4.Offset or v.Offset
	local tween = v4.Tween or v.Tween

	local v5 = Stagger.GetDirection(direction) * offset
	local udim = UDim2.fromOffset(v5.X, v5.Y)

	local guiObjects = {}

	if p2.UseWorkaround == true then
		for _, guiObject in ipairs(instance:GetChildren()) do
			if not guiObject:IsA("GuiObject") then
				continue
			end

			local children = guiObject:GetChildren()
			local guiObject2 = children[1]

			if #children == 1 and guiObject2 and guiObject2:IsA("GuiObject") then
				table.insert(guiObjects, guiObject2)
			end
		end
	else
		for _, guiObject in ipairs(instance:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				table.insert(guiObjects, guiObject)
			end
		end
	end

	local function fn(instance2, p3, p4)
		useAnimation(instance2, "Position", p3, p4, duration, tween)

		if fadeDuration > 0 then
			Fade(p, instance2, { Duration = fadeDuration }, true)
		end
	end

	for _, v6 in ipairs(guiObjects) do
		local v7 = v6:GetAttribute("BasePosition")

		if not v7 then
			v7 = v6.Position
			v6:SetAttribute("BasePosition", v7)
		end

		local v8 = addUDim(v7, udim) -- inferred equivalent call
		local percent = Stagger.GetPercent(v6, direction, tween.UseCenter)
		local position = if p then v8 else v7

		if p then
			v8 = v7
		end

		v6.Position = position

		if staggered then
			local v9 = position
			local v10 = v8
			task.delay((1 - percent) * duration, function()
				fn(v6, v9, v10)
			end)
		else
			fn(v6, position, v8)
		end
	end
end