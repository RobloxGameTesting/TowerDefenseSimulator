return function()
	local sort = require(script.Parent.sort)

	it("should sort the given array", function()
		local v = sort({ 1, 2, 3 }, function(p, p2): boolean
			return p < p2
		end)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)
		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)

	it("should sort the given array with a custom compare function", function()
		local v = sort({ 1, 2, 3 }, function(p, p2): boolean
			return p2 < p
		end)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)
		expect(v[1]).to.equal(3)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(1)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		sort(v, function(p, p2): boolean
			return p2 < p
		end)

		expect(v).to.be.a("table")
		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)
end