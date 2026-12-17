/*
Muzzle of the HVRC.
This turns the "proto-projectile" that is gaining energy from rails into its "finished" form and performs final trajectory alignment changes.
After it leaves this component, the slug will no longer detonate if it passes a non-HVRC-tile.
However it can still fail to fire if it hits something inbetween it leaving the muzzle and it leaving the z level.
Once the slug successfully reaches the z level boarder, it turns into an actual overmap projectile with potentially devastating power.
*/
/obj/machinery/hvrc/muzzle
	name = "HVRC Muzzle"
	desc = "Slug goes out this end if everything went right! Be careful and keep clear of the opening. Heavily armored."
	circuit = /obj/item/circuitboard/hvrc_muzzle
	armor = list("melee" = 100, "bullet" = 95, "laser" = 75, "energy" = 50, "bomb" = 100, "bio" = 100, "rad" = 100, "fire" = 100, "acid" = 100, "stamina" = 100, "overmap_light" = 100, "overmap_medium" = 90, "overmap_heavy" = 75)
	icon_state = "temp_muzzle"
	broken_state = "temp_muzzle_broken"
	CanAtmosPass = ATMOS_PASS_PROC
	CanAtmosPassVertical = ATMOS_PASS_PROC
	explosion_block = EXPLOSION_BLOCK_PROC

/obj/machinery/hvrc/muzzle/hvrc_slug_action(obj/item/projectile/bullet/proto_hvrc/passing_slug)
	. = ..()
	if(!.)
		return
	if(!linked_core)
		detonate_hvrc(passing_slug.stored_power)
	passing_slug.finished = TRUE
	linked_core.firing_cycle_slug_launch(passing_slug)

//Muzzle is atmos-proof and meant to connect cannon room with space.
/obj/machinery/hvrc/muzzle/CanAtmosPass(turf/T)
	return (current_state == HVRC_BROKEN)

/obj/machinery/hvrc/muzzle/GetExplosionBlock()
	return (current_state == BROKEN ? 0 : HVRC_MUZZLE_BLAST_ARMOR)
