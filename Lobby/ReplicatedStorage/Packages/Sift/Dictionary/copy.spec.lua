return function()
	local copy = require(script.Parent.copy)

	it("should return a copy of the given dictionary", function()
		local v = { hello = "world" }

		local v2 = copy(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("world")
	end)

	it("should not copy nested dictionaries", function()
		local v = {
			hello = { world = "goodbye" }
		}

		local v2 = copy(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal(v.hello)
	end)
end