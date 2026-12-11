local Typechecker = {}

function Typechecker.type(p)
	return function(p2)
		local typeName = type(p2)

		if typeName == p then
			return true
		end

		return false, string.format("%s expected, got %s", p, typeName)
	end
end

function Typechecker.typeof(p)
	return function(p2)
		local typeName = typeof(p2)

		if typeName == p then
			return true
		end

		return false, string.format("%s expected, got %s", p, typeName)
	end
end

function Typechecker.any(p)
	if p == nil then
		return false, "any expected, got nil"
	end

	return true
end

Typechecker.boolean = Typechecker.typeof("boolean")

Typechecker.thread = Typechecker.typeof("thread")

Typechecker.callback = Typechecker.typeof("function")
Typechecker["function"] = Typechecker.callback

Typechecker.none = Typechecker.typeof("nil")
Typechecker["nil"] = Typechecker.none

Typechecker.string = Typechecker.typeof("string")

Typechecker.table = Typechecker.typeof("table")

Typechecker.userdata = Typechecker.type("userdata")

function Typechecker.number(p)
	local typeName = typeof(p)

	if typeName ~= "number" then
		return false, string.format("number expected, got %s", typeName)
	end

	if p == p then
		return true
	end

	return false, "unexpected NaN value"
end

function Typechecker.nan(p)
	local typeName = typeof(p)

	if typeName ~= "number" then
		return false, string.format("number expected, got %s", typeName)
	end

	if p == p then
		return false, "unexpected non-NaN value"
	end

	return true
end

Typechecker.Axes = Typechecker.typeof("Axes")

Typechecker.BrickColor = Typechecker.typeof("BrickColor")

Typechecker.CatalogSearchParams = Typechecker.typeof("CatalogSearchParams")

Typechecker.CFrame = Typechecker.typeof("CFrame")

Typechecker.Color3 = Typechecker.typeof("Color3")

Typechecker.ColorSequence = Typechecker.typeof("ColorSequence")

Typechecker.ColorSequenceKeypoint = Typechecker.typeof("ColorSequenceKeypoint")

Typechecker.DateTime = Typechecker.typeof("DateTime")

Typechecker.DockWidgetPluginGuiInfo = Typechecker.typeof("DockWidgetPluginGuiInfo")

Typechecker.Enum = Typechecker.typeof("Enum")

Typechecker.EnumItem = Typechecker.typeof("EnumItem")

Typechecker.Enums = Typechecker.typeof("Enums")

Typechecker.Faces = Typechecker.typeof("Faces")

Typechecker.Instance = Typechecker.typeof("Instance")

Typechecker.NumberRange = Typechecker.typeof("NumberRange")

Typechecker.NumberSequence = Typechecker.typeof("NumberSequence")

Typechecker.NumberSequenceKeypoint = Typechecker.typeof("NumberSequenceKeypoint")

Typechecker.PathWaypoint = Typechecker.typeof("PathWaypoint")

Typechecker.PhysicalProperties = Typechecker.typeof("PhysicalProperties")

Typechecker.Random = Typechecker.typeof("Random")

Typechecker.Ray = Typechecker.typeof("Ray")

Typechecker.RaycastParams = Typechecker.typeof("RaycastParams")

Typechecker.RaycastResult = Typechecker.typeof("RaycastResult")

Typechecker.RBXScriptConnection = Typechecker.typeof("RBXScriptConnection")

Typechecker.RBXScriptSignal = Typechecker.typeof("RBXScriptSignal")

Typechecker.Rect = Typechecker.typeof("Rect")

Typechecker.Region3 = Typechecker.typeof("Region3")

Typechecker.Region3int16 = Typechecker.typeof("Region3int16")

Typechecker.TweenInfo = Typechecker.typeof("TweenInfo")

Typechecker.UDim = Typechecker.typeof("UDim")

Typechecker.UDim2 = Typechecker.typeof("UDim2")

Typechecker.Vector2 = Typechecker.typeof("Vector2")

Typechecker.Vector2int16 = Typechecker.typeof("Vector2int16")

Typechecker.Vector3 = Typechecker.typeof("Vector3")

function Typechecker.ValidVector3(vector3: Vector3)
	local vector3_2, v = Typechecker.Vector3(vector3)

	if not vector3_2 then
		return false, v
	end

	local number, v2 = Typechecker.number(vector3.X)

	if not number then
		return false, v2
	end

	local number2, v3 = Typechecker.number(vector3.Y)

	if not number2 then
		return false, v3
	end

	local number3, v4 = Typechecker.number(vector3.Z)

	if number3 then
		return true
	end

	return false, v4
end

function Typechecker.ValidVector2(vector2: Vector2)
	local vector3, v = Typechecker.Vector3(vector2)

	if not vector3 then
		return false, v
	end

	local number, v2 = Typechecker.number(vector2.X)

	if not number then
		return false, v2
	end

	local number2, v3 = Typechecker.number(vector2.Y)

	if number2 then
		return true
	end

	return false, v3
end

function Typechecker.PositionInBounds(vector3: Vector3, cframe: CFrame, vector3_2: Vector3)
	local validVector3, v = Typechecker.ValidVector3(vector3)

	if not validVector3 then
		return false, v
	end

	local pointToObjectSpace = cframe:PointToObjectSpace(vector3)

	if pointToObjectSpace.X < -vector3_2.X / 2 or pointToObjectSpace.X > vector3_2.X / 2 then
		return false, "X is out of bounds"
	end

	if pointToObjectSpace.Y < -vector3_2.Y / 2 or pointToObjectSpace.Y > vector3_2.Y / 2 then
		return false, "Y is out of bounds"
	end

	if pointToObjectSpace.Z < -vector3_2.Z / 2 or pointToObjectSpace.Z > vector3_2.Z / 2 then
		return false, "Z is out of bounds"
	end

	return true
end

function Typechecker.PositionClampedBounds(vector3: Vector3, cframe: CFrame, vector3_2: Vector3)
	local validVector3, v = Typechecker.ValidVector3(vector3)

	if not validVector3 then
		return false, v
	end

	local pointToObjectSpace = cframe:PointToObjectSpace(vector3)
	return cframe:PointToWorldSpace((Vector3.new(
		math.clamp(pointToObjectSpace.X, -vector3_2.X / 2, vector3_2.X / 2),
		math.clamp(pointToObjectSpace.Y, -vector3_2.Y / 2, vector3_2.Y / 2),
		(math.clamp(pointToObjectSpace.Z, -vector3_2.Z / 2, vector3_2.Z / 2))
	)))
end

Typechecker.Vector3int16 = Typechecker.typeof("Vector3int16")

function Typechecker.literal(...)
	local v = select("#", ...)

	if v == 1 then
		local v2 = ...
		return function(p)
			if p == v2 then
				return true
			end

			return false, string.format("expected %s, got %s", tostring(v2), (tostring(p)))
		end
	end

	local v2 = {}

	for i = 1, v do
		local v3 = select(i, ...)
		v2[i] = Typechecker.literal(v3)
	end

	return Typechecker.union(table.unpack(v2, 1, v))
end

Typechecker.exactly = Typechecker.literal

function Typechecker.keyOf(items)
	local count = 0
	local v = {}

	for k in pairs(items) do
		count += 1
		v[count] = k
	end

	return Typechecker.literal(table.unpack(v, 1, count))
end

function Typechecker.valueOf(items)
	local count = 0
	local v = {}

	for _, item in pairs(items) do
		count += 1
		v[count] = item
	end

	return Typechecker.literal(table.unpack(v, 1, count))
end

function Typechecker.integer(p)
	local number, v = Typechecker.number(p)

	if not number then
		return false, v or ""
	end

	if p % 1 == 0 then
		return true
	end

	return false, string.format("integer expected, got %s", p)
end

function Typechecker.numberMin(p)
	return function(p2)
		local number, v = Typechecker.number(p2)

		if not number then
			return false, v or ""
		end

		if p <= p2 then
			return true
		end

		return false, string.format("number >= %s expected, got %s", p, p2)
	end
end

function Typechecker.numberMax(p)
	return function(p2)
		local number, v = Typechecker.number(p2)

		if not number then
			return false, v
		end

		if p2 <= p then
			return true
		end

		return false, string.format("number <= %s expected, got %s", p, p2)
	end
end

function Typechecker.numberMinExclusive(p)
	return function(p2)
		local number, v = Typechecker.number(p2)

		if not number then
			return false, v or ""
		end

		if p < p2 then
			return true
		end

		return false, string.format("number > %s expected, got %s", p, p2)
	end
end

function Typechecker.numberMaxExclusive(p)
	return function(p2)
		local number, v = Typechecker.number(p2)

		if not number then
			return false, v or ""
		end

		if p2 < p then
			return true
		end

		return false, string.format("number < %s expected, got %s", p, p2)
	end
end

Typechecker.numberPositive = Typechecker.numberMinExclusive(0)

Typechecker.numberNegative = Typechecker.numberMaxExclusive(0)

function Typechecker.numberConstrained(p, p2)
	assert(Typechecker.number(p))
	assert(Typechecker.number(p2))
	local numberMin = Typechecker.numberMin(p)
	local numberMax = Typechecker.numberMax(p2)

	return function(p3)
		local v, v2 = numberMin(p3)

		if not v then
			return false, v2 or ""
		end

		local v3, v4 = numberMax(p3)

		if v3 then
			return true
		end

		return false, v4 or ""
	end
end

function Typechecker.numberConstrainedExclusive(p, p2)
	assert(Typechecker.number(p))
	assert(Typechecker.number(p2))
	local numberMinExclusive = Typechecker.numberMinExclusive(p)
	local numberMaxExclusive = Typechecker.numberMaxExclusive(p2)

	return function(p3)
		local v, v2 = numberMinExclusive(p3)

		if not v then
			return false, v2 or ""
		end

		local v3, v4 = numberMaxExclusive(p3)

		if v3 then
			return true
		end

		return false, v4 or ""
	end
end

function Typechecker.match(p)
	assert(Typechecker.string(p))
	return function(value)
		local str, v = Typechecker.string(value)

		if not str then
			return false, v
		end

		if string.match(value, p) == nil then
			return false, string.format("%q failed to match pattern %q", value, p)
		end

		return true
	end
end

function Typechecker.optional(callback)
	assert(Typechecker.callback(callback))
	return function(p)
		if p == nil then
			return true
		end

		local v, v2 = callback(p)

		if v then
			return true
		end

		return false, string.format("(optional) %s", v2 or "")
	end
end

function Typechecker.tuple(...)
	local v = { ... }
	return function(...)
		local v2 = { ... }

		for i, v3 in ipairs(v) do
			local v4, v5 = v3(v2[i])

			if v4 == false then
				return false, string.format("Bad tuple index #%s:\n\t%s", i, v5 or "")
			end
		end

		return true
	end
end

function Typechecker.valueExists(p, p2)
	assert(Typechecker.table(p))

	if p[p2] == nil then
		return false, string.format("Value %s does not exist in table %s", p2, p)
	end

	return true
end

function Typechecker.valueIsNil(p, p2)
	assert(Typechecker.table(p))

	if p[p2] == nil then
		return true
	end

	return false, string.format("Value %s already exists in table %s", p2, p)
end

function Typechecker.keys(callback)
	assert(Typechecker.callback(callback))
	return function(items)
		local tbl, v = Typechecker.table(items)

		if tbl == false then
			return false, v or ""
		end

		for k in pairs(items) do
			local v2, v3 = callback(k)

			if v2 == false then
				return false, string.format("bad key %s:\n\t%s", tostring(k), v3 or "")
			end
		end

		return true
	end
end

function Typechecker.values(callback)
	assert(Typechecker.callback(callback))
	return function(items)
		local tbl, v = Typechecker.table(items)

		if tbl == false then
			return false, v or ""
		end

		for k, item in pairs(items) do
			local v2, v3 = callback(item)

			if v2 == false then
				return false, string.format("bad value for key %s:\n\t%s", tostring(k), v3 or "")
			end
		end

		return true
	end
end

function Typechecker.map(p, p2)
	assert(Typechecker.callback(p))
	assert(Typechecker.callback(p2))
	local keys = Typechecker.keys(p)
	local values = Typechecker.values(p2)

	return function(p3)
		local v, v2 = keys(p3)

		if not v then
			return false, v2 or ""
		end

		local v3, v4 = values(p3)

		if v3 then
			return true
		end

		return false, v4 or ""
	end
end

function Typechecker.set(p)
	return Typechecker.map(p, Typechecker.literal(true))
end

local keys = Typechecker.keys(Typechecker.integer)

function Typechecker.array(p)
	assert(Typechecker.callback(p))
	local values = Typechecker.values(p)

	return function(list)
		local v, v2 = keys(list)

		if v == false then
			return false, string.format("[array] %s", v2 or "")
		end

		local count = 0

		for _ in ipairs(list) do
			count += 1
		end

		for k in pairs(list) do
			if k < 1 or count < k then
				return false, string.format("[array] key %s must be sequential", (tostring(k)))
			end
		end

		local v3, v4 = values(list)

		if v3 then
			return true
		end

		return false, string.format("[array] %s", v4 or "")
	end
end

function Typechecker.strictArray(...)
	local v = { ... }
	assert(Typechecker.array(Typechecker.callback)(v))

	return function(list)
		local v2, v3 = keys(list)

		if v2 == false then
			return false, string.format("[strictArray] %s", v3 or "")
		end

		if #v < #list then
			return false, string.format("[strictArray] Array size exceeds limit of %d", #v)
		end

		for k, v4 in pairs(v) do
			local v5, v6 = v4(list[k])

			if not v5 then
				return false, string.format("[strictArray] Array index #%d - %s", k, v6)
			end
		end

		return true
	end
end

local array = Typechecker.array(Typechecker.callback)

function Typechecker.union(...)
	local v = { ... }
	assert(array(v))

	return function(p)
		for _, v2 in ipairs(v) do
			if v2(p) then
				return true
			end
		end

		return false, "bad type for union"
	end
end

Typechecker.some = Typechecker.union

function Typechecker.intersection(...)
	local v = { ... }
	assert(array(v))

	return function(p)
		for _, v2 in ipairs(v) do
			local v3, v4 = v2(p)

			if not v3 then
				return false, v4 or ""
			end
		end

		return true
	end
end

Typechecker.every = Typechecker.intersection

local mapped = Typechecker.map(Typechecker.any, Typechecker.callback)

function Typechecker.interface(items)
	assert(mapped(items))
	return function(p)
		local tbl, v = Typechecker.table(p)

		if tbl == false then
			return false, v or ""
		end

		for k, item in pairs(items) do
			local v2, v3 = item(p[k])

			if v2 == false then
				return false, string.format("[interface] bad value for %s:\n\t%s", tostring(k), v3 or "")
			end
		end

		return true
	end
end

function Typechecker.strictInterface(items)
	assert(mapped(items))
	return function(items2)
		local tbl, v = Typechecker.table(items2)

		if tbl == false then
			return false, v or ""
		end

		for k, item in pairs(items) do
			local v2, v3 = item(items2[k])

			if v2 == false then
				return false, string.format("[interface] bad value for %s:\n\t%s", tostring(k), v3 or "")
			end
		end

		for k in pairs(items2) do
			if not items[k] then
				return false, string.format("[interface] unexpected field %q", (tostring(k)))
			end
		end

		return true
	end
end

function Typechecker.instanceOf(p, p2)
	assert(Typechecker.string(p))
	local v

	if p2 == nil then
		v = nil
	else
		v = Typechecker.children(p2)
	end

	return function(instance)
		local instance2, v2 = Typechecker.Instance(instance)

		if not instance2 then
			return false, v2 or ""
		end

		if instance.ClassName ~= p then
			return false, string.format("%s expected, got %s", p, instance.ClassName)
		end

		if v then
			local v3, v4 = v(instance)

			if not v3 then
				return false, v4
			end
		end

		return true
	end
end

Typechecker.instance = Typechecker.instanceOf

function Typechecker.instanceIsA(className, p)
	assert(Typechecker.string(className))
	local v

	if p == nil then
		v = nil
	else
		v = Typechecker.children(p)
	end

	return function(instance)
		local instance2, v2 = Typechecker.Instance(instance)

		if not instance2 then
			return false, v2 or ""
		end

		if not instance:IsA(className) then
			return false, string.format("%s expected, got %s", className, instance.ClassName)
		end

		if v then
			local v3, v4 = v(instance)

			if not v3 then
				return false, v4
			end
		end

		return true
	end
end

function Typechecker.enum(p)
	assert(Typechecker.Enum(p))
	return function(p2)
		local enumItem, v = Typechecker.EnumItem(p2)

		if not enumItem then
			return false, v
		end

		if p2.EnumType == p then
			return true
		end

		return false, string.format("enum of %s expected, got enum of %s", tostring(p), (tostring(p2.EnumType)))
	end
end

local tuple = Typechecker.tuple(Typechecker.callback, Typechecker.callback)

function Typechecker.wrap(callback, callback2)
	assert(tuple(callback, callback2))
	return function(...)
		assert(callback2(...))
		return callback(...)
	end
end

function Typechecker.strict(callback)
	return function(...)
		assert(callback(...))
	end
end

local mapped2 = Typechecker.map(Typechecker.string, Typechecker.callback)

function Typechecker.children(items)
	assert(mapped2(items))

	return function(instance)
		local instance2, v = Typechecker.Instance(instance)

		if not instance2 then
			return false, v or ""
		end

		local childrenByName = {}

		for _, child in ipairs(instance:GetChildren()) do
			local name = child.Name

			if not items[name] then
				continue
			end

			if childrenByName[name] then
				return false, string.format("Cannot process multiple children with the same name %q", name)
			end

			childrenByName[name] = child
		end

		for k, item in pairs(items) do
			local v2, v3 = item(childrenByName[k])

			if not v2 then
				return false, string.format("[%s.%s] %s", instance:GetFullName(), k, v3 or "")
			end
		end

		return true
	end
end

return Typechecker