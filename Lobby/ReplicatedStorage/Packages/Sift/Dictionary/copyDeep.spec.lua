return function()
	local copyDeep = require(script.Parent.copyDeep)

	it("should return a copy of the given dictionary", function()
		local v = { hello = "world" }

		local v2 = copyDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("world")
	end)

	it("should copy nested dictionaries", function()
		local v = {
			hello = { world = "goodbye" }
		}

		local v2 = copyDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.be.a("table")
		expect(v2.hello).never.to.equal(v.hello)

		expect(v2.hello.world).to.equal("goodbye")
	end)

	it("should copy metatables", function()
		local v = {
			hello = {},
			world = {},
			meta = setmetatable({}, {
				__index = function() end
			})
		}

		local v2 = copyDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(function()
			return (getmetatable(v2[3]))
		end).to.be.a("function")
	end)
end