return function()
	local copy = require(script.Parent.copy)

	it("should return a copy of the given array", function()
		local v = { 1, 2, 3 }

		local v2 = copy(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.equal(3)
	end)

	it("should not copy nested arrays", function()
		local v = {
			1,
			2,
			{ 3, 4 }
		}

		local v2 = copy(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.equal(v[3])
	end)
end