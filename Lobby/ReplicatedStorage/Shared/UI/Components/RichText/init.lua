local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TextService = game:GetService("TextService")

local Container = require(script:WaitForChild("Container"))
local Create = require(ReplicatedStorage:WaitForChild("Shared").Modules.Standalone.Create)
local Effects = require(script:WaitForChild("Effects"))
local Parser = require(script:WaitForChild("Parser"))
local Particles = require(script:WaitForChild("Particles"))

local class = {}
class.__index = class

local function getGraphemes(value: string)
	local graphemes = {}

	for k, v in utf8.graphemes(value) do
		table.insert(graphemes, (value:sub(k, v)))
	end

	return graphemes
end

function class.new(...)
	local self = setmetatable({}, class)
	self:init(...)

	return self
end

function class:init(data)
	self._enabled = data.enabled or true
	self._rendered = false

	self._particles = nil
	self._centered = data.centered ~= false
	self._topAligned = data.topAligned == true
	self._use2DParticles = data.use2DParticles ~= false
	self._particleScale = data.particleScale or 1
	self._animate = data.animate ~= false
	self._text = data.text or ""
	self._textScale = data.textScale or 1
	self._textSettings = data.textSettings or {}
	self._adornee = data.adornee or nil
	self._onSize = data.onSize or nil
	self._maxSize = Container(0)
	self._maxGraphemes = data.MaxVisibleGraphemes or -1

	self._renderables = {}
	self._appliedEffects = {}

	self._container = Create("Frame", {
		Name = "RichText",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = self._centered and UDim2.fromScale(0.5, 0) or UDim2.fromOffset(0, 0),
		AnchorPoint = self._centered and Vector2.new(0.5, 0) or Vector2.zero,
		Parent = data.Parent
	})

	self:_render()
end

function class:ClearParticles()
	if self._particles then
		self._particles:Clear()
	end
end

function class:_render()
	local effects = self:_clear()
	local effects2 = Parser.parseEffects(self._text)
	local font = self._textSettings.Font or "GothamBold"
	local count = 0
	local v = nil
	local particle = nil

	for _, effect in ipairs(effects2) do
		local v2 = { effect.word }
		local container = Container(self._container)
		local container2 = Container("Word")
		local render = {}

		for k, effect2 in pairs(effect.effects) do
			local effect3 = Effects[k]

			if effect3 then
				local object = setmetatable({
					props = effect2,
					type = container2,
					labels = Container(render),
					adornee = self._adornee,
					maxSize = self._maxSize,
					container = container,
					root = self._container
				}, { __index = effect3 })

				local v3 = object.Ignore2DParticles and not self._adornee

				if object.Particle and not v3 then
					particle = object.Particle
					v = Container(render)
				end

				if container2:Get() ~= "Letter" and object.DesiredType == "Letter" then
					local create = Create("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Position = UDim2.fromScale(0, 0.5),
						AnchorPoint = Vector2.new(0, 0.5),
						Parent = self._container
					})

					if object.Particle then
						v = Container({ create })
					end

					container2:Set("Letter")
					container:Set(create)
				end

				effect.effects[k] = object
				self._appliedEffects[object] = true
			else
				warn("WARNING: RichText Effect " .. k .. " does not exist!")
			end
		end

		if container2:Get() == "Letter" then
			v2 = getGraphemes(effect.word)
		end

		for _, text in ipairs(v2) do
			count += 1

			local create = Create("TextLabel", {
				Name = count,
				Text = text,
				Font = font,
				RichText = false,
				TextScaled = false,
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = self._textSettings.TextColor3 or Color3.new(0, 0, 0),
				TextTransparency = self._textSettings.TextTransparency or 0,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = container:Get(),
				ZIndex = 999
			})

			create:SetAttribute("BaseText", text)

			table.insert(render, create)
		end

		effect.render = render
		table.insert(effects, effect)
	end

	local v2

	if v then
		v2 = v:Get()[1]
	else
		v2 = self._container
	end

	if particle then
		local v3 = self._adornee

		if not v3 and self._use2DParticles then
			v3 = v2
		end

		if v3 then
			self._particles = Particles(v3, particle, self._animate, self._particleScale)
		end
	end

	self:_updateRenderPosition()
	self._rendered = true

	self:Step(0)
end

function class:_clear()
	local renderables = self._renderables

	if self._particles then
		self._particles:Destroy()
		self._particles = nil
	end

	for _, renderable in ipairs(renderables) do
		if not renderable.render then
			continue
		end

		for _, v in ipairs(renderable.render) do
			v:Destroy()
		end

		table.clear(renderable.render)
	end

	for k in self._appliedEffects do
		if k.cleanUp then
			k:cleanUp()
		end
	end

	table.clear(self._appliedEffects)
	table.clear(renderables)

	return renderables
end

function class:_updateRenderPosition()
	local centered = self._centered
	local absoluteSize = self._container.AbsoluteSize
	local fontSize = self._textSettings.FontSize or absoluteSize.Y * self._textScale

	local maxGraphemes = self._maxGraphemes
	local v = maxGraphemes > -1
	local v2 = math.clamp(fontSize, 4, 100)
	local total = 0
	local v3 = {}
	local v4 = 0
	local parentSet = {}

	for _, renderable in ipairs(self._renderables) do
		for _, label in ipairs(renderable.render or {}) do
			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			getTextBoundsParams.Text = label.Text
			getTextBoundsParams.Font = label.FontFace
			getTextBoundsParams.Size = v2
			getTextBoundsParams.Width = absoluteSize.X

			local success, result = pcall(function()
				return TextService:GetTextBoundsAsync(getTextBoundsParams)
			end)

			if not success then
				continue
			end

			table.insert(v3, { label = label, size = result, position = total })

			total += result.X + 0
			getTextBoundsParams:Destroy()
		end
	end

	for _, v5 in ipairs(v3) do
		local label = v5.label
		local v6 = v5.position
		local size = v5.size

		local v7 = v4 + #getGraphemes(label.Text)

		label.TextSize = v2
		label.Size = UDim2.fromOffset(size.X, size.Y)
		label.AnchorPoint = Vector2.new(0, self._topAligned and 0 or 0.5)

		v6 = centered and v6 - total / 2 or v6
		label.Position = UDim2.new(centered and 0.5 or 0, v6, self._topAligned and 0 or 0.5, 0)

		if label.Parent ~= self._container then
			local parent = label.Parent

			if not parent then
				v4 = v7
				continue
			end

			if not parentSet[parent] then
				parentSet[parent] = true
				parent.Position = label.Position
			end

			local v8 = label.Position - parent.Position
			parent.Size = UDim2.new(0, v8.X.Offset + size.X, 1, 0)
			label.Position = UDim2.new(0, v8.X.Offset, self._topAligned and 0 or 0.5, 0)
			label.AnchorPoint = Vector2.new(0, self._topAligned and 0 or 0.5)
		end

		if v then
			if v7 < maxGraphemes then
				label.MaxVisibleGraphemes = -1
			elseif v4 < maxGraphemes then
				label.MaxVisibleGraphemes = maxGraphemes - v4
			else
				label.MaxVisibleGraphemes = 0
			end
		else
			label.MaxVisibleGraphemes = -1
		end

		label:SetAttribute("BaseSize", label.Size)
		label:SetAttribute("BaseTextSize", label.TextSize)
		label:SetAttribute("BasePosition", label.Position)
		v4 = v7
	end

	self._maxSize:Set(total)

	if self._onSize then
		self._onSize(total, absoluteSize.Y)
	end
end

function class:Destroy()
	self:_clear()
	self._container:Destroy()

	if self._particles then
		self._particles:Destroy()
		self._particles = nil
	end

	table.clear(self)
	setmetatable(self, nil)
end

function class:SetText(text)
	self._text = text
	self:_render()
	return self
end

function class:SetMaxVisibleGraphemes(p: number)
	self._maxGraphemes = math.max(-1, p)
	self:_updateRenderPosition()
	return self
end

function class:SetTextScale(textScale)
	self._textScale = textScale
	self:_render()
	return self
end

function class:SetEnabled(flag: boolean)
	if self._enabled == flag then
		return
	end

	local container = self._container
	local particles = self._particles
	local billboard = self._billboard

	if container then
		container.Visible = flag
	end

	if billboard then
		billboard.Enabled = flag
	end

	if particles then
		if flag then
			particles:Enable()
		else
			particles:Disable()
		end
	end

	self._enabled = flag
end

function class:Step(p: number)
	if not (self._enabled and self._rendered) then
		return nil
	end

	for _, renderable in pairs(self._renderables) do
		local effects = renderable.effects

		if not (effects and next(effects)) then
			continue
		end

		for k, effect in pairs(effects) do
			if effect.render then
				if effect:render(p) == true or not self._animate then
					effects[k] = nil
				end
			else
				effects[k] = nil
			end
		end
	end

	if self._particles then
		self._particles:Update(p)
	end

	if self._lastSize == self._container.AbsoluteSize then
		return
	end

	self:_updateRenderPosition()
	self._lastSize = self._container.AbsoluteSize

	return self:Step(0)
end

return function(...)
	return class.new(...)
end