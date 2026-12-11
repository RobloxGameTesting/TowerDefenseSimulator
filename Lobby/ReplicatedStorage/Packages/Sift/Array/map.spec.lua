return function()
	local map = require(script.Parent.map)

	it("should return an array where values are the result of the mapper function", function()
		local v = map({ 1, 2, 3 }, function(p)
			return p * 2
		end)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal(2)
		expect(v[2]).to.equal(4)
		expect(v[3]).to.equal(6)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		map(v, function(p)
			return p * 2
		end)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)
end