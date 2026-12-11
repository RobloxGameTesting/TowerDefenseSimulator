local parent = script.Parent.Parent
require(parent.PubTypes)
local logWarn = require(parent.Logging.logWarn)
local Observer = require(parent.State.Observer)
local xtypeof = require(parent.Utility.xtypeof)

return {
	type = "SpecialKey",
	kind = "Children",
	stage = "descendants",
	apply = function(_, p, p2, list)
		local v = {}
		local v2 = {}

		local v3 = {}
		local v4 = {}

		local v5 = false
		local fn

		local function updateChildren()
			v5 = false

			v2, v = v, v2
			v4, v3 = v3, v4
			table.clear(v)
			table.clear(v3)
			local function processChild(items, p3: string?)
				local v6 = xtypeof(items)

				if v6 == "Instance" then
					v[items] = true

					if v2[items] == nil then
						items.Parent = p2.instance
					else
						v2[items] = nil
					end
				elseif v6 == "State" then
					local v7 = items:get(false)

					if v7 ~= nil then
						processChild(v7, p3)
					end

					local v8 = v4[items]

					if v8 == nil then
						v8 = Observer(items):onChange(fn)
					else
						v4[items] = nil
					end

					v3[items] = v8
				else
					if v6 ~= "table" then
						logWarn("unrecognisedChildType", v6)

						return
					end

					for k, item in pairs(items) do
						local typeName = typeof(k)
						local v7 = nil

						if typeName == "string" then
							v7 = k
						elseif typeName == "number" and p3 ~= nil then
							v7 = p3 .. "_" .. k
						end

						processChild(item, v7)
					end
				end
			end

			if p ~= nil then
				processChild(p)
			end

			for k in pairs(v2) do
				k.Parent = nil
			end

			for _, v6 in pairs(v4) do
				v6()
			end
		end

		fn = function()
			if not v5 then
				v5 = true
				task.defer(updateChildren)
			end
		end

		table.insert(list, function()
			p = nil
			updateChildren()
		end)

		updateChildren()
	end
}