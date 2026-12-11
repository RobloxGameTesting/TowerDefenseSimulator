return function()
	local filter = require(script.Parent.filter)

	it("should filter a set", function()
		local v = filter({ hello = true, world = true }, function(p): boolean
			return p ~= "hello"
		end)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(nil)
		expect(v.world).to.equal(true)
	end)

	it("should not modify the original set", function()
		local v = { hello = true }

		filter(v, function(p): boolean
			return p ~= "hello"
		end)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
	end)
end