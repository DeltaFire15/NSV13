/*
Capacitor of the HVRC.
These things take power from the power grid (directly via wire) and store it, which is then expended when energizing rails (over time) and in a big burst when firing (which the rails transfer into energy for the slug)
Controlled via the HVRC Console.
*/
/obj/machinery/hvrc/capacitor
	name = "HVRC Capacitor"
	desc = "These capacitors, which may or may not be jury-rigged SMES units, store tremendous amounts of energy which is then channelled into the rails, and therefore slug, during the firing process of the Railcannon. Charged via direct power grid linkage."
	icon_state = "uhoh" //I'll probably just use an SMES state with some jury-rigging like a charge meter..
	circuit = /obj/item/circuitboard/hvrc_capacitor
	processing_flags = START_PROCESSING_ON_INIT
	///Maximum charge in power units
	var/maximum_charge = HVRC_BASE_MAX_CAPACITOR_CHARGE
	///Current stored charge in power units
	var/stored_charge = 0
	///Maximum charge rate in power units / machinery tick
	var/max_charge_rate = HVRC_BASE_MAX_CAPACITOR_CHARGERATE
	///Current defined charge rate in power units / machinery tick
	var/current_charge_rate = 0

/obj/machinery/hvrc/capacitor/on_link()
	linked_core.linked_capacitors += src

/obj/machinery/hvrc/capacitor/on_unlink()
	linked_core.linked_capacitors -= src
	return ..()

///Tries to use power from the capacitor. Returns amount it managed to use.
/obj/machinery/hvrc/capacitor/proc/use_stored_power(amount)
	var/used_power = min(stored_charge, amount)
	stored_charge -= used_power
	return used_power

/obj/machinery/hvrc/capacitor/multitool_act(mob/living/user, obj/item/I)
	if(!multitool_check_buffer(user, I))
		return FALSE
	. = TRUE
	if(linked_core)
		to_chat(user, "<span class='warning'>Capacitor is already linked.</span>")
		return
	var/obj/item/multitool/tool = I
	to_chat(user, "<span class='notice'>Capacitor ID saved to buffer.</span>")
	tool.buffer = src

/obj/machinery/hvrc/capacitor/process(delta_time)
	if(current_state == HVRC_BROKEN || current_state == HVRC_CHANNELLING) //Does not charge if running an active rail or broken.
		return
	var/turf/T = get_turf(src)
	var/obj/structure/cable/cable = T.get_cable_node()
	if(!cable?.powernet)
		return
	var/datum/powernet/powernet = cable.powernet
	var/actual_use = min(CLAMP(powernet.avail-powernet.load, 0, powernet.avail), current_charge_rate, maximum_charge - stored_charge)
	if(actual_use)
		powernet.load += actual_use
		stored_charge += actual_use

/obj/machinery/hvrc/capacitor/examine(mob/user)
	. = ..()
	var/turf/T = get_turf(src)
	var/obj/structure/cable/cable = T.get_cable_node()
	if(!cable?.powernet)
		. += "[src] is currently not connected to a powernet!"
	if(!linked_core)
		. += "[src] is currently not connected to a weapon core!"
	. += "Local charge: [stored_charge MEGAWATTS] megawatts."
