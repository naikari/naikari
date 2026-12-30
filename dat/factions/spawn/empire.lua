local scom = require "factions.spawn.lib.common"
local formation = require "formation"


function add_shark(pilots)
   scom.addPilot(pilots, "Imperial Shark", 1)
end
function add_lancelot(pilots)
   scom.addPilot(pilots, "Imperial Lancelot", 1)
end
function add_admonisher(pilots)
   scom.addPilot(pilots, "Imperial Admonisher", 1.25)
end
function add_pacifier(pilots)
   scom.addPilot(pilots, "Imperial Pacifier", 1.5)
end
function add_hawking(pilots)
   scom.addPilot(pilots, "Imperial Hawking", 1.75)
end
function add_peacemaker(pilots)
   scom.addPilot(pilots, "Imperial Peacemaker", 2)
end


function spawn_shark()
   local pilots = {}
   add_shark(pilots)
   return pilots
end
function spawn_lancelot()
   local pilots = {}
   add_lancelot(pilots)
   return pilots
end
function spawn_admonisher()
   local pilots = {}
   add_admonisher(pilots)
   return pilots
end
function spawn_pacifier()
   local pilots = {}
   add_pacifier(pilots)
   return pilots
end
function spawn_hawking()
   local pilots = {}
   add_hawking(pilots)
   return pilots
end
function spawn_peacemaker()
   local pilots = {}
   add_peacemaker(pilots)
   return pilots
end


function spawn_fleet_small()
   local pilots = {}
   pilots.__formation = formation.random_key()

   add_admonisher(pilots)

   for i = 1, rnd.rnd(3, 7) do
      local r = rnd.rnd()
      if r < 0.2 then
         add_lancelot(pilots)
      else
         add_shark(pilots)
      end
   end

   return pilots
end


function spawn_fleet_medium()
   local pilots = {}
   pilots.__formation = formation.random_key()

   add_pacifier(pilots)

   for i = 1, rnd.rnd(3, 7) do
      local r = rnd.rnd()
      if r < 0.5 then
         add_lancelot(pilots)
      else
         add_shark(pilots)
      end
   end

   return pilots
end


function spawn_fleet_large()
   local pilots = {}
   pilots.__formation = formation.random_key()

   local r = rnd.rnd()
   if r < 0.25 then
      add_peacemaker(pilots)
   else
      add_hawking(pilots)
   end

   for i = 1, rnd.rnd(5, 10) do
      local r = rnd.rnd()
      if r < 0.1 then
         add_pacifier(pilots)
      elseif r < 0.3 then
         add_admonisher(pilots)
      elseif r < 0.8 then
         add_lancelot(pilots)
      else
         add_shark(pilots)
      end
   end

   return pilots
end


-- @brief Creation hook.
function create (max)
   local weights = {}

    -- Create weights for spawn table
    weights[spawn_shark] = 1
    weights[spawn_lancelot] = 1
    weights[spawn_admonisher] = 1
    weights[spawn_pacifier] = 1
    weights[spawn_hawking] = 1
    weights[spawn_peacemaker] = 1
    weights[spawn_fleet_small] = 32
    weights[spawn_fleet_medium] = 16
    weights[spawn_fleet_large] = 8

   -- Create spawn table base on weights
   spawn_table = scom.createSpawnTable(weights)

   -- Calculate spawn data
   spawn_data = scom.choose(spawn_table)

   return scom.calcNextSpawn(0, scom.presence(spawn_data), max)
end


-- @brief Spawning hook
function spawn (presence, max)
   -- Over limit
   if presence > max then
      return 5
   end

   -- Actually spawn the pilots
   local pilots = scom.spawn(spawn_data, "Empire")

   -- Calculate spawn data
   spawn_data = scom.choose(spawn_table)

   return scom.calcNextSpawn(presence, scom.presence(spawn_data), max), pilots
end


