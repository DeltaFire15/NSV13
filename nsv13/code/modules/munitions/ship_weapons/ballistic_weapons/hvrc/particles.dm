/*
HVRC Particle effect(s)
I have no idea how these actually work so bear with me here.
*/
/particles/hvrc_energized_particles
	color = "#173ff055"
	width = 320
	height = 64
	count = 1000
	spawning = 0 //HVRC-WIP: Wind up / down when activated / deactived?
	bound1 = list(-1000, -1000, -1000) //-100, -1000, 0?
	bound2 = list(1000, 1000, 1000) //100, 1000, 0? //HVRC-WIP: Can I use and varchange these to basically go exactly the length of the Cannon?
	gravity = list(0.2, 0) //Relative to power in the gun?
	lifespan = 5 SECONDS
	fade = 0.5 SECONDS
	position = generator("vector", list(16, -16), list(16, 16), NORMAL_RAND)
	velocity = list(0,0)
	scale = generator("vector", list(0.5, 0.5), list(1.0, 1.0), NORMAL_RAND)
	grow = 0 //HVRC-WIP: Try out some stuff here?
	rotation = 0
	spin = 0 //HVRC-WIP: Try out some stuff here?
	drift = 0 //Try out some stuff here?
	icon = 'nsv13/icons/effects/generic_particles.dmi' //HVRC-WIP - testing
	icon_state = "cross"
//HVRC-WIP: Make particles for the HVRC to release when currently channelling.
