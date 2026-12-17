/*
Rail of the HVRC.
This is the meat of this gun and what makes it so fun.
Slugs pass through this and get charged the more energy is allocated and the more rails are passed.
The firing process can cause discharges and misalignment, which require recalibration via a multitool.
Failure to maintain the rails between firing cycles may lead to consequences.
Need to be energized before firing, which drains capacitor over time at an exponential rate.
Manually cancelling energizing process or running out of power causes discharges and misalignement.
*/
/obj/machinery/hvrc/rail
	name = "HVRC Rail"
	desc = "These Rails make up the main component of a Railcannon, providing velocity (and therefore energy and damage) to a fired slug. Very prone to volatile discharges and misalignment, requiring frequent recalibration."
	circuit = /obj/item/circuitboard/hvrc_rail
	icon_state = "temp_rail"
	broken_state = "temp_rail_broken"
	///Current status of the rail. Deteriorates when charging fired slugs.
	var/rail_status = RAILSTATE_NOMINAL
	///Whats the current state of the overlay? Null if there is currently no overlay.
	var/current_rail_status_overlay = null
	///Determines how much power a rail can use at most, regardless of any settings. Parts determine this. In power units
	var/maximum_discharge = HVRC_BASE_MAX_RAIL_DISCHARGE
	///Is someone currently interacting with this using a multitool?
	var/multitool_interacting = FALSE
	///Current power leak level. Starts at `HVRC_ACTIVE_RAIL_POWER_LEAK` and increases exponentially with `HVRC_ACTIVE_RAIL_POWER_LEAK_EXPONENT`, up to `maximum_discharge`
	var/power_leakage = 0

/obj/machinery/hvrc/rail/Initialize(mapload)
	. = ..()
	update_icon()

/obj/machinery/hvrc/rail/obj_destruction(damage_flag)
	rail_status = RAILSTATE_NONE
	return ..()

// :)
/obj/machinery/hvrc/rail/emag_act()
	. = ..()
	if(CHECK_BITFIELD(obj_flags, EMAGGED))
		return FALSE
	if(current_state == HVRC_CHANNELLING)
		return FALSE
	visible_message("<span class='notice'>[src] beeps strangly.</span>")
	ENABLE_BITFIELD(obj_flags, EMAGGED)
	update_icon()
	return TRUE

/obj/machinery/hvrc/rail/on_link()
	linked_core.linked_rails += src

/obj/machinery/hvrc/rail/on_unlink()
	if(linked_core && current_state == HVRC_CHANNELLING)
		var/zappy = min(linked_core.get_available_power(), maximum_discharge)
		rail_zap(zappy)
		end_processing()
	linked_core.linked_rails -= src
	return ..()

/obj/machinery/hvrc/rail/repair()
	rail_status = RAILSTATE_MISALIGNED //After fixing a completely busted rail you also have to realign it.
	return ..()

/obj/machinery/hvrc/rail/update_icon()
	. = ..()
	if(current_rail_status_overlay)
		cut_overlay(current_rail_status_overlay)
	if(rail_status != RAILSTATE_NONE && CHECK_BITFIELD(obj_flags, EMAGGED))
		add_overlay("temp_state_diverging")
		current_rail_status_overlay = "temp_state_diverging"
	switch(rail_status)
		if(RAILSTATE_NONE)
			current_rail_status_overlay = null
		if(RAILSTATE_NOMINAL)
			add_overlay("temp_state_nominal")
			current_rail_status_overlay = "temp_state_nominal"
		if(RAILSTATE_DIVERGING)
			add_overlay("temp_state_diverging")
			current_rail_status_overlay = "temp_state_diverging"
		if(RAILSTATE_MISALIGNED)
			add_overlay("temp_state_misaligned")
			current_rail_status_overlay = "temp_state_misaligned"

///Checks for high-stress degradation from firing slugs.
/obj/machinery/hvrc/rail/proc/degradation_check(obj/item/projectile/bullet/proto_hvrc/proto_slug, applied_charge)
	switch(rail_status)
		if(RAILSTATE_NONE)
			detonate_hvrc(proto_slug)
			qdel(proto_slug)
			return FALSE
		if(RAILSTATE_NOMINAL)
			var/discharge_prob = 5 + ((CEILING((max(0, applied_charge - (15 MEGA)) / (5 MEGA))**1.1, 1))*2) //You are throwing HOW MUCH power at this thing? HVRC-WIP: Explore formula. Needs to stay exponential with power.
			if(prob(discharge_prob))
				degrade_rail(applied_charge)
			return TRUE
		if(RAILSTATE_DIVERGING)
			degrade_rail(applied_charge)
			return TRUE
		if(RAILSTATE_MISALIGNED)
			rail_zap(proto_slug.stored_power)
			detonate_hvrc(proto_slug)
			qdel(proto_slug)
			return FALSE

///Degrades rail maintenance by one tier.
/obj/machinery/hvrc/rail/proc/degrade_rail(applied_charge, degrade_levels = 1)
	///Power of a possible zap due to degradation, determined by projectile stats.
	var/zap_power = applied_charge * RAIL_ZAP_COEFF
	switch(rail_status)
		if(RAILSTATE_NONE)
			return //Huh?
		if(RAILSTATE_NOMINAL)
			if(degrade_levels == 1)
				rail_status = RAILSTATE_DIVERGING
			else
				rail_status = RAILSTATE_MISALIGNED
			update_icon()
			rail_zap(FLOOR(zap_power / 5, 1))
		if(RAILSTATE_DIVERGING)
			rail_status = RAILSTATE_MISALIGNED
			update_icon()
			rail_zap(zap_power)
		if(RAILSTATE_MISALIGNED)
			rail_zap(zap_power)

/obj/machinery/hvrc/rail/process(delta_time)
	if(!linked_core)
		return //?
	var/zap_prob = rail_status == RAILSTATE_NOMINAL ? HVRC_ACTIVE_RAIL_ZAP_CHANCE : HVRC_ACTIVE_RAIL_ZAP_CHANCE * 2
	if(prob(zap_prob))
		rail_zap(linked_core.use_capacitor_power(power_leakage))
	else
		linked_core.use_capacitor_power(power_leakage)
	power_leakage = min(power_leakage ** HVRC_ACTIVE_RAIL_POWER_LEAK_EXPONENT, maximum_discharge)

/obj/machinery/hvrc/rail/proc/rail_zap(power_level)
	playsound(get_turf(src), 'sound/magic/lightningshock.ogg', 100, 1, extrarange = 5)
	tesla_zap(src, RAIL_ZAP_RANGE, power_level, TESLA_MOB_DAMAGE|TESLA_MOB_STUN|TESLA_HATES_LIVING)

/obj/machinery/hvrc/rail/switch_state(switch_to)
	if(switch_to == current_state)
		return FALSE
	if(switch_to == HVRC_CHANNELLING) //Charging
		power_leakage = HVRC_ACTIVE_RAIL_POWER_LEAK
		begin_processing()
	else if(current_state == HVRC_CHANNELLING) //Discharging
		end_processing()
	return ..()

/obj/machinery/hvrc/rail/hvrc_slug_action(obj/item/projectile/bullet/proto_hvrc/passing_slug)
	. = ..()
	if(!.)
		return
	if(!linked_core)
		detonate_hvrc(passing_slug.stored_power)
		qdel(passing_slug)
		return
	var/available_charge = min(FLOOR(linked_core.total_available_energy * (linked_core.allocated_percentage * 0.01) / length(linked_core.linked_rails), 1), maximum_discharge)
	if(!degradation_check(passing_slug, available_charge))
		return FALSE
	if(!linked_core.use_capacitor_power(available_charge, TRUE))
		detonate_hvrc(passing_slug.stored_power)
		qdel(passing_slug)
		return FALSE
	passing_slug.stored_power += available_charge
	passing_slug.damage = initial(passing_slug.damage) + FLOOR(passing_slug.stored_power / HVRC_POWER_UNITS_PER_DAMAGE, 1)
	passing_slug.armour_penetration = min(FLOOR(passing_slug.stored_power / HVRC_POWER_UNITS_PER_AP, 1), 100)
	if(CHECK_BITFIELD(obj_flags, EMAGGED))
		passing_slug.stored_power = FLOOR(passing_slug.stored_power * 0.5, 1)
		passing_slug.setAngle(-passing_slug.Angle) //:)
	var/new_speed = HVRC_SPEED_EQUATION(passing_slug.stored_power)
	passing_slug.speed = new_speed
	passing_slug.set_pixel_speed(new_speed)
	if(passing_slug.stored_power > HVRC_MIN_PEN_POWER)
		passing_slug.projectile_piercing = ALL
		passing_slug.dismemberment = 200
	return TRUE

/obj/machinery/hvrc/rail/multitool_act(mob/living/user, obj/item/I)
	multitool_interacting = TRUE
	. = TRUE
	//HVRC-WIP: Small minigame? Allow finishing early after half the time? Also should not be this time-intensive, nobody wants to sit in front of a misaligned rail watching doafters.
	switch(rail_status)
		if(RAILSTATE_NONE)
			to_chat(user, "<span class='warning'>Nothing happens, it appears to be broken.</span>")
		if(RAILSTATE_NOMINAL)
			to_chat(user, "<span class='warning'>This rail is already properly aligned")
		if(RAILSTATE_DIVERGING, RAILSTATE_MISALIGNED)
			var/realignment_delay = 3 SECONDS
			var/slowed = FALSE
			if(rail_status == RAILSTATE_MISALIGNED)
				realignment_delay *= 3
				slowed = TRUE
			to_chat(user, "<span class='notice'>You start [slowed ? "slowly " : ""]reconfiguring the [slowed ? "highly" : "slightly"] misaligned rails.</span>")
			if(do_after(user, realignment_delay, target = src))
				if(!(rail_status == RAILSTATE_DIVERGING || rail_status == RAILSTATE_MISALIGNED))
					multitool_interacting = FALSE
					return
				to_chat(user, "<span class='notice'>You successfully realign the rail.</span>")
				rail_status = RAILSTATE_NOMINAL
				update_icon()
			else
				to_chat(user, "<span class='warning>You stopped reconfiguring the rail.</span>")
	multitool_interacting = FALSE
