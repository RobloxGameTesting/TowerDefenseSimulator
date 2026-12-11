local Table = require(script.Parent:WaitForChild("Table"))

local PartCache = {}
PartCache.__index = PartCache
PartCache.__type = "PartCache"

local cframe = CFrame.new(0, 1000000000, 0)

local function assertwarn(flag: boolean, p: string) -- 2 equivalent calls inferred from this helper
	if flag == false then
		warn(p)
	end
end

local function MakeFromTemplate(instance, currentCacheParent) -- 2 equivalent calls inferred from this helper
	local clone = instance:Clone()

	clone.CFrame = cframe
	clone.Anchored = true
	clone.Parent = currentCacheParent
	return clone
end

function PartCache:new(value: number?, p)
	local currentCacheParent = p or workspace
	assert(value > 0, "PrecreatedParts can not be negative!")
	assertwarn(value ~= 0, "PrecreatedParts is 0! This may have adverse effects when initially using the cache.") -- inferred equivalent call
	assertwarn( -- inferred equivalent call
		self.Archivable,
		"The template's Archivable property has been set to false, which prevents it from being cloned. It will temporarily be set to true."
	)

	local archivable = self.Archivable
	self.Archivable = true
	local clone = self:Clone()

	self.Archivable = archivable

	local v = {
		Open = {},
		InUse = {},
		CurrentCacheParent = currentCacheParent,
		Template = clone,
		ExpansionSize = 10,
		MaxParts = 5000,
		Dispose = nil,
		GetPart = nil,
		ReturnPart = nil,
		SetCacheParent = nil,
		Expand = nil
	}

	setmetatable(v, PartCache)

	for _ = 1, value or 5 do
		Table.insert(v.Open, MakeFromTemplate(clone, v.CurrentCacheParent)) -- inferred equivalent call
	end

	v.Template.Parent = nil

	return v
end

function PartCache:GetPart()
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetPart",
			"PartCache.new"
		)
	)

	if #self.Open == 0 then
		if #self.Open + #self.InUse >= self.MaxParts then
			warn("Cache at max size! Reusing oldest in-use part...")
			self:ReturnPart(self.InUse[1])
		else
			warn("No parts available in the cache! Creating [" .. self.ExpansionSize .. "] new part instance(s) - this amount can be edited by changing the ExpansionSize property of the PartCache instance... (This cache now contains a grand total of " .. tostring(#self.Open + #self.InUse + self.ExpansionSize) .. " parts.)")

			self:Expand(self.ExpansionSize)
		end
	end

	local part = self.Open[#self.Open]
	Table.remove(self.Open, #self.Open)
	Table.insert(self.InUse, part)
	return part
end

function PartCache:ReturnPart(instance)
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"ReturnPart",
			"PartCache.new"
		)
	)

	local v = Table.find(self.InUse, instance)

	if not v then
		error("Attempted to return part \"" .. instance.Name .. "\" (" .. instance:GetFullName() .. ") to the cache, but it's not in-use! Did you call this on the wrong part?")

		return
	end

	self.InUse[v] = self.InUse[#self.InUse]
	Table.remove(self.InUse, #self.InUse)
	Table.insert(self.Open, instance)
	instance.CFrame = cframe
	instance.Anchored = true
end

function PartCache:SetCacheParent(instance)
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetCacheParent",
			"PartCache.new"
		)
	)

	assert(
		instance:IsDescendantOf(workspace) or instance == workspace,
		"Cache parent is not a descendant of Workspace! Parts should be kept where they will remain in the visible world."
	)

	self.CurrentCacheParent = instance

	for i = 1, #self.Open do
		self.Open[i].Parent = instance
	end

	for i = 1, #self.InUse do
		self.InUse[i].Parent = instance
	end
end

function PartCache:Expand(p: number?)
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Expand",
			"PartCache.new"
		)
	)

	if p == nil then
		p = self.ExpansionSize
	end

	for _ = 1, math.min(p, self.MaxParts - (#self.Open + #self.InUse)) do
		Table.insert(self.Open, MakeFromTemplate(self.Template, self.CurrentCacheParent)) -- inferred equivalent call
	end
end

function PartCache:Dispose()
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Dispose",
			"PartCache.new"
		)
	)

	for i = 1, #self.Open do
		self.Open[i]:Destroy()
	end

	for i = 1, #self.InUse do
		self.InUse[i]:Destroy()
	end

	self.Template:Destroy()
	self.Open = {}
	self.InUse = {}
	self.CurrentCacheParent = nil

	self.GetPart = nil
	self.ReturnPart = nil
	self.SetCacheParent = nil
	self.Expand = nil
	self.Dispose = nil
end

return PartCache