error("This is not supposed to run!")

local v = {}
v.__index = v

local v2 = {}
v2.__index = v2

function v.new()
	return {}
end

function v.Is(_): boolean
	return true
end

function v.IsActive(_): boolean
	return true
end

function v.Connect(_, _) end

function v.Once(_, _) end

function v.Wait(_) end

function v.Fire(_, ...) end

function v.DisconnectAll(_) end

function v.Destroy(_) end

function v2.Disconnect(_) end

local Docs = {}

function Docs.new()
	return v.new()
end

function Docs.Is(_): boolean
	return true
end

return Docs