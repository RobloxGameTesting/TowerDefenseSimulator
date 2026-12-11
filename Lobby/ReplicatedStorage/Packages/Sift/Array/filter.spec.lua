return function()
	local filter = require(script.Parent.filter)

	it("should return a copy of the given array with only the elements that match the predicate", function()
		local v = { 1, 2, 3 }

		local v2 = filter(v, function(p): boolean
			return p % 2 == 0
		end)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)
		expect(#v2).to.equal(1)

		expect(v2[1]).to.equal(2)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		local v2 = filter(v, function(p): boolean
			return p % 2 == 0
		end)

		expect(v2).never.to.equal(v)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)

		expect(v2[1]).to.equal(2)
	end)
end