//This one's handling is WEIRD, so it gets its own file.
//At least it's quite a bit less painful after my weapon datum rework :)

//Weird weapon datum that uses non-ship-weapon-machine items in its weapon list (and is just weird all-around). Caution is advised.
/datum/overmap_ship_weapon/hvrc
	name = "Railcannons"
	miss_chance = 0
	max_miss_distance = 0
	standard_projectile_type = /obj/item/projectile/bullet/hvrc
	burst_size = 1
	fire_delay = 1 SECONDS //If you can afford to burstfire this monster, go ahead, see what happens.
	optimal_range = 50
	select_alert = "<span class='notice'>Linking to Railcannon controls.</span>"
	overmap_firing_sounds = list('nsv13/sound/effects/ship/battleship_gun2.ogg') //HVRC-WIP: fire sound - going to be weird routing-wise too.
	overmap_select_sound = 'nsv13/sound/effects/ship/mac_ready.ogg' //HVRC-WIP: select sound.
	screen_shake = 2
	ai_fire_delay = 19 SECONDS //Simulates recharge & weapon maintenance.
	weapon_aim_flags = OSW_FORWARD_AIMING_BEAM
	//weapon_facing_flags = OSW_FACING_FRONT HVRC-WIP: Facing omitted so you can click anywhere, since it WILL go forward anyways. An AI version should use a subtype with this set.
	weapon_firing_flags = OSW_ALWAYS_FIRES_FORWARD
	firing_arc = 5
	sort_priority = 42

///This is called when a proto-slug reaches the end of a map-z, and subsequently fires a 'real' overmap projectile, inheriting charge from the proto-slug.
/datum/overmap_ship_weapon/hvrc/proc/transmute_true_projectile(obj/item/projectile/bullet/proto_hvrc/proto_slug)
	var/slug_power = proto_slug.stored_power
	var/slug_speed = HVRC_SPEED_EQUATION(slug_power)
	var/obj/item/projectile/bullet/hvrc/true_slug = linked_overmap.fire_projectile(proto_slug.true_projectile_type, proto_slug.preserved_target, firing_flags = weapon_firing_flags, ai_aim = FALSE, miss_chance = 0, max_miss_distance = 0, projectile_speed = slug_speed)
	true_slug.damage = initial(true_slug.damage) + FLOOR(slug_power / HVRC_POWER_UNITS_PER_DAMAGE, 1)
	true_slug.armour_penetration = min(FLOOR(slug_power / HVRC_POWER_UNITS_PER_AP, 1), 100)
	if(slug_power > HVRC_MIN_PEN_POWER)
		true_slug.projectile_piercing = ALL
		true_slug.dismemberment = 200 //:3 - Also HVRC-WIP: Mirror these things into the relayed projectile - maybe add a new on_relayed() proc.
	true_slug.range = min(HVRC_OVERMAP_MAX_RANGE, round(initial(true_slug.range) + (slug_power / HVRC_OVERMAP_POWER_PER_RANGE),1))
	switch(slug_power)
		if(HVRC_MIN_POWER_HEAVY_DAMAGE to INFINITY)
			true_slug.flag = "overmap_heavy"
		if(HVRC_MIN_POWER_MEDIUM_DAMAGE to HVRC_MIN_POWER_HEAVY_DAMAGE)
			true_slug.flag = "overmap_medium"
		else
			true_slug.flag = "overmap_light"
	if(slug_power > HVRC_MIN_POWER_HEAVY_DAMAGE)
		linked_overmap.shake_everyone(0.25) //Feedback you have a GOOD slug.
	//HVRC-WIP - Play actual firing sound here


//Override - Nonstandard weapon list content type.
/datum/overmap_ship_weapon/hvrc/get_physical_max_ammo()
	. = 0
	for(var/obj/machinery/hvrc/core/hvrc_core in weapons["all"])
		. += 1

//Override - Nonstandard weapon list content type.
/datum/overmap_ship_weapon/hvrc/get_physical_ammo()
	. = 0
	for(var/obj/machinery/hvrc/core/hvrc_core in weapons["all"])
		if(!hvrc_core.loaded_slug)
			continue
		. += 1

//Override - nonstandard weapon type.
/datum/overmap_ship_weapon/hvrc/link_physical_weapon(weapon)
	var/obj/machinery/hvrc/core/physical_weapon = weapon
	weapons["all"] |= physical_weapon
	physical_weapon.linked_overmap_ship_weapon = src

//Override - nonstandard weapon type.
/datum/overmap_ship_weapon/hvrc/unlink_physical_weapon(weapon, bypass_delete_on_last_weapon = FALSE)
	var/obj/machinery/hvrc/core/physical_weapon = weapon
	weapons["all"] -= physical_weapon
	weapons["loaded"] -= physical_weapon
	physical_weapon.linked_overmap_ship_weapon = null
	if(delete_if_last_weapon_removed && !bypass_delete_on_last_weapon && !length(weapons["all"]))
		unlink_and_delete_weapon() //I could just call qdel but this is cleaner to read.

//HVRC-WIP: Also needs to handle being marked loaded and unloaded - add proc for this, if core working & has a slug -> ready.

//Override - nonstandard weapon type. Doesn't do ammo filter support.
/datum/overmap_ship_weapon/hvrc/can_fire_physical(atom/target, list/inplace_report)
	if(!length(weapons["loaded"]))
		if(inplace_report)
			inplace_report[1] = "Error - No ready weapons in control group. ([src])"
		return FALSE
	for(var/obj/machinery/hvrc/core/physical_weapon in weapons["loaded"])
		if(!physical_weapon.can_fire(target, minimum_ammo_per_physical_gun))
			continue
		return TRUE //We have at least one weapon that can fire.
	if(inplace_report)
		inplace_report[1] = "Error - no weapon in control group ready to fire. ([src])"
	return FALSE

//Override - nonstandard weapon type. Doesn't do ammo filter support.
/datum/overmap_ship_weapon/hvrc/fire_physical(atom/target, mob/living/firer, ai_aim = FALSE)
	var/fire_count = burst_size
	for(var/obj/machinery/hvrc/core/firing_weapon in weapons["loaded"])
		if(!firing_weapon.can_fire(target, minimum_ammo_per_physical_gun))
			continue
		var/this_burst = min(burst_size, 1) //HVRC-WIP - Support for burst fire with get_ammo() proc, later.
		if(fire_count == burst_size)
			firing_weapon.fire(target, this_burst)
		else //Create illusion of consistent burst. I am keeping this despite the base weapon having 1 for truly evil subtypes.
			addtimer(CALLBACK(firing_weapon, TYPE_PROC_REF(/obj/machinery/hvrc/core, fire), target, this_burst), (burst_fire_delay * (burst_size - fire_count)))
		fire_count -= this_burst
		if(fire_count <= 0)
			break
	return burst_size - fire_count
