local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LinearValue = require(ReplicatedStorage.Client.Interfaces.Hooks.Utility.LinearValue)

local AttributeSerializer = {}
local v = {}

local v2 = {}
v2._guids = {}

v._identifiers = {
	"UDim2",
	"UDim",
	"Vector2",
	"Vector3",
	"Color3",
	"ColorSequenceKeypoint",
	"NumberSequenceKeypoint",
	"NumberRange",
	"PhysicalProperties",
	"BrickColor",
	"CFrame"
}

v._types = {
	["UDim2"] = UDim2.new,
	UDim = UDim.new,
	Vector2 = Vector2.new,
	Vector3 = Vector3.new,
	Color3 = Color3.new,
	ColorSequenceKeypoint = ColorSequenceKeypoint.new,
	NumberSequenceKeypoint = NumberSequenceKeypoint.new,
	NumberRange = NumberRange.new,
	PhysicalProperties = PhysicalProperties.new,
	BrickColor = BrickColor.new,
	CFrame = CFrame.new
}

function v2.CreateRef(instance)
	if v2._guids[instance] then
		return v2._guids[instance]
	end

	if RunService:IsClient() then
		return nil
	end

	local formatted = `{HttpService:GenerateGUID(false)}`
	v2._guids[instance] = formatted

	instance:AddTag(formatted)
	instance.Destroying:Connect(function()
		v2._guids[instance] = nil
	end)

	return formatted
end

function v2.ResolveRef(tag: string, flag: boolean?)
	local ref = CollectionService:GetTagged(tag)[1]

	if not ref and flag ~= false then
		local thread = nil
		thread = task.delay(10, function()
			warn(`Potential infinite yield on ResolveRef: {tag}`)
			thread = nil
		end)

		ref = CollectionService:GetInstanceAddedSignal(tag):Wait()

		if thread then
			task.cancel(thread)
		end
	end

	if ref then
		v2._guids[ref] = tag

		ref.Destroying:Connect(function()
			v2._guids[ref] = nil
		end)
	end

	return ref
end

function v.Serialize(items)
	local result = {}

	for k, item in items do
		local typeName = typeof(item)

		if typeName == "Instance" then
			result[k] = "\2" .. v2.CreateRef(item)
		elseif v._types[typeName] then
			local index = table.find(v._identifiers, typeName)
			local v3 = {}

			for _, v4 in LinearValue.fromValue(item)._value do
				table.insert(v3, (tostring(v4)))
			end

			result[k] = "\3" .. string.char(index) .. table.concat(v3, ",")
		elseif typeName == "table" then
			result[k] = v.Serialize(item)
		else
			result[k] = item
		end
	end

	return result
end

function v:Deserialize()
	for k, item in self do
		local typeName = typeof(item)

		if typeName == "table" then
			v.Deserialize(item)
		elseif typeName == "string" then
			local v3 = string.byte(item, 1)
			local v4 = string.sub(item, 2)

			if v3 == 2 then
				self[k] = v2.ResolveRef(v4, false)
			elseif v3 == 3 then
				local v5 = string.sub(item, 3)

				local identifier = v._identifiers[string.byte(item, 2)]
				local kind = v._types[identifier]

				local v6 = {}

				for _, v7 in string.split(v5, ",") do
					table.insert(v6, (tonumber(v7)))
				end

				self[k] = kind(unpack(v6))
			end
		end
	end

	return self
end

function AttributeSerializer.Sanitize(p: string)
	local v3 = {}

	for _, v4 in utf8.codes(p) do
		local v5 = utf8.char(v4)

		if v4 < 128 and v5:match("^[%w_%.%-]$") then
			table.insert(v3, v5)
		else
			table.insert(v3, "_")
		end
	end

	return table.concat(v3)
end

function AttributeSerializer.Serialize(p)
	local typeName = typeof(p)

	if typeName == "table" then
		return "\1" .. HttpService:JSONEncode((v.Serialize(p)))
	end

	if typeName ~= "Instance" then
		return p
	end

	local ref = v2.CreateRef(p)

	if ref then
		return "\2" .. ref
	end
end

function AttributeSerializer.Deserialize(value)
	if typeof(value) ~= "string" then
		return value
	end

	local v3 = value:sub(1, 1)
	local v4 = value:sub(2)

	if v3 == "\1" then
		local jsonDecode = HttpService:JSONDecode(v4)
		return (v.Deserialize(jsonDecode))
	elseif v3 == "\2" then
		return v2.ResolveRef(v4, false)
	end

	return value
end

return AttributeSerializer