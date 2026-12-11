return function()
	local map = require(script.Parent.map)

	it("should map a set", function()
		local v = { hello = true, world = true }

		local v2 = map(v, function(p)
			return p .. "!"
		end)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal(nil)
		expect(v2.world).to.equal(nil)

		expect(v2["hello!"]).to.equal(true)
		expect(v2["world!"]).to.equal(true)
	end)

	it("should not modify the original set", function()
		local v = { hello = true }

		map(v, function(p)
			return p .. "!"
		end)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
	end)
end