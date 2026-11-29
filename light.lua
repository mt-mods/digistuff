local S, FS = digistuff.S, digistuff.FS

local groups_base = {
	cracky = 1,
	not_blocking_trains = 1,
}

for i = 0, 14, 1 do
	local mult = 255 - ((14 - i) * 12)

	local groups = table.copy(groups_base)
	if i > 0 then groups.not_in_creative_inventory = 1 end

	core.register_node("digistuff:light_" .. i, {
		drop = "digistuff:light_0",
		description = i > 0 and S("Digilines Dimmable Light (on state - you hacker you!)")
			or S("Digilines Dimmable Light"),
		tiles = { "digistuff_light.png" },
		paramtype = "light",
		paramtype2 = "facedir",
		drawtype = "nodebox",
		node_box = {
			type = "fixed",
			fixed = {
				{ -0.25, 0.4, -0.25, 0.25, 0.5, 0.25 },
			},
		},
		_digistuff_channelcopier_fieldname = "channel",
		groups = groups,
		is_ground_content = false,
		light_source = i,
		color = { r = mult, g = mult, b = mult },
		sounds = default and default.node_sound_glass_defaults(),
		on_construct = function(pos)
			local meta = core.get_meta(pos)
			meta:set_string("formspec", "field[channel;" .. FS("Channel") .. ";${channel}")
		end,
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
			wire = {
				rules = {
					{ x = 1, y = 0, z = 0 },
					{ x = -1, y = 0, z = 0 },
					{ x = 0, y = 0, z = 1 },
					{ x = 0, y = 0, z = -1 },
					{ x = 0, y = 1, z = 0 },
					{ x = 0, y = -1, z = 0 },
					{ x = 2, y = 0, z = 0 },
					{ x = -2, y = 0, z = 0 },
					{ x = 0, y = 0, z = 2 },
					{ x = 0, y = 0, z = -2 },
					{ x = 0, y = 2, z = 0 },
					{ x = 0, y = -2, z = 0 },
				},
			},
			effector = {
				action = function(pos, node, channel, msg)
					local meta = core.get_meta(pos)
					if meta:get_string("channel") ~= channel then return end
					local value = tonumber(msg)
					-- condition needs to catch NaN too
					if not (value and value <= 14 and value >= 0) then return end
					node.name = "digistuff:light_" .. math.floor(value)
					core.swap_node(pos, node)
				end,
			},
		},
	})
end

core.register_craft({
	output = "digistuff:light_0",
	recipe = {
		{ "digilines:wire_std_00000000", "mesecons_lamp:lamp_off" },
	},
})
