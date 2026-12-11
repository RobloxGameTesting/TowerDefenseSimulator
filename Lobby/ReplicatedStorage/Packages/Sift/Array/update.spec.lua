return function()
	local update = require(script.Parent.update)

	it("should update the value at the given index", function()
		local v = update({ 1, 2, 3 }, 2, function(p)
			return p + 1
		end)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).to.equal(3)
	end)

	it("should create values using the callback", function()
		local v = update({ 1, 2, 3 }, 4, function(p)
			return p + 1
		end, function(): number
			return 5
		end)

		expect(v).to.be.a("table")
		expect(#v).to.equal(4)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).to.equal(5)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		update(v, 2, function(p)
			return p + 1
		end)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)
end