local S, FS = digistuff.S, digistuff.FS

core.register_node("digistuff:ram", {
	description = S("Digilines 128Kbit SRAM"),
	groups = { cracky = 3, not_blocking_trains = 1, heatsinkable = 1 },
	is_ground_content = false,
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("formspec", "field[channel;" .. FS("Channel") .. ";${channel}")
	end,
	tiles = {
		"digistuff_ram_top.png",
		"jeija_microcontroller_bottom.png",
		"jeija_microcontroller_sides.png",
		"jeija_microcontroller_sides.png",
		"jeija_microcontroller_sides.png",
		"jeija_microcontroller_sides.png",
	},
	inventory_image = "digistuff_ram_top.png",
	drawtype = "nodebox",
	selection_box = {
		--From luacontroller
		type = "fixed",
		fixed = { -8 / 16, -8 / 16, -8 / 16, 8 / 16, -5 / 16, 8 / 16 },
	},
	_digistuff_channelcopier_fieldname = "channel",
	node_box = {
		--From Luacontroller
		type = "fixed",
		fixed = {
			{ -8 / 16, -8 / 16, -8 / 16, 8 / 16, -7 / 16, 8 / 16 }, -- Bottom slab
			{ -5 / 16, -7 / 16, -5 / 16, 5 / 16, -6 / 16, 5 / 16 }, -- Circuit board
			{ -3 / 16, -6 / 16, -3 / 16, 3 / 16, -5 / 16, 3 / 16 }, -- IC
		},
	},
	paramtype = "light",
	sunlight_propagates = true,
	on_receive_fields = function(pos, _formname, fields, sender)
		local name = sender:get_player_name()
		if core.is_protected(pos, name) and not core.check_player_privs(name, { protection_bypass = true }) then
			core.record_protection_violation(pos, name)
			return
		end
		local meta = core.get_meta(pos)
		if fields.channel then meta:set_string("channel", fields.channel) end
	end,
	digiline = {
		receptor = {},
		effector = {
			action = function(pos, _node, channel, msg)
				local meta = core.get_meta(pos)
				if meta:get_string("channel") ~= channel or type(msg) ~= "table" then return end
				if msg.command == "read" then
					if type(msg.address) == "number" and msg.address >= 0 and msg.address <= 31 then
						digilines.receptor_send(
							pos,
							digilines.rules.default,
							channel,
							meta:get_string(string.format("data%02i", math.floor(msg.address)))
						)
					end
				elseif msg.command == "write" then
					if
						type(msg.address) == "number"
						and msg.address >= 0
						and msg.address <= 31
						and type(msg.data) == "string"
					then
						meta:set_string(
							string.format("data%02i", math.floor(msg.address)),
							string.sub(msg.data, 1, 512)
						)
					end
				end
			end,
		},
	},
})

core.register_node("digistuff:eeprom", {
	description = S("Digilines 128Kbit EEPROM"),
	groups = { cracky = 3, heatsinkable = 1 },
	is_ground_content = false,
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("formspec", "field[channel;" .. FS("Channel") .. ";${channel}")
	end,
	after_place_node = function(pos, _, istack)
		local meta = core.get_meta(pos)
		local smeta = istack:get_meta()
		local base64 = smeta:get_int("base64") == 1
		for i = 0, 31, 1 do
			local data = smeta:get_string(string.format("data%02d", i))
			if base64 then data = core.decode_base64(data) end
			meta:set_string(string.format("data%02d", i), data)
		end
		meta:set_string("channel", smeta:get_string("channel"))
	end,
	on_dig = function(pos, _node, player)
		local name = player:get_player_name()
		if core.is_protected(pos, name) and not core.check_player_privs(name, { protection_bypass = true }) then
			core.record_protection_violation(pos, name)
			return
		end
		local meta = core.get_meta(pos)
		local istack = ItemStack("digistuff:eeprom")
		local smeta = istack:get_meta()
		for i = 0, 31, 1 do
			local data = meta:get_string(string.format("data%02d", i))
			data = core.encode_base64(data)
			smeta:set_string(string.format("data%02d", i), data)
		end
		smeta:set_int("base64", 1)
		smeta:set_string("channel", meta:get_string("channel"))
		core.remove_node(pos)
		smeta:set_string("description", S("Digilines 128KBit EEPROM (with data)"))
		local inv = core.get_inventory({ type = "player", name = name })
		if player.is_fake_player or not inv:room_for_item("main", istack) then
			core.handle_node_drops(pos, { istack }, player)
		else
			inv:add_item("main", istack)
		end
		digilines.update_autoconnect(pos)
	end,
	tiles = {
		"digistuff_eeprom_top.png",
		"jeija_microcontroller_bottom.png",
		"jeija_microcontroller_sides.png",
		"jeija_microcontroller_sides.png",
		"jeija_microcontroller_sides.png",
		"jeija_microcontroller_sides.png",
	},
	inventory_image = "digistuff_eeprom_top.png",
	drawtype = "nodebox",
	selection_box = {
		--From luacontroller
		type = "fixed",
		fixed = { -8 / 16, -8 / 16, -8 / 16, 8 / 16, -5 / 16, 8 / 16 },
	},
	_digistuff_channelcopier_fieldname = "channel",
	node_box = {
		--From Luacontroller
		type = "fixed",
		fixed = {
			{ -8 / 16, -8 / 16, -8 / 16, 8 / 16, -7 / 16, 8 / 16 }, -- Bottom slab
			{ -5 / 16, -7 / 16, -5 / 16, 5 / 16, -6 / 16, 5 / 16 }, -- Circuit board
			{ -3 / 16, -6 / 16, -3 / 16, 3 / 16, -5 / 16, 3 / 16 }, -- IC
		},
	},
	paramtype = "light",
	sunlight_propagates = true,
	on_receive_fields = function(pos, _formname, fields, sender)
		local name = sender:get_player_name()
		if core.is_protected(pos, name) and not core.check_player_privs(name, { protection_bypass = true }) then
			core.record_protection_violation(pos, name)
			return
		end
		local meta = core.get_meta(pos)
		if fields.channel then meta:set_string("channel", fields.channel) end
	end,
	digiline = {
		receptor = {},
		effector = {
			action = function(pos, _node, channel, msg)
				local meta = core.get_meta(pos)
				if meta:get_string("channel") ~= channel or type(msg) ~= "table" then return end
				if msg.command == "read" then
					if type(msg.address) == "number" and msg.address >= 0 and msg.address <= 31 then
						digilines.receptor_send(
							pos,
							digilines.rules.default,
							channel,
							meta:get_string(string.format("data%02i", math.floor(msg.address)))
						)
					end
				elseif msg.command == "write" then
					if
						type(msg.address) == "number"
						and msg.address >= 0
						and msg.address <= 31
						and type(msg.data) == "string"
					then
						meta:set_string(
							string.format("data%02i", math.floor(msg.address)),
							string.sub(msg.data, 1, 512)
						)
					end
				end
			end,
		},
	},
})

core.register_craft({
	output = "digistuff:ram",
	recipe = {
		{ "basic_materials:plastic_sheet", "basic_materials:plastic_sheet", "basic_materials:plastic_sheet" },
		{ "mesecons_gates:nand_off", "basic_materials:plastic_sheet", "mesecons_gates:nand_off" },
		{ "mesecons:wire_00000000_off", "basic_materials:silicon", "mesecons:wire_00000000_off" },
	},
})

core.register_craft({
	output = "digistuff:eeprom",
	recipe = {
		{ "basic_materials:plastic_sheet", "mesecons:wire_00000000_off", "basic_materials:plastic_sheet" },
		{ "digilines:wire_std_00000000", "basic_materials:plastic_sheet", "digilines:wire_std_00000000" },
		{ "mesecons:wire_00000000_off", "basic_materials:silicon", "mesecons:wire_00000000_off" },
	},
})
