/*
TODOS GO HERE (aka: HVRC-WIP):
Emp act: disable for a short while, cause the depowering issues when active + shock. Obviously, very bad if currently firing but thats a 1 in thousands
Add wire power linkage stuff.
Main functionality
Setup circuit boards
Setup techweb
Setup needed components for machinery
Setup repair code
Add tool sounds to multitool realign / repair interactions.
Actually make the capacitors use power when energized and especially when charging a slug
Look at the whole energy -> speed thing since speed seems to be kinda weird.
Revisit zap multiplier -> might be still very big
Transfer of values between proto projectile and real one, ship weapon code integration - DONE
Custom relaying interaction for throwing danger bullet at a hit ship's z level.
Revisit Capacitor code and maybe change it to KW/tick or a different power unit.
Make ONLY the core circuit nonprintable / indestructible.
UI
Sprites. ... --- ...
scream at code
*/

//Turn back all ye who enter here.

//Hmm lets assume something like 100MW charged as base damage for now.. Rails 5, capacitors 1. Base parts, up to x4 from adv parts. Maybe 2 caps for ship designs?
//Delta from the future here, oh lord yeah this will require more number crunching than I like.

// == Projectile Effect Scaling defines ==
#define HVRC_POWER_UNITS_PER_DAMAGE (0.2 MEGA) //0.2 MW / point of damage, for now
#define HVRC_POWER_UNITS_PER_AP (3 MEGA)	//3MW per point of AP for now..
#define HVRC_MIN_PEN_POWER (25 MEGA) //25MW to penetrate
#define HVRC_SPEED_EQUATION(x) (round(CLAMP(12 - (0.837537 * log((0.375504 * x) + 174.207) - 4.32207), 0.1, 12), 0.1)) //Starts at 12 ticks / tile, converges towards 0.1 at ~1GW Aka, this is substracted from the base value. Thank you function equation finder tool.
#define HVRC_OVERMAP_POWER_PER_RANGE (1 MEGA) //1MW per point of range over its base of 10. Intended to end up pretty high.
#define HVRC_OVERMAP_MAX_RANGE 255 //!Range can't get increases past this. For now. Although.......
#define HVRC_MIN_POWER_MEDIUM_DAMAGE (10 MEGA) //10MW min charged to be a medium damtype projectile
#define HVRC_MIN_POWER_HEAVY_DAMAGE (80 MEGA) //80MW min charged to be a heavy projectile

// == Rail and Capacity Cap defines ==
#define HVRC_BASE_MAX_CAPACITOR_CHARGERATE (1 MEGA) //1MW / second max chargerate
#define HVRC_BASE_MAX_CAPACITOR_CHARGE (100 MEGA) //100MW base maxcharge for the moment
#define HVRC_BASE_MAX_RAIL_DISCHARGE (20 MEGA) //20MW maximum discharge per rail base for now.
#define HVRC_MIN_RAIL_DISCHARGE 10000	//!Discharging less than this on a rail counts as rail failure, with the appropriate consequences. HVRC-WIP - integrate.
#define HVRC_ACTIVE_RAIL_POWER_LEAK 1000 //!Active rails leak this much power base per TWO seconds (machine tick).
#define HVRC_ACTIVE_RAIL_POWER_LEAK_EXPONENT 1.05 //!Power leakage increases exponentially by this the longer the rail stays on without firing.
#define HVRC_ACTIVE_RAIL_ZAP_CHANCE 2.5 //!Base chance for an active rail to zap with its leaked power. Doubled if not aligned.
#define RAIL_ZAP_COEFF 0.1 //!Multiplier to how much of the actual applied power is in the zap. Should be small due to us throwing arounds megawatts of energy.
#define RAIL_ZAP_RANGE 4 //!Base range of zaps emitted by rails.

// == HVRC Particle defines ==
#define HVRC_MAX_PARTICLES_PER_TICK 10 //!How many particles per tick does the HVRC generate at most when active?
#define HVRC_PARTICLE_BUILDUP_SPEED 1 //!How fast does particles per tick go up per cycle?
#define HVRC_PARTICLE_BUILDUP_DELAY 5 //!Delay between each buildup increase
#define HVRC_PARTICLE_WINDDOWN_SPEED 2 //!How fast does particles per tick go down per cycle?
#define HVRC_PARTICLE_WINDDOWN_DELAY 5 //!Delay between each buildup decrease

//x = (root(2) * root(y) / root(z)) -- x = wanted existance in ticks, y = pixel distance to pass, z = gravity acceleration. Thank you integrals.
#define HVRC_PARTICLE_TIME_FUNCTION(y, z) (CEILING(((ROOT(1, 2) * ROOT(1, y)) / ROOT(1, z)),1)) //Ratvar ward me from this evil.

// == HVRC status defines ==
#define HVRC_BROKEN 0 //!Broken, needs repairs to be functiona.
#define HVRC_NORMAL 1 //!Inactive, but otherwise fine.
#define HVRC_CHANNELLING 2 //!Currently charged and active. Ready to fire.

// == HVRC defense defines ==
#define HVRC_MUZZLE_BLAST_ARMOR 10 //!The muzzle in particular is reinforced.

// == HVRC setup constraint defines ==
#define HVRC_MAX_CAPACITOR_CORE_DIST 4 //!Maximum distance from any capacitor to the core.

// == Rail Discharge defines ==
#define GENTLE_DISCHARGE 1 //!Rails properly depowered after losing charge due to firing.
#define VIOLENT_DISCHARGE 2 //!Rails improperly discharged by manually releasing charged state without firing.

#define VIOLENT_DISCHARGE_COEFF 0.1 //How much power relative to the total power available in the capacitors do the rails shock with if improperly discharged? Should be low.

// == HVRC machine repair state defines ==
//HVRC-WIP: Implement these defs into actual repair code.
#define HVRC_REPAIR_STAGE_NORMAL 0 //!Not broken.
#define HVRC_REPAIR_STAGE_NEEDS_PLASTEEL 1 //!Stage the device ends up in when broken, needs 5 plasteel applied.
#define HVRC_REPAIR_STAGE_NEEDS_WRENCH 2 //!Next stage, needs wrenching.
#define HVRC_REPAIR_STAGE_NEEDS_WELD 3 //!Next stage, needs welding.
#define HVRC_REPAIR_STAGE_NEEDS_WIRE 4 //!Next stage, needs wiring.
#define HVRC_REPAIR_STAGE_NEEDS_METAL 5 //!Next stage, needs metal (casing).
#define HVRC_REPAIR_STAGE_NEEDS_FINAL_WELD 6 //!Final stage, once more welding. When done, calls repair().

// == Rail-state defines ==
#define RAILSTATE_NONE 0 //!Rail nonfunctional.
#define RAILSTATE_NOMINAL 1 //!Rail operating nominally.
#define RAILSTATE_DIVERGING 2 //!Rail diverging slightly but can get one more shot off.
//Uh oh
#define RAILSTATE_MISALIGNED 3 //!Rail WILL have bad things happen if used.
// ==

/*
Base Type for things HVRC machinery components may have in common.
ALL HVRC-weapon-centric machinery only faces "nosewards" for a ship, aka RIGHT.
*/
/obj/machinery/hvrc
	name = "This shouldn't exist"
	desc = "You have encountered a basetype that people shouldn't be able to see! Uh oh, report this to some coder and/or create a github issue."
	icon = 'nsv13/icons/obj/munitions/hvrc.dmi'
	icon_state = "uhoh"
	max_integrity = 400
	obj_integrity = 400
	use_power = NO_POWER_USE //This runs off its own mechanics and doesn't need the APC.
	anchored = TRUE
	density = TRUE
	processing_flags = START_PROCESSING_MANUALLY
	///Icon state used for the broken machine as these cannot simply desintegrate from damage alone.
	var/broken_state = "uhoh"
	///Current repair state. Used to progress through required repair steps.
	var/repair_stage = HVRC_REPAIR_STAGE_NORMAL
	///Current state
	var/current_state = HVRC_NORMAL
	///Which core is this machine linked to? Cores themselves obviously have no link.
	var/obj/machinery/hvrc/core/linked_core
///Special things that some HVRC machinery might do when linked to its core.
/obj/machinery/hvrc/proc/on_link()
	return

///Special things that some HVRC machinery might do when unlinked from its core (usually forced due to no manual way to do this).
/obj/machinery/hvrc/proc/on_unlink()
	if(current_state == HVRC_CHANNELLING)
		switch_state(HVRC_NORMAL)
	return

///Overrides parent proc!
/obj/machinery/hvrc/obj_destruction(damage_flag)
	icon_state = broken_state
	obj_integrity = max_integrity
	obj_flags |= INDESTRUCTIBLE
	flags_1 |= TESLA_IGNORE_1
	repair_stage = HVRC_REPAIR_STAGE_NEEDS_PLASTEEL
	switch_state(HVRC_BROKEN)
	update_icon()

/obj/machinery/hvrc/Destroy(force)
	if(linked_core)
		linked_core.unlink_all()
	return ..()

///For switching to different which may have secondary effects depending on situation.
/obj/machinery/hvrc/proc/switch_state(switch_to)
	if(current_state == switch_to)
		return FALSE
	current_state = switch_to
	return TRUE

///Called when repairs on a machine are finished after it broke apart.
/obj/machinery/hvrc/proc/repair()
	switch_state(HVRC_NORMAL)
	icon_state = initial(icon_state)
	obj_integrity = max_integrity
	obj_flags &= ~INDESTRUCTIBLE
	flags_1 &= ~TESLA_IGNORE_1
	repair_stage = HVRC_REPAIR_STAGE_NORMAL
	update_icon()

/obj/machinery/hvrc/ex_act(severity, target)
	if((obj_flags & INDESTRUCTIBLE))
		return
	switch(severity)
		if(EXPLODE_DEVASTATE)
			take_damage(5000, BRUTE, "bomb", FALSE)
		if(EXPLODE_HEAVY)
			take_damage(rand(100, 400), BRUTE, "bomb", FALSE)
		if(EXPLODE_LIGHT)
			take_damage(rand(30, 100), BRUTE, "bomb", FALSE)

/obj/machinery/hvrc/proc/hvrc_slug_action(obj/item/projectile/bullet/proto_hvrc/passing_slug)
	if(current_state != HVRC_CHANNELLING || passing_slug.finished)
		detonate_hvrc(passing_slug.stored_power)
		qdel(passing_slug)
		return FALSE
	return TRUE

///If you do bad things, cannon go boom.
/obj/machinery/hvrc/proc/detonate_hvrc(power)
	var/light_radius = CEILING(power / (20 MEGA), 1) + 2
	var/heavy_radius = CEILING(power / (40 MEGA), 1) + 1
	var/devastation_radius = CEILING(power / (80 MEGA), 1)
	explosion(src, devastation_radius, heavy_radius, light_radius, light_radius, ignorecap = TRUE)

/*
TEMP Location for HVRC Boards
Move these somewhere they make more sense later!
*/

/obj/item/circuitboard/hvrc_core

/obj/item/circuitboard/hvrc_core/Destroy(force=FALSE)
	if(force)
		return ..()
	return QDEL_HINT_LETMELIVE

/obj/item/circuitboard/hvrc_rail

/obj/item/circuitboard/hvrc_muzzle

/obj/item/circuitboard/hvrc_capacitor

/obj/item/circuitboard/computer/hvrc_control
