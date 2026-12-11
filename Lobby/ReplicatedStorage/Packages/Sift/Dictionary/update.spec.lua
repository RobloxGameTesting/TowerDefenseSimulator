return function()
	local update = require(script.Parent.update)

	it("should return a new dictionary with the given key updated", function()
		local v = update({ cats = 2 }, "cats", function(p)
			return p + 1
		end)

		expect(v).to.be.a("table")

		expect(v.cats).to.equal(3)
	end)

	it("should not modify the original dictionary", function()
		local v = { cats = 2 }

		update(v, "cats", function(p)
			return p + 1
		end)

		update(v, "dogs", nil, function(): number
			return 1
		end)

		expect(v).to.be.a("table")

		expect(v.cats).to.equal(2)
		expect(v.dogs).to.equal(nil)
	end)

	it("should create the key if it does not exist", function()
		local v = update({ cats = 2 }, "dogs", function(p)
			return p + 1
		end, function(): number
			return 1
		end)

		expect(v).to.be.a("table")

		expect(v.cats).to.equal(2)
		expect(v.dogs).to.equal(1)
	end)

	it("should not create a key if it doesn't exist and no callback is specified", function()
		local v = update({ cats = 2 }, "dogs", function(): number
			return 1
		end)

		expect(v.dogs).to.equal(nil)
	end)
end