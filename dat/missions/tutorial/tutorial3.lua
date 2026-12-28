--[[
<?xml version='1.0' encoding='utf8'?>
<mission name="Tutorial Part 3">
 <flags>
  <unique />
 </flags>
 <avail>
  <priority>1</priority>
  <chance>100</chance>
  <location>Bar</location>
  <planet>Kikero</planet>
  <done>Tutorial Part 2</done>
 </avail>
 <notes>
  <campaign>Ian's Structure</campaign>
 </notes>
</mission>
--]]
--[[

   Tutorial Part 3

   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, either version 3 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program.  If not, see <http://www.gnu.org/licenses/>.

--

   MISSION: Tutorial Part 3
   DESCRIPTION: Player mines Gold from asteroids, then takes it to Octawius.

--]]

local fmt = require "fmt"
local mh = require "misnhelper"
require "proximity"
require "events/tutorial/tutorial_common"


local ask_text = _([["Hello again, {player}! Are you ready for that other mission I had for you? It's a little more effort than the last mission, but still not too hard, and I'll pay you a nice {credits} reward for it."]])

local accept_text = _([["I appreciate it! Now, for this mission, you'll need {needed} kt of cargo capacity. Let's see, how much cargo capacity does your ship have?" Ian does some checks on his palmtop.]])

local space_needed_text = _([["It looks like you've got {available} kt of cargo capacity available right now. That falls a bit short, but no worries! You should be able to make up the difference by purchasing a #bCargo Pod#0 at the #bOutfit Shop#0, and then equipping it to your ship at the #bHangar#0. I'll wait here while you get that taken care of.

"Remember, you need {needed} kt of cargo capacity."]])

local space_needed_havecargo_text = _([["It looks like you've got {available} kt of cargo capacity available right now. That falls a bit short, but no worries! You should be able to make up the difference by purchasing a #bCargo Pod#0 at the #bOutfit Shop#0, and then equipping it to your ship at the #bHangar#0. I'll wait here while you get that taken care of.

"Oh! I see you're already carrying some cargo, so be sure to sell that at the #bCommodity Exchange#0, as well.

"Remember, you need {needed} kt of cargo capacity."]])

local space_needed_havemisn_text = _([["It looks like you've got {available} kt of cargo capacity available right now. That falls a bit short, but no worries! You should be able to make up the difference by purchasing a #bCargo Pod#0 at the #bOutfit Shop#0, and then equipping it to your ship at the #bHangar#0. I'll wait here while you get that taken care of.

"Oh! I see you're carrying some cargo for another mission, so you might also have to finish or abort that mission first if the Cargo Pod isn't enough.

"Remember, you need {needed} kt of cargo capacity."]])

local weapons_needed_text = _([["It looks like you've got plenty of cargo capacity! But wait, where are your weapons? I'm sorry, I forgot to mention that you do need weapons for this mission, as well. Would you re-equip your weapons at the #bHangar#0? The weapons your ship came with should be fine. If you sold them, you can buy them again them at the #bOutfit Shop#0. Come back to me here when you're done."]])

local enough_space_text = _([["It looks like you're ready! For this mission, we'll be going into space; I will be joining you on your ship. When you're ready, press the #bTake Off button#0. Make sure you still have weapons and enough cargo capacity when you do so!"]])

local overlay_text = _([["It's been awhile since I've been in space," Ian mumbles somewhat nervously. "Alright, the reason we're here is I need you to mine some Gold for me. Of course, I could buy it from the Commodity Exchange, but there happens to be a safe pure Gold asteroid field in this system, and that will be much cheaper than buying it. It'll go off without a hitch! That's right, it's perfectly safe, just like he always says. Perfectly safe.

"I've marked the asteroid field on your ship's overlay map. Could you press {overlaykey} to open your overlay map so I can show you, please?"]])

local autonav_text = _([["Thank you! If you look here, you'll see I've marked an area with the label, 'Asteroid Field'. I need you to use Autonav to take us to that area as fast as possible. I mean, of course, the trip will take the same duration in real-time, but giving the work to Autonav will allow you to leave the captain's chair and do other things; it makes the time passage feel almost instantaneous. Most pilots call this phenomenon 'Time Compression', or 'TC' for short." Just #bright-click#0 on the location of the asteroid field to initialize Autonav."]])

local mining_text = _([[Alright, let's start mining! Of course, mining is done with the same weaponry you would use to defend yourself against pirates should you be attacked. Of course, we don't have to worry about that, right? Right. It's ok. Just asteroids. All you have to do is click on a suitable asteroid to target it, then use {primarykey} and {secondarykey} to fire your weapons and destroy the targeted asteroid. Once it's destroyed, it will normally drop some commodity, Gold in this case, and you can pick the commodity up simply by flying over its location.

"I just need you to mine {needed} kt of Gold. I'll let you know what to do with it when you've mined it."]])

local cooldown_text = _([[Ian Structure briefly startles you as he taps on your shoulder. "Sorry! I just noticed that your weapons are getting pretty hot. That's not doing your weapon accuracy any favors. Why don't you cool everything down by pressing {autobrake_key}?"]])

local dest_text = _([["That should do it! Good job! With those firing skills, maybe you'd even be able to handle yourself against a pirate! I sure hope you don't have to… no, no, there's no pirates here, Ian! It's safe." Ian sweats nervously, as if not entirely convinced.

"Alright, I need you to take this Gold to {planet}. You should be able to see it on your overlay map, right? You can interact with its icon the same way you would interact with the planet itself, so you should be able to tell Autonav to land us there no problem."]])

local pay_text = _([[Ian steps out of your ship and stretches his arms, seemingly happy to be back in atmosphere. "Thank you for your service once again," he says as he hands you a credit chip with your payment. "You should sell any extra Gold you have at the Commodity Exchange; you can make a nice bit of credits that way. And if you like, I have one more mission for you. Meet me at the bar whenever you're ready and I'll tell you more."]])

local bartender_here_text = _([["It looks like you're working for Mr. Ian Structure. He's right over there." The bartender points to Ian. "If you're not sure what you should be doing, you should probably ask him directly."]])

local bartender_away_text = _([["It looks like you're working for Mr. Ian Structure. He should at the bar on {planet} ({system} system). If you're not sure what you should be doing, you should probably go there and ask him directly."]])

local misn_title = _("Ian's Supplies")
local misn_desc = _("Ian Structure has hired you to mine Gold from some asteroids.")
local misn_log_id = "ians_structure"
local misn_log_title = _("Ian's Structure")
local misn_log_text = _([[You accepted another mission from Ian Structure at the bar on {planet} ({system}). This time, he asked you to to mine {amount} kt of Gold for him from the asteroid field in {system} and deliver the Gold to {destplanet} ({destsystem}). While he seemed strangely nervous about it, Ian joined you in space as you mined the Gold. The task went off without a hitch, and Ian departed onto {destplanet} when you landed there with the Gold he needed. He said he had one more job for you and that you could meet him at the bar on {destplanet} if you were interested.]])

local credits = 25000


function create()
   misplanet, missys = planet.get("Octawius")
   startplanet, startsys = planet.cur()

   misn.setNPC(_("Ian Structure"),
         "neutral/unique/youngbusinessman.png",
         _("Ian is at the bar. He said he has another mission for you."))
end


function accept()
   if tk.yesno("", fmt.f(ask_text,
         {player=player.name(), credits=fmt.credits(credits)})) then
      misn.accept()

      misn.setTitle(misn_title)
      misn.setReward(fmt.credits(credits))
      misn.setDesc(misn_desc)

      ready = false
      started = false
      substep = 1
      finished = false

      -- Calculate the player's total cargo capacity, including any
      -- that's in use.
      local capacity = player.pilot():cargoFree()
      local cargo_list = player.pilot():cargoList()
      for i = 1, #cargo_list do
         capacity = capacity + cargo_list[i].q
      end

      -- See if the player already has a Cargo Pod equipped. If so,
      -- that implies that the player has already figured out how to
      -- modify ship outfits. In that case, use a lower default cargo
      -- requirement, in case the player did something silly like sell
      -- all their weapons for cargo space.
      local has_pod = false
      local equipped_outfits = player.pilot():outfits("structure")
      for i = 1, #equipped_outfits do
         local o = equipped_outfits[i]
         if o == outfit.get("Small Cargo Pod")
               or o == outfit.get("Medium Cargo Pod")
               or o == outfit.get("Large Cargo Pod") then
            has_pod = true
            break
         end
      end
      if has_pod then
         -- Choose 27 kt (the default cargo capacity of a Llama plus 5),
         -- or the current full cargo capacity, whichever is lower.
         cargo_needed = math.min(27, capacity)
      else
         -- Choose the current full cargo capacity plus a bit more.
         cargo_needed = capacity + 5
      end

      tk.msg("", fmt.f(accept_text,
            {player=player.name(), needed=fmt.number(cargo_needed)}))
      approach()
      land()

      create_osd()

      marker = misn.markerAdd(missys, "low")

      bartender_hook = hook.custom("bartender_mission", "bartender_clue")
      hook.enter("enter")
      hook.land("land")
      hook.load("land")
   else
      misn.finish()
   end
end


function check_ready()
   if not ready then
      return false
   end

   local cargo_free = player.pilot():cargoFree()
   if cargo_free < cargo_needed then
      return false
   end

   local weapons_equipped = #player.pilot():outfits("weapon")
   if weapons_equipped < 1 then
      return false
   end

   return true
end


function create_osd()
   if finished then
      local osd_desc = {
         fmt.f(_("Land on {planet} ({system})"),
            {planet=misplanet, system=missys}),
      }
      misn.osdCreate(misn_title, osd_desc)
   elseif started then
      local osd_desc
      if substep == 1 then
         osd_desc = {
            fmt.f(_("Press {overlaykey} to open your overlay map"),
               {overlaykey=naik.keyGet("overlay")}),
         }
      elseif substep == 2 then
         osd_desc = {
            _("Fly to Asteroid Field indicated on overlay map using Autonav"),
            "\t" .. _("Engage Autonav by right-clicking target location on overlay map")
         }
      else
         osd_desc = {
            _("Mine Gold from asteroids"),
            "\t" .. fmt.f(_("{gathered}/{needed} kt gathered"),
               {gathered=player.pilot():cargoHas("Gold"),
                  needed=fmt.number(cargo_needed)}),
            "\t" .. _("Target an asteroid by left-clicking on it"),
            "\t" .. fmt.f(_("Use {primarykey} and {secondarykey} to fire your weapons and destroy the targeted asteroid"),
               {primarykey=naik.keyGet("primary"),
                  secondarykey=naik.keyGet("secondary")}),
            "\t" .. _("Fly to the location of dropped Gold to collect it"),
            "\t" .. fmt.f(_("If your weapons overheat, engage Active Cooldown by pressing {autobrake_key}"),
               {autobrake_key=naik.keyGet("autobrake")}),
         }
      end
      misn.osdCreate(misn_title, osd_desc)
   elseif check_ready() then
      local osd_desc = {
         fmt.f(_("Fly to {system}"), {system=missys}),
      }
      misn.osdCreate(misn_title, osd_desc)
   else
      ready = false
      local osd_desc = {
         fmt.f(_("Land on {planet} ({system})"),
            {planet=startplanet, system=startsys}),
         fmt.f(_("Equip your ship with a weapon and {needed} kt of cargo capacity, then talk to Ian Structure at the bar"),
            {needed=fmt.number(cargo_needed)}),
         "\t" .. _("Buy needed outfits at the Outfit Shop"),
         "\t" .. _("Equip the outfits to your ship at the Hangar"),
         "\t" .. _("Sell any cargo you're carrying at the Commodity Exchange"),
      }

      misn.osdCreate(misn_title, osd_desc)
      if planet.cur() == startplanet then
         misn.osdActive(2)
      end
   end
end


function approach()
   create_osd()

   local cargo_free = player.pilot():cargoFree()
   if cargo_free < cargo_needed then
      local have_misn_cargo = false
      for i, c in ipairs(player.pilot():cargoList()) do
         if c.q > 0 then
            if c.m then
               have_misn_cargo = true
            else
               tk.msg("", fmt.f(space_needed_havecargo_text,
                     {available=cargo_free, needed=fmt.number(cargo_needed)}))
               return
            end
         end
      end
      if have_misn_cargo then
         tk.msg("", fmt.f(space_needed_havemisn_text,
               {available=cargo_free, needed=fmt.number(cargo_needed)}))
         return
      end

      tk.msg("", fmt.f(space_needed_text,
            {available=cargo_free, needed=fmt.number(cargo_needed)}))
      return
   end

   local weapons_equipped = #player.pilot():outfits("weapon")
   if weapons_equipped < 1 then
      tk.msg("", weapons_needed_text)
      return
   end

   tk.msg("", enough_space_text)

   ready = true
   create_osd()
end


function bartender_clue()
   if planet.cur() == startplanet then
      mh.setBarHint(misn_title, bartender_here_text)
   else
      mh.setBarHint(misn_title,
         fmt.f(bartender_away_text, {planet=startplanet, system=startsys}))
   end
end


function enter()
   create_osd()

   if not check_ready() then
      return
   end

   if started or finished then
      return
   end

   if system.cur() ~= missys then
      return
   end

   hook.rm(bartender_hook)

   player.allowLand(false)
   player.pilot():setNoJump(true)

   hook.rm(timer_hook)
   timer_hook = hook.timer(2, "timer_enter")
end


function timer_enter()
   tk.msg("", fmt.f(overlay_text,
            {player=player.name(), overlaykey=tutGetKey("overlay")}))

   started = true
   create_osd()

   local pos = vec2.new(0, 0)
   mark = system.mrkAdd(_("Asteroid Field"), pos)

   input_hook = hook.input("input", "overlay")
   hook.timer(0.5, "proximity",
         {location=pos, radius=2500, funcname="asteroid_proximity"})
end


function input(inputname, inputpress, arg)
   if not inputpress then
      return
   end

   if inputname ~= arg then
      return
   end

   hook.safe(string.format("safe_%s", arg))
   hook.rm(input_hook)
end


function safe_overlay()
   tk.msg("", autonav_text)

   substep = 2
   create_osd()
end


function asteroid_proximity()
   hook.rm(input_hook)
   system.mrkRm(mark)

   tk.msg("", fmt.f(mining_text,
         {primarykey=tutGetKey("primary"),
            secondarykey=tutGetKey("secondary"),
            needed=fmt.number(cargo_needed)}))

   substep = 3
   create_osd()

   -- Ensure the player has weapons. This should never be needed because
   -- of previous checks, but it's critical that we make absolutely sure
   -- the player has weapons, else they'll be in a softlock state.
   local p = player.pilot()
   if #p:outfits("weapon") <= 0 then
      p:outfitAdd("FL21-U Lumina Gun", 1, true, true)
   end

   hook.timer(0.5, "timer_mining")
   overheat_timer_hook = hook.timer(0.5, "timer_overheat")
end


function timer_mining()
   create_osd()

   if player.pilot():cargoHas("Gold") < cargo_needed then
      hook.timer(0.5, "timer_mining")
      return
   end

   hook.rm(input_hook)
   system.mrkRm(mark)
   hook.rm(overheat_timer_hook)

   finished = true
   player.allowLand(true)
   player.pilot():setNoJump(false)

   tk.msg("", fmt.f(dest_text, {planet=misplanet}))

   create_osd()

   misn.markerMove(marker, missys, misplanet)
end


function timer_overheat()
   local p = player.pilot()
   local overheating = false
   for i = 1, 10 do
      local hmean, hpeak = p:weapsetHeat(i)
      if hpeak >= 0.5 then
         overheating = true
         break
      end
   end
   if not overheating then
      overheat_timer_hook = hook.timer(0.5, "timer_overheat")
      return
   end

   tk.msg("", fmt.f(cooldown_text, {autobrake_key=tutGetKey("autobrake")}))
end


function land()
   create_osd()

   if not started then
      npc = misn.npcAdd("approach", _("Ian Structure"),
            "neutral/unique/youngbusinessman.png",
            _("Ian appears to be reading something on his palmtop."), 1)
      return
   end

   if not finished then
      return
   end

   if planet.cur() ~= misplanet then
      return
   end

   tk.msg("", pay_text)

   -- If the player for some reason decided to dump their Gold, we give
   -- it a pass and just take whatever Gold they still have left.
   local ftonnes = math.min(cargo_needed, player.pilot():cargoHas("Gold"))
   player.pilot():cargoRm("Gold", ftonnes)
   player.pay(credits)

   local log_text = fmt.f(misn_log_text,
         {planet=startplanet, system=startsys, amount=fmt.number(cargo_needed),
            destplanet=misplanet, destsystem=missys})
   mh.addLogEntry(log_text, misn_log_id, misn_log_title)

   misn.finish(true)
end


function abort()
   if system.cur() == missys then
      player.allowLand(true)
      player.pilot():setNoJump(false)
      system.mrkRm(mark)
   end
   misn.finish(false)
end
