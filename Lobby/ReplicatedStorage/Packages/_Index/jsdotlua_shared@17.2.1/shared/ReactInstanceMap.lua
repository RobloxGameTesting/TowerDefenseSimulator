local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error
local inspect = luaupolyfill.util.inspect
local getComponentName = require(script.Parent:WaitForChild("getComponentName"))

local function isValidFiber(data): boolean -- 4 equivalent calls inferred from this helper
	return data.tag ~= nil and data.subtreeFlags ~= nil and data.lanes ~= nil and data.childLanes ~= nil
end

local ReactInstanceMap = {}

function ReactInstanceMap:remove()
	self._reactInternals = nil
end

function ReactInstanceMap:get()
	local reactInternals = self._reactInternals

	if not isValidFiber(reactInternals) then -- inferred equivalent call
		error(err.new("invalid fiber in " .. (getComponentName(self) or "UNNAMED Component") .. " during get from ReactInstanceMap! " .. inspect(reactInternals)))
		return reactInternals
	end

	if reactInternals.alternate ~= nil and not isValidFiber(reactInternals.alternate) then -- inferred equivalent call
		error(err.new("invalid alternate fiber (" .. (getComponentName(self) or "UNNAMED alternate") .. ") in " .. (getComponentName(self) or "UNNAMED Component") .. " during get from ReactInstanceMap! " .. inspect(reactInternals.alternate)))
	end

	return reactInternals
end

function ReactInstanceMap:has(): boolean
	return self._reactInternals ~= nil
end

function ReactInstanceMap:set(reactInternals)
	local v = reactInternals

	while v ~= nil do
		if isValidFiber(v) then -- inferred equivalent call
			if v.alternate ~= nil and not isValidFiber(v.alternate) then -- inferred equivalent call
				local v2 = "invalid alternate fiber (" .. (getComponentName(self) or "UNNAMED alternate") .. ") in " .. (getComponentName(self) or "UNNAMED Component") .. " being set in ReactInstanceMap! " .. inspect(v.alternate) .. "\n"

				if reactInternals ~= v then
					v2 ..= " (from original fiber " .. (getComponentName(self) or "UNNAMED Component") .. ")"
				end

				error(err.new(v2))
			end
		else
			local v2 = "invalid fiber in " .. (getComponentName(self) or "UNNAMED Component") .. " being set in ReactInstanceMap! " .. inspect(v) .. "\n"

			if reactInternals ~= v then
				v2 ..= " (from original fiber " .. (getComponentName(self) or "UNNAMED Component") .. ")"
			end

			error(err.new(v2))
		end

		v = v.return_
	end

	self._reactInternals = reactInternals
end

return ReactInstanceMap