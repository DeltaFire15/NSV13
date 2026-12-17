/*
Core of the HVRC.
Handles linkages, is where the shell is loaded, is what has the actual linkage to the ship weapon part of this gun (If I need that?)
Circuit board indestructible and cannot be printed without admin intervention or possibly some very good luck.
*/
/obj/machinery/hvrc/core
	name = "HVRC Core"
	desc = "The Core of an High Velocity Railcannon. This controls linkage of its constituent parts, aswell as holds the slug prior to firing."
	circuit = /obj/item/circuitboard/hvrc_core
	icon_state = "temp_core"
	broken_state = "temp_core_broken"
	///Which HVRC parts are linked to this core? Generally, an HVRC requires a Core, a Control Console, a muzzle, at least one rail and at least one capacitor bank.
	var/list/linked_components = list()
	///List of linked Rails. Going to need them a lot so no sushi.
	var/list/linked_rails = list()
	///List of linked Capacitors. Likewise, going to need them a lot so they get their own list.
	var/list/linked_capacitors = list()
	///The control console for this HVRC. A HVRC can only have one control console at a time. These can also break normally as with all consoles.
	var/obj/machinery/computer/hvrc_control/hvrc_control
	///Checks whether the console-intiated linkage is finished, after that is done linking capacitors is permitted.
	var/primary_linkage_finished = FALSE


	/*HVRC-WIP:
		Adjust the Following. Controls should be: Maximum power per rail; Maximum percentage [of capacitor state at fire] per Rail.
		Also add a minimum power requirement per Rail visit - like.. 10000, for more "fun"
	*/

	///How much energy did all capacitors together have available at the time of firing?
	var/total_available_energy = 0
	///Console controlled, how high of a percentage of capacitor energy does each shot have available?
	var/allocated_percentage = 0
	///The currently loaded railcannon slug, if any.
	var/obj/item/ship_weapon/ammunition/hvrc/loaded_slug
	///The ship weapon this is linked to.
	var/datum/overmap_ship_weapon/hvrc/linked_overmap_ship_weapon
	///Determines the weapon type this links to. Should be one of the special hvrc datums since this one is implemented very differently.
	var/weapon_datum_type = /datum/overmap_ship_weapon/hvrc
	///Linked overmap
	var/obj/structure/overmap/linked_overmap
	///HVRC particles which have emission triggered when energized and disabled when deenergized.
	var/obj/effect/abstract/particle_holder/hvrc_particle_holder

/obj/machinery/hvrc/core/switch_state(switch_to)
	var/was_charged = (current_state == HVRC_CHANNELLING ? TRUE : FALSE)
	. = ..()
	if(!.)
		return //Make sure we return if the state is still the same.
	if(was_charged)
		stop_channelling_particles()
		if(switch_to == HVRC_BROKEN)
			discharge_system(VIOLENT_DISCHARGE, 2)
	else if(switch_to == HVRC_CHANNELLING)
		start_channelling_particles()

///Starts emitting particles to make the HVRC look cooler (and also to notify that it is channelling). Winds up over time to their max count.
/obj/machinery/hvrc/core/proc/start_channelling_particles()
	set waitfor = FALSE
	var/particles/hvrc_energized_particles/linked_particles = hvrc_particle_holder.particles
	if(!linked_particles)
		CRASH("For some reason the attached particles meant to be on a HVRC were missing.")
	var/noncapacitor_component_count = 0
	for(var/obj/machinery/hvrc/hvrc_machine as anything in linked_components)
		if(istype(hvrc_machine, /obj/machinery/hvrc/capacitor))
			continue
		noncapacitor_component_count++
	//HVRC-WIP: This curremtly isn't working as expected. Check on this stuff and see how you make them disappear properly. Oh wait it's SECONDS the TIME!! - need to do integral solving.
	linked_particles.width = min(32*(noncapacitor_component_count*2+1), 640) //I don't know how big I can make these without causing potatoes to explode so I'll cap it at 20 tiles of HVRC for safety
	var/distance_to_pass = 32*noncapacitor_component_count
	var/particle_acceleration = 0.2 //HVRC-WIP: Make this dependant on power level!
	linked_particles.gravity = list(particle_acceleration, 0)
	linked_particles.lifespan = HVRC_PARTICLE_TIME_FUNCTION(distance_to_pass, particle_acceleration)
	while(TRUE)
		if(QDELETED(src))
			return
		if(current_state != HVRC_CHANNELLING)
			return
		var/new_spawning = min(linked_particles.spawning + HVRC_PARTICLE_BUILDUP_SPEED, HVRC_MAX_PARTICLES_PER_TICK)
		if(linked_particles.spawning == new_spawning)
			return
		linked_particles.spawning = new_spawning
		sleep(HVRC_PARTICLE_BUILDUP_DELAY) //HVRC-WIP: Play around with buildup change per tick.

///Winds down current particle emissions towards 0 over time, to signify the Railcannon shutting down.
/obj/machinery/hvrc/core/proc/stop_channelling_particles()
	set waitfor = FALSE
	var/particles/hvrc_energized_particles/linked_particles = hvrc_particle_holder.particles
	if(!linked_particles)
		CRASH("For some reason the attached particles meant to be on a HVRC were missing.")
	while(TRUE)
		if(QDELETED(src))
			return
		if(current_state == HVRC_CHANNELLING)
			return
		var/new_spawning = max(linked_particles.spawning - HVRC_PARTICLE_WINDDOWN_SPEED, 0)
		if(linked_particles.spawning == new_spawning)
			return
		linked_particles.spawning = new_spawning
		sleep(HVRC_PARTICLE_WINDDOWN_DELAY) //HVRC-WIP: Play around with winddown discharge per tick.

/**
 * Uses power from capacitors linked to the core.
 * * Args:
 * * * amount: How much power is to be used.
 * * * soft_limit: If true, it will also accept less power than amount if it's bigger than zero.
 * * Returns:
 * * * power used, 0 if failed.
**/
/obj/machinery/hvrc/core/proc/use_capacitor_power(amount, soft_limit = FALSE)
	var/total_capacitor_power = get_available_power()
	if(!total_capacitor_power || (!soft_limit && total_capacitor_power < amount))
		if(current_state == HVRC_CHANNELLING)
			discharge_system(VIOLENT_DISCHARGE, 2)
		return FALSE
	if(!amount) //huh??
		return FALSE
	var/list/functional_capacitors = list()
	for(var/obj/machinery/hvrc/capacitor/hvrc_capacitor as anything in linked_capacitors)
		if(hvrc_capacitor.current_state == HVRC_BROKEN)
			continue
		functional_capacitors += hvrc_capacitor

	var/total_use = min(amount, total_capacitor_power)
	var/remaining_use = total_use
	var/leftover_use = 0
	//try to use power equally spread over capacitors first.
	for(var/i = 1; i <= length(functional_capacitors); i++)
		var/drain = 0
		if(i != length(functional_capacitors))
			drain = FLOOR(total_use / length(functional_capacitors), 1)
			remaining_use -= drain
		else
			drain = remaining_use
		var/obj/machinery/hvrc/capacitor/hvrc_capacitor = functional_capacitors[i]
		leftover_use += max(0, (drain - hvrc_capacitor.use_stored_power(drain)))

	//Just go in line for any leftover needed use.
	if(leftover_use)
		for(var/obj/machinery/hvrc/capacitor/hvrc_capacitor as anything in functional_capacitors)
			leftover_use -= hvrc_capacitor.use_stored_power(leftover_use)
			if(leftover_use <= 0)
				break


	return min(total_capacitor_power, amount)

/obj/machinery/hvrc/core/Initialize(mapload)
	. = ..()
	if(!mapload)
		link_to_overmap()
	else
		addtimer(CALLBACK(src, .proc/link_to_overmap), 15 SECONDS)
	hvrc_particle_holder = new(src, /particles/hvrc_energized_particles)

/obj/machinery/hvrc/core/Destroy()
	if(linked_overmap_ship_weapon)
		linked_overmap_ship_weapon.unlink_physical_weapon(src)
	if(primary_linkage_finished)
		unlink_all()
	if(loaded_slug)
		QDEL_NULL(loaded_slug)
	linked_components = null
	linked_overmap = null
	linked_rails = null
	linked_capacitors = null
	if(hvrc_particle_holder)
		QDEL_NULL(hvrc_particle_holder)
	return ..()

/**
 * Links the HVRC core to a ship and its weapon datums. Snowflake proc due to the original expecting a weapon machine.
 * * Functionally identitical to the standard version of the proc (`/overmap/add_weapon()`)
 **/
/obj/machinery/hvrc/core/proc/link_to_overmap()
	linked_overmap = get_overmap()
	if(!linked_overmap)
		return
	if(!linked_overmap.weapon_addition_allowed)
		return
	if(linked_overmap_ship_weapon)
		return //Should never happen but.. well.
	for(var/datum/overmap_ship_weapon/ship_weapon_datum in linked_overmap.overmap_weapon_datums)
		if(ship_weapon_datum.type != weapon_datum_type)
			continue
		ship_weapon_datum.link_physical_weapon(src)
		return

	/*
	We have reached the end,
	there was no proper weapon for us -
	Thus, create one from nothing.
	*/

	var/datum/overmap_ship_weapon/new_weapon = new weapon_datum_type(src)
	new_weapon.link_physical_weapon(src)
	new_weapon.delete_if_last_weapon_removed = TRUE //Lets not keep unneeded at-runtime created guns around to prevent clutter.

///Is called when the projectile successfully leaves the muzzle of the Railcannon and powers down the rails.
/obj/machinery/hvrc/core/proc/firing_cycle_slug_launch(obj/item/projectile/bullet/proto_hvrc/fired_slug)
	discharge_system(GENTLE_DISCHARGE)
	if(fired_slug.stored_power >= HVRC_MIN_POWER_HEAVY_DAMAGE)
		linked_overmap?.shake_everyone(0.25) //Feedback you have a GOOD slug.
		//HVRC-WIP: Play fire sound when it exists.

///Is called when the projectile successfully reaches the end of the z level and is turned into a true overmap projectile.
/obj/machinery/hvrc/core/proc/complete_firing_cycle(obj/item/projectile/bullet/proto_hvrc/fired_slug)
	if(!linked_overmap_ship_weapon)
		return //Guh?
	linked_overmap_ship_weapon.transmute_true_projectile(fired_slug)

///Is called when the projectile doesn't reach the end of the z level for whichever reason, e.g. hitting something.
/obj/machinery/hvrc/core/proc/fail_firing_cycle(obj/item/projectile/bullet/proto_hvrc/fired_slug)
	//HVRC-WIP:Just cancel fire here and discharge rails.
	discharge_system(GENTLE_DISCHARGE)

/obj/machinery/hvrc/core/proc/charge_system()
	if(current_state != HVRC_NORMAL)
		return FALSE
	if(!get_available_power())
		return FALSE
	if(!primary_linkage_finished)
		return FALSE
	switch_state(HVRC_CHANNELLING)
	for(var/obj/machinery/hvrc/hvrc_machine as anything in linked_components)
		hvrc_machine.switch_state(HVRC_CHANNELLING)
	return TRUE

/**
 * Discharges the HVRC system. Sets all active machines to inactive.
 * Args:
 * * discharge_type: either GENTLE_DISCHARGE or VIOLENT_DISCHARGE
 * * penalty: Used with VIOLENT_DISCHARGE to determine amount of levels rails degrade. 1 or 2. Default 1.
 */
/obj/machinery/hvrc/core/proc/discharge_system(discharge_type, penalty = 1)
	if(current_state == HVRC_CHANNELLING)
		switch_state(HVRC_NORMAL)
	var/available_power = get_available_power()
	for(var/obj/machinery/hvrc/hvrc_machine as anything in linked_components)
		if(hvrc_machine.current_state != HVRC_CHANNELLING)
			continue
		hvrc_machine.switch_state(HVRC_NORMAL)
		if(discharge_type != VIOLENT_DISCHARGE)
			continue
		if(istype(hvrc_machine, /obj/machinery/hvrc/rail))
			var/obj/machinery/hvrc/rail/hvrc_rail = hvrc_machine
			hvrc_rail.degrade_rail(min(hvrc_rail.maximum_discharge, FLOOR(available_power * VIOLENT_DISCHARGE_COEFF, 1)), penalty)


///The actual fire proc for the proto shell
/obj/machinery/hvrc/core/proc/fire_proto_slug(target)
	if(!loaded_slug || !primary_linkage_finished || current_state != HVRC_CHANNELLING)
		return FALSE
	//prefire_acquire_values() //HVRC-WIP - see if this is good this way. Doing ACQ in the canfire checks might make burstfiring easier.
	if(!length(linked_rails) || !total_available_energy || !allocated_percentage)
		return FALSE
	var/proto_slug_type = loaded_slug.projectile_type
	var/obj/item/projectile/bullet/proto_hvrc/proto_hvrc = new proto_slug_type(get_turf(src))
	proto_hvrc.linked_hvrc_core = src
	proto_hvrc.preserved_target = target
	/*
	var/pseudo_target = get_step(src, EAST)
	proto_proto_hvrc.preparePixelProjectile(pseudo_target, src)
	*/
	proto_hvrc.fire(90)
	QDEL_NULL(loaded_slug)
	linked_overmap_ship_weapon?.mark_physical_weapon_unloaded(src)
	return TRUE

/**
 * Checks if the weapon is able to fire the given number of shots.
 * Needs to have a slug loaded, be linked, currently have its rails charged, and sensible power values / settings.
 * Also in the future will check for multi-slug rails.
 */
/obj/machinery/hvrc/core/proc/can_fire(atom/target, shots = linked_overmap_ship_weapon.burst_size)
	if(!loaded_slug || !primary_linkage_finished || current_state != HVRC_CHANNELLING) //Are we ready?
		return FALSE
	prefire_acquire_values()
	if(!length(linked_rails) || !total_available_energy || !allocated_percentage)
		return FALSE
	if(1 < shots) //HVRC-WIP / TEMP - Burstfire Rail Support
		return FALSE
	return TRUE

/**
 * Fires the Rail and creates a pretend-projectile that builds up charge.
 * * Returns TRUE if a Proto-Slug is created. The actual overmap projectile is created if said slug successfully exits the map.
 */
/obj/machinery/hvrc/core/proc/fire(atom/target, shots = linked_overmap_ship_weapon.burst_size, manual = TRUE)
	//Fun fact: set [waitfor, etc] is special, and is inherited by child procs even if they do not call parent!
	set waitfor = FALSE //As to not hold up any feedback messages.

	if(can_fire(target, shots))
		for(var/i = 0, i < shots, i++)
			. = TRUE //waitfor = FALSE early return returns the current . value at the time of sleeping, so this makes it return the correct value for burst fire weapons.
			fire_proto_slug(target)
			if(shots > 1)
				sleep(linked_overmap_ship_weapon.burst_fire_delay)
		return TRUE
	return FALSE

///testing proc for the proto shell firing. DEBUG ONLY. HVRC-WIP remove when done.
/obj/machinery/hvrc/core/proc/proto_proto_fire()
	if(!loaded_slug)
		message_admins("No slug")
		return
	if(!primary_linkage_finished)
		message_admins("Bruh")
		return
	prefire_acquire_values()
	if(!length(linked_rails))
		message_admins("My man, there's no rails.")
		return
	if(!total_available_energy)
		message_admins("No power.")
		return
	if(!allocated_percentage)
		message_admins("At least allocate some power?")
		return
	current_state = HVRC_CHANNELLING //Should be done from console prefire, remember?
	for(var/obj/machinery/hvrc/linked_machine as anything in linked_components)
		linked_machine.current_state = HVRC_CHANNELLING
	var/proto_proto_slug_type = loaded_slug.projectile_type
	var/obj/item/projectile/bullet/proto_hvrc/proto_proto_hvrc = new proto_proto_slug_type(get_turf(src))
	proto_proto_hvrc.linked_hvrc_core = src
	/*
	var/pseudo_target = get_step(src, EAST)
	proto_proto_hvrc.preparePixelProjectile(pseudo_target, src)
	*/
	proto_proto_hvrc.fire(90)
	QDEL_NULL(loaded_slug)
	message_admins("Woo fired, testing time!")

/obj/machinery/hvrc/core/attackby(obj/item/I, mob/living/user, params)
	if(!linked_overmap)
		link_to_overmap()
	if(current_state == HVRC_CHANNELLING)
		to_chat(user, "<span class='warning'>Its rails are currently charged, you probably shouldn't touch it!</span>")
		return
	if(istype(I, /obj/item/ship_weapon/ammunition/hvrc))
		if(loaded_slug)
			to_chat(user, "<span class='warning'>There is already a slug loaded!</span>")
			return
		to_chat(user, "<span class='notice'>You begin loading [I] into [src].</span>")
		if(!do_after(user, 2 SECONDS, target=src))
			return
		if(loaded_slug || current_state == HVRC_CHANNELLING)
			return //bad
		//HVRC-WIP - add reload sound.
		I.forceMove(src)
		loaded_slug = I
		to_chat(user, "<span class='notice'>You load [I] into [src].</span>")
		linked_overmap_ship_weapon?.mark_physical_weapon_loaded(src)
		return TRUE
	return ..()


/obj/machinery/hvrc/core/proc/unlink_all()
	if(hvrc_control)
		hvrc_control.linked_hvrc_core = null
		hvrc_control = null
	for(var/obj/machinery/hvrc/hvrc_machine as anything in linked_components)
		hvrc_machine.on_unlink()
		hvrc_machine.linked_core = null
	linked_components.Cut()


/obj/machinery/hvrc/core/proc/prefire_acquire_values()
	total_available_energy = get_available_power()

/obj/machinery/hvrc/core/proc/get_available_power()
	. = 0
	for(var/obj/machinery/hvrc/capacitor/hvrc_capacitor as anything in linked_capacitors)
		if(hvrc_capacitor.current_state == HVRC_BROKEN)
			continue
		. += hvrc_capacitor.stored_charge

/obj/machinery/hvrc/core/multitool_act(mob/living/user, obj/item/I)
	if(!multitool_check_buffer(user, I))
		return FALSE
	. = TRUE
	var/obj/item/multitool/tool = I
	if(QDELETED(tool.buffer))
		to_chat(user, "<span class='warning'>No buffer detected. Non-rail machines are linked to the core via their link, not the opposite.</span>")
		return
	if(istype(tool.buffer, /obj/machinery/computer/hvrc_control))
		var/obj/machinery/computer/hvrc_control/control_cast = tool.buffer
		if(control_cast.linked_hvrc_core)
			to_chat(user, "<span class='warning'>Buffered control console already linked to a core!</span>")
			return
		if(hvrc_control)
			to_chat(user, "<span class='warning'>This core is already linked to a control console!</span>")
			return
		hvrc_control = control_cast
		control_cast.linked_hvrc_core = src
		to_chat(user, "<span class='notice'>Control console linkage successful.</span>")
		tool.buffer = null
		return TRUE
	if(!istype(tool.buffer, /obj/machinery/hvrc))
		to_chat(user, "<span class='warning'>Invalid buffer type!</span>")
		return
	if(!primary_linkage_finished)
		to_chat(user, "<span class='warning'>Secondary components can only be linked after primary linkage has been intiated on the control console.</span>")
		return
	var/obj/machinery/hvrc/hvrc_buffer = tool.buffer
	if(hvrc_buffer.linked_core)
		to_chat(user, "<span class='warning'>Buffered machine is already linked to a core.</span>")
		return
	if(get_dist(src, hvrc_buffer) > HVRC_MAX_CAPACITOR_CORE_DIST)
		to_chat(user, "span class='warning'Capacitor too far from core! Maximum: [HVRC_MAX_CAPACITOR_CORE_DIST].")
		return
	hvrc_buffer.linked_core = src
	linked_components += hvrc_buffer
	hvrc_buffer.on_link()
	to_chat(user, "<span class='notice'>Secondary component successfully linked.</span>")
	tool.buffer = null
	return TRUE
