local S = digistuff.S

core.register_tool("digistuff:channelcopier", {
	description = S("Digilines Channel Copier (sneak-click to copy, click to paste)"),
	inventory_image = "digistuff_channelcopier.png",
	on_use = function(itemstack, player, pointed)
		if not (pointed and pointed.under) then return itemstack end
		if not (player and player:get_player_name()) then return end
		local pos = pointed.under
		local name = player:get_player_name()
		local node = core.get_node(pos)
		if not node then return itemstack end
		if core.registered_nodes[node.name]._digistuff_channelcopier_fieldname then
			if player:get_player_control().sneak then
				local channel = core.get_meta(pointed.under)
					:get_string(core.registered_nodes[node.name]._digistuff_channelcopier_fieldname)
				if type(channel) == "string" then
					local stackmeta = itemstack:get_meta()
					stackmeta:set_string("channel", channel)
					stackmeta:set_string("description", S('Digilines Channel Copier, set to: "@1"', channel))
					if player and player:get_player_name() then
						core.chat_send_player(
							player:get_player_name(),
							S(
								'Digilines channel copier set to "@1". Click another node to paste this channel there.',
								core.colorize("#00FFFF", channel)
							)
						)
					end
				end
			else
				if core.is_protected(pos, name) and not core.check_player_privs(name, { protection_bypass = true }) then
					core.record_protection_violation(pos, name)
					return itemstack
				end
				if core.registered_nodes[node.name]._digistuff_channelcopier_fieldname then
					local channel = itemstack:get_meta():get_string("channel")
					if type(channel) ~= "string" then
						core.chat_send_player(
							name,
							core.colorize("#FF5555", S("Error:"))
								.. " "
								.. S("No channel has been set yet. Sneak-click to copy one.")
						)
						return itemstack
					end
					local oldchannel = core.get_meta(pos)
						:get_string(core.registered_nodes[node.name]._digistuff_channelcopier_fieldname)
					core.get_meta(pos)
						:set_string(core.registered_nodes[node.name]._digistuff_channelcopier_fieldname, channel)
					if type(oldchannel) == "string" then
						if channel == oldchannel then
							core.chat_send_player(
								name,
								S('Channel of target node is already "@1".', core.colorize("#00FFFF", oldchannel))
							)
						else
							core.chat_send_player(
								name,
								S(
									'Channel of target node changed from "@1" to "@2".',
									core.colorize("#00FFFF", oldchannel),
									core.colorize("#00FFFF", channel)
								)
							)
						end
					else
						core.chat_send_player(
							name,
							S('Channel of target node set to "@1".', core.colorize("#00FFFF", channel))
						)
					end
					if type(core.registered_nodes[node.name]._digistuff_channelcopier_onset) == "function" then
						core.registered_nodes[node.name]._digistuff_channelcopier_onset(
							pos,
							node,
							player,
							channel,
							oldchannel
						)
					end
				end
			end
		end
		return itemstack
	end,
})

core.register_craft({
	output = "digistuff:channelcopier",
	recipe = {
		{ "mesecons_fpga:programmer" },
		{ "digilines:wire_std_00000000" },
	},
})

--NOTE: Asking to have your own mod added to here is not the right way to add compatibility with the channel copier.
--Instead, include a _digistuff_channelcopier_fieldname field in your nodedef set to the name of the metadata field that contains the channel.
--If you need an action to occur after the channel is set, place a function in _digistuff_channelcopier_onset.
--Function signature is _digistuff_channelcopier_onset(pos,node,player,new_channel,old_channel)

local additionalnodes = {
	["digilines:chest"] = "channel",
	["digilines:lcd"] = "channel",
	["digilines:lightsensor"] = "channel",
	["digilines:rtc"] = "channel",
	["pipeworks:digiline_detector_tube_1"] = "channel",
	["pipeworks:digiline_detector_tube_2"] = "channel",
	["pipeworks:digiline_detector_tube_3"] = "channel",
	["pipeworks:digiline_detector_tube_4"] = "channel",
	["pipeworks:digiline_detector_tube_5"] = "channel",
	["pipeworks:digiline_detector_tube_6"] = "channel",
	["pipeworks:digiline_detector_tube_7"] = "channel",
	["pipeworks:digiline_detector_tube_8"] = "channel",
	["pipeworks:digiline_detector_tube_9"] = "channel",
	["pipeworks:digiline_detector_tube_10"] = "channel",
	["pipeworks:digiline_filter"] = "channel",
}

for name, field in pairs(additionalnodes) do
	if core.registered_nodes[name] and not core.registered_nodes[name]._digistuff_channelcopier_fieldname then
		core.override_item(name, { _digistuff_channelcopier_fieldname = field })
	end
end
