
local function spawn_ship(space_location, ship, num, use_multiplier, variant, bind_variant_attributes)
    local amount
    if use_multiplier == true then
        amount = math.ceil(num*storage.enemy_spawn_multiplier)
    else
        amount = num
    end
    remote.call("Space_Warfare_api", "spawn_ship", space_location, storage.PVE_enemy_force.name, prototypes.mod_data[storage.PVE_enemy_force.name].data[ship], amount, variant, bind_variant_attributes)
end

--HELPER FUNCTIONS FOR SPAWNING SHIPS RELATED TO PVE PROGRESSION
--[[
PROGRESSION HAPPENS IN SIX PHASES:
 - 1: DRONES SPAWN EVERY 15 MINUTES.
 - 2: GUNSHIPS SPAWN EVERY HOUR DIVIDED BY THE NUMBER OF PLANETS DISCOVERED. AMBUSHERS SPAWN ON EVERY UNDISCOVERED PLANET.
 - 3: INQUISITORS SPAWN AT AQUILO EVERY 30 MINUTES. 5 ENFORCERS SPAWN AT AQUILO. DRONES AND GUNSHIPS CAN NO LONGER SPAWN.
 - 4: INQUISITORS CAN NO LONGER SPAWN.
 - 5: END SPAWNS AT THE SHATTERED PLANET.
 - 6: DESTROYERS SPAWN AT THE CALAMITY AND CATASTROPHE ASTEROID FIELDS. CAN HAPPEN OUT OF ORDER.
]]

local function progression(phase)
    local debug = false
    if storage.progression < phase then
        if phase == 1 then
            storage.drone_timer.ticks_remaining = storage.drone_timer.default / storage.enemy_cooldown_multiplier
            storage.can_spawn.drone = true
            storage.progression = 1
            spawn_ship(nil, "Drone", 1, false)
            if debug == true then game.print("Progression Phase 1 Triggered!") end
        elseif phase == 2 then
            for name, planet in pairs(game.planets) do
                if not storage.landed_planets[name] then storage.landed_planets[name] = {landed = false} end
                if storage.landed_planets[name].landed == false and name ~= "aquilo" and name ~= "landed" then
                    --game.print(name .. "is valid")
                    spawn_ship(name, "Ambusher", 1, true)
                end
            end
            storage.gunship_timer.ticks_remaining = storage.gunship_timer.default / storage.enemy_cooldown_multiplier
            storage.can_spawn.gunship = true
            storage.ambushers.created = true
            storage.progression = 2
            if debug == true then game.print("Progression Phase 2 Triggered!") end
        elseif phase == 3 then
            spawn_ship("aquilo", "Enforcer", 5, true)
            storage.inquisitor_timer.ticks_remaining = storage.inquisitor_timer.default / storage.enemy_cooldown_multiplier
            storage.enforcers.created = true
            storage.can_spawn.inquisitor = true
            storage.can_spawn.drone = false
            storage.can_spawn.gunship = false
            storage.progression = 3
            if debug == true then game.print("Progression Phase 3 Triggered!") end
        elseif phase == 4 then
            storage.can_spawn.inquisitor = false
            storage.progression = 4
            if debug == true then game.print("Progression Phase 4 Triggered!") end
        elseif phase == 5 then
            spawn_ship("shattered-planet", "END", 1, true)
            storage.END.created = true
            storage.progression = 5
            if debug == true then game.print("Progression Phase 5 Triggered!") end
        end
    end
    if phase == 6 then
        if storage.destroyers.created == true then return end
        spawn_ship("calamity-asteroid-field", "Destroyer", 1, true, 1, true)
        spawn_ship("catastrophe-asteroid-field", "Destroyer", 1, true, 2, true)
        storage.destroyers.created = true
        if debug == true then game.print("Progression Phase 6 Triggered!") end
    end
end

script.on_event(defines.events.on_space_platform_changed_state, function(event)
    --CATCH PLATFORMS THAT DO NOT EXIST
    if not event.platform.surface then return end
    --SPAWN DESTROYERS AND END WHEN REQUIRED
    if event.platform.force ~= storage.PVE_enemy_force then
        if event.platform.space_location then
            if event.platform.space_location.name == "solar-system-edge" or event.platform.space_location.name == "shattered-planet" then
                progression(5)
            end
        elseif event.platform.space_connection then
            if event.platform.space_connection.to.name == "calamity-asteroid-field" or event.platform.space_connection.from.name == "calamity-asteroid-field" or event.platform.space_connection.to.name == "catastrophe-asteroid-field" or event.platform.space_connection.from.name == "catastrophe-asteroid-field" then
                progression(6)
            elseif event.platform.space_connection.to == "aquilo" or event.platform.space_connection.from == "aquilo" then
                progression(4)
            end
        end
        --SPAWN DRONES
        if event.platform.index == 1 then
            if event.old_state == defines.space_platform_state.waiting_for_starter_pack or event.old_state == defines.space_platform_state.starter_pack_requested or event.old_state == defines.space_platform_state.starter_pack_on_the_way then
                progression(1)
            end
        end
    end
end)

--UNLOCK THE LEGENDARY ASTEROID CHUNK RECIPE WHEN END IS DEFEATED
script.on_event(defines.events.on_entity_died, function(event)
    if event.entity.name == "space-platform-hub" then
        if event.entity.surface.platform.name == "END" and event.entity.surface.platform.force == storage.PVE_enemy_force then
            event.force.technologies["promethium-quality-enhancement"].enabled = true
            event.force.script_trigger_research("promethium-quality-enhancement")
        end
    end
end)

local function initialize_storage()
    local NPC_force_name = "Terraforgers"
    --STORAGE FOR PVE SHIP SPAWNING STUFF
    if not storage.PVE_enemy_force then
        if game.forces[NPC_force_name] then
            storage.PVE_enemy_force = game.forces[NPC_force_name]
        else
            storage.PVE_enemy_force = game.create_force(NPC_force_name)
        end
        storage.PVE_enemy_force.unlock_space_location("nauvis")
        storage.PVE_enemy_force.research_all_technologies()
        storage.PVE_enemy_force.technologies["promethium-quality-enhancement"].enabled = true
        storage.PVE_enemy_force.script_trigger_research("promethium-quality-enhancement")
    end
    if not storage.progression then storage.progression = 0 end
    if not storage.landed_planets then storage.landed_planets = {landed = false} end
    if not storage.can_spawn then storage.can_spawn = {drone = false, gunship = false, inquisitor = false} end
    if not storage.drone_timer then storage.drone_timer = {default = 60*60*15, ticks_remaining = 0} end
    if not storage.gunship_timer then storage.gunship_timer = {default = 60*60*60, ticks_remaining = 0} end
    if not storage.ambushers then storage.ambushers = {created = false} end
    if not storage.inquisitor_timer then storage.inquisitor_timer = {default = 60*60*30, ticks_remaining = 0} end
    if not storage.enforcers then storage.enforcers = {created = false} end
    if not storage.destroyers then storage.destroyers = {created = false} end
    if not storage.END then storage.END = {created = false} end
    --FOR ENEMY SHIPS THAT SPAWN ONCE AT A LOCATION AND NEVER AGAIN. MULTIPLY THE DEFAULT NUMBER OF SHIPS BY THIS VALUE AND THEN ROUND UP
    storage.enemy_spawn_multiplier = math.ceil(settings.global["Terraforgers-Spawn-Multiplier"].value)
    --FOR ENEMY SHIPS THAT SPAWN EVERY SO OFTEN. DIVIDE THE DEFAULT COOLDOWN BY THIS VALUE
    storage.enemy_cooldown_multiplier = settings.global["Terraforgers-Cooldown-Multiplier"].value
end

script.on_init(function()
    initialize_storage()
end)

script.on_configuration_changed(function()
    initialize_storage()
end)

script.on_event(defines.events.on_runtime_mod_setting_changed, function()
    storage.enemy_spawn_multiplier = math.ceil(settings.global["Terraforgers-Spawn-Multiplier"].value)
    storage.enemy_cooldown_multiplier = settings.global["Terraforgers-Cooldown-Multiplier"].value
end)

--GET PLANET DISCOVERY STATS
local function get_discovered_planets_count()
    local get_discovered_planets_count = 0
    for _, planet in pairs(storage.landed_planets) do
        if planet ~= false then
            if planet.landed == true then get_discovered_planets_count = get_discovered_planets_count + 1 end
        end
    end
    return get_discovered_planets_count
end

script.on_event(defines.events.on_player_changed_surface, function(event)
    --CONTROL SPAWNING RULES
    if event.surface_index ~= nil then
        --local planet_name = game.get_surface(event.surface_index).name
        local planet_name = game.get_player(event.player_index).physical_surface.name
        if game.planets[planet_name] then
            if not storage.landed_planets[planet_name] then
                local planet = storage.landed_planets[planet_name] or {}
                planet.landed = true
                storage.landed_planets[planet_name] = planet
            else
                storage.landed_planets[planet_name].landed = true
            end
            local discovered_planets = get_discovered_planets_count()
            if discovered_planets == 2 then
                progression(2)
            elseif discovered_planets >= 4 then
                progression(3)
            end
            if planet_name == "aquilo" then
                progression(4)
                progression(6)
            end
        end
    end
end)

script.on_nth_tick(30, function(event)
    --SPAWN PVE ROAMING SPACE PLATFORMS
    if storage.can_spawn.drone == true then
        storage.drone_timer.ticks_remaining = storage.drone_timer.ticks_remaining - 30
        if storage.drone_timer.ticks_remaining <= 0 then
            local new_ticks_remaining = storage.drone_timer.default / storage.enemy_cooldown_multiplier
            storage.drone_timer.ticks_remaining = new_ticks_remaining
            spawn_ship(nil, "Drone", 1, false)
            --game.print(new_ticks_remaining)
        end
    end
    if storage.can_spawn.gunship == true then
        storage.gunship_timer.ticks_remaining = storage.gunship_timer.ticks_remaining - 30
        if storage.gunship_timer.ticks_remaining <= 0 then
            local new_ticks_remaining = storage.gunship_timer.default / storage.enemy_cooldown_multiplier / get_discovered_planets_count()
            storage.gunship_timer.ticks_remaining = new_ticks_remaining
            spawn_ship(nil, "Gunship", 1, false)
            --game.print(new_ticks_remaining)
        end
    end
    if storage.can_spawn.inquisitor == true then
        storage.inquisitor_timer.ticks_remaining = storage.inquisitor_timer.ticks_remaining - 30
        if storage.inquisitor_timer.ticks_remaining <= 0 then
            local new_ticks_remaining = storage.inquisitor_timer.default / storage.enemy_cooldown_multiplier
            storage.inquisitor_timer.ticks_remaining = new_ticks_remaining
            spawn_ship("aquilo", "Inquisitor", 1, false)
            --game.print(new_ticks_remaining)
        end
    end
end)

commands.add_command("force_end_tech", {"space-warfare-command.give-final-tech"}, function(command)
    game.get_player(command.player_index).force.technologies["promethium-quality-enhancement"].enabled = true
    game.get_player(command.player_index).force.script_trigger_research("promethium-quality-enhancement")
end)

commands.add_command("force_PVE_progression", {"space-warfare-command.force-progression"}, function(command)
    local phase = tonumber(command.parameter)
    if phase > 0 and phase < 7 then
        progression(phase)
    else
        game.get_player(command.player_index).print({"space-warfare-command.invalid-progression"})
    end
end)