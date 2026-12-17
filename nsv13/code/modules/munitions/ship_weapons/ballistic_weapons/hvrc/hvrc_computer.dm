//The HVRC's control computer and related things live in this file.

/*
HVRC Control Computer.
This links directly to the core and controls operation of the HVRC.
Energizing Rails needs to be triggered via this for bridge to be able to fire.
Capacitors and rails can be configured in here (although likely each setting will apply for all machines of its kind that are linked).
Contains various readouts.
*/
/obj/machinery/computer/hvrc_control
	name = "HVRC Control Console"
	desc = "This diminutive console controls all operations of its linked Railcannon via a direct link to its core. For the ship's Tactical operator to be able to fire this weapon, firing readiness and rail charge rgization must first be triggered here."
	circuit = /obj/item/circuitboard/computer/hvrc_control
	///The core, and therefore weapon, this control console is linked to
	var/obj/machinery/hvrc/core/linked_hvrc_core

///Run via the only button that shows up on a console that is linked to a core.
/obj/machinery/computer/hvrc_control/proc/run_linkage()
	if(!linked_hvrc_core)
		return
	if(length(linked_hvrc_core.linked_components))
		say("Error: Core already configured")
		return FALSE
	if(linked_hvrc_core.current_state == HVRC_BROKEN)
		say("Error: Core nonfunctional.")
		return FALSE
	var/turf/handling_turf = get_turf(linked_hvrc_core)
	var/list/found_machinery = list()
	var/railcount = 0
	var/found_muzzle = FALSE
	while(handling_turf)
		handling_turf = get_step(handling_turf, EAST)
		var/obj/machinery/hvrc/link_to = locate() in handling_turf
		//Maybe change this to be a proc on the different hvrc devices instead of an elif chain?
		if(!link_to)
			say("Error: Incomplete linkage chain.")
			return FALSE
		else if(istype(link_to, /obj/machinery/hvrc/core))
			say("Error: Cores cannot link to cores.")
			return FALSE
		else if(istype(link_to, /obj/machinery/hvrc/capacitor))
			say("Error: Capacitors should not be in the cannon's line of fire.")
			return FALSE
		else if(istype(link_to, /obj/machinery/hvrc/rail))
			railcount++
			found_machinery += link_to
		else if(istype(link_to, /obj/machinery/hvrc/muzzle))
			found_muzzle = TRUE
			found_machinery += link_to
			break
	if(railcount < 1 || !found_muzzle)
		say("Error: Missing components detected.")
		return FALSE
	say("HVRC primary system linkage successfully established.")
	linked_hvrc_core.linked_components = found_machinery
	for(var/obj/machinery/hvrc/hvrc_component as anything in found_machinery)
		hvrc_component.linked_core = linked_hvrc_core
		hvrc_component.on_link()
	linked_hvrc_core.primary_linkage_finished = TRUE

/obj/machinery/computer/hvrc_control/multitool_act(mob/living/user, obj/item/I)
	if(!multitool_check_buffer(user, I))
		return FALSE
	. = TRUE
	if(linked_hvrc_core)
		to_chat(user, "<span class='warning'>Console is already linked.</span>")
		return
	var/obj/item/multitool/tool = I
	to_chat(user, "<span class='notice'>Console ID saved to buffer.</span>")
	tool.buffer = src
	return TRUE
