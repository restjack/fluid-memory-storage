-- Adopt fluid memory units built under the original mod. Item-side twin: see the long explanation in
-- deep-storage-unit-continued's adopt.lua. Short version: mod `storage` is keyed to the internal mod
-- name, so a fork sees none of the units already in the world - but both mods publish each unit's total
-- to a hidden constant combinator, and that is a world entity we can read back.
--
-- Fluid differences that matter here:
--   * the combinator sits at {x, y - 1.25}, not the item mod's offset
--   * the signal is a fluid, and quality is always "normal" for fluids
--   * temperature is NOT in the signal. It is recovered from the fluid actually in the tank; if the tank
--     is dry, the unit's stored temperature cannot be known and is left for the update loop to set on
--     the first insert. Storing the wrong temperature would be worse than storing none.

local shared = require "shared"

local combinator_shift_y = -1.25

local function read_combinator_total(combinator)
	if not (combinator and combinator.valid) then return nil end
	local control = combinator.get_control_behavior()
	if not control then return nil end
	local section = control.get_section(1)
	if not section then return nil end
	local slot = section.get_slot(1)
	if not (slot and slot.value and slot.value.name) then return nil end
	return slot.value.name, slot.min or 0
end

local function adopt_orphaned_units()
	storage.units = storage.units or {}

	local adopted, recovered, without_combinator, no_temperature = 0, 0, 0, 0

	for _, surface in pairs(game.surfaces) do
		for _, entity in pairs(surface.find_entities_filtered{name = "fluid-memory-unit"}) do
			if not storage.units[entity.unit_number] then
				local position = entity.position

				local combinator = surface.find_entity(
					"fluid-memory-unit-combinator", {position.x, position.y + combinator_shift_y})
				local powersource = surface.find_entity("fluid-memory-unit-powersource", position)

				local item, total = read_combinator_total(combinator)

				if not combinator then
					combinator = surface.create_entity{
						name = "fluid-memory-unit-combinator",
						position = {position.x, position.y + combinator_shift_y},
						force = entity.force_index,
						quality = entity.quality,
					}
					if combinator then
						combinator.operable = false
						combinator.destructible = false
					end
				end

				if not powersource then
					powersource = surface.create_entity{
						name = "fluid-memory-unit-powersource",
						position = position,
						force = entity.force_index,
						quality = entity.quality,
					}
					if powersource then powersource.destructible = false end
				end

				local unit_data = {
					entity = entity,
					powersource = powersource,
					combinator = combinator,
					comfortable = 0.5 * entity.get_fluid_capacity(1),
					count = 0,
					lag_id = math.random(0, 3),
				}

				if item and prototypes.fluid[item] then
					local fluid = entity.get_fluid(1)
					local held = entity.get_fluid_count(item)
					unit_data.item = item
					-- Combinator total is visible + stored; subtract what is in the tank or it is counted
					-- twice.
					unit_data.count = math.max(0, total - held)
					recovered = recovered + unit_data.count
					if fluid then
						unit_data.temperature = fluid.temperature
					else
						no_temperature = no_temperature + 1
					end
					entity.set_fluid_filter(1, {fluid = item})
				elseif not item then
					without_combinator = without_combinator + 1
				end

				storage.units[entity.unit_number] = unit_data

				-- Same reason as the item side: refresh the alt-mode readout and power draw immediately,
				-- or an adopted unit looks dead until the first fluid moves.
				if unit_data.item then
					shared.update_display_text(unit_data, entity,
						shared.compactify(unit_data.count + entity.get_fluid_count(unit_data.item)))
					shared.update_power_usage(unit_data, unit_data.count)
				end

				adopted = adopted + 1
			end
		end
	end

	if adopted > 0 then
		game.print{"fluid-memory-unit-continued.adopted", adopted, recovered}
		if without_combinator > 0 then
			game.print{"fluid-memory-unit-continued.adopted-no-signal", without_combinator}
		end
		if no_temperature > 0 then
			game.print{"fluid-memory-unit-continued.adopted-no-temperature", no_temperature}
		end
	end

	return adopted
end

remote.add_interface("fluid-memory-storage-continued", {
	adopt_orphaned_units = adopt_orphaned_units,
})

-- Returned, not registered: control.lua calls this from its existing
-- on_configuration_changed handler. A second registration would replace that one.
return adopt_orphaned_units
