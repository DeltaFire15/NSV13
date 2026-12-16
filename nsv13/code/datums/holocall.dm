/obj/item/disk/holodisk/hammerhead_cryo
	name = "Engineering Audit Log HH-593"
	desc = "A holodisk containing a recording of a work order being carried out during servicing."
	preset_image_type = /datum/preset_holoimage/engineer
	preset_record_text = {"
	NAME Almayer Gervais
	DELAY 10
	SAY So tell me, why are we dumping a load of stasis beds in the dormitories?
	DELAY 20
	PRESET /datum/preset_holoimage/engineer/ce/rig
	NAME Oscar Leonidas
	SAY Why does NT do anything strange, they've probably hit some kinda delay in a project.
	DELAY 10
	SAY And instead of admitting they made a mistake, they ship something. Even if it's wildly off spec.
	DELAY 20
	NAME Almayer Gervais
	PRESET /datum/preset_holoimage/engineer/rig
	SAY Sounds pretty scummy.
	DELAY 5
	SAY Oh well, work orders are work orders, we got them all hooked up?
	PRESET /datum/preset_holoimage/engineer/ce/rig
	NAME Oscar Leonidas
	SAY Yeah they're all set, Next up's uh... Something about a transit tube?
	DELAY 15
	SAY Ah who cares, Let's get moving
	DELAY 20
	PRESET /datum/preset_holoimage/corgi
	NAME Burst Data
	LANGUAGE /datum/language/machine
	SAY START NTINTEL METADATA
	SAY RECORDED 12-17-0000
	SAY SECURITY CLASS UNCLASSIFIED
	SAY END NTINTEL METADATA
"}

/obj/item/disk/holodisk/enterprise_log
	name = "SGC Enterprise Audit Log CV-9654"
	desc = "It has a large label on it reading 'CLASSIFIED' underneath a symbol of a large sun surrounded by wings."
	preset_image_type = /datum/preset_holoimage/engineer
	preset_record_text = {"
	NAME Joshua Griggs
	DELAY 10
	SAY You got a minute? I need a hand removing this circuit. Damn thing's stuck
	DELAY 20
	PRESET /datum/preset_holoimage/engineer/ce/rig
	NAME Stewart Caltrone
	SAY Try a screwdriver.
	DELAY 20
	NAME Joshua Griggs
	PRESET /datum/preset_holoimage/engineer
	SAY Thanks. So why are we stripping out these shield relays anyway?
	DELAY 20
	PRESET /datum/preset_holoimage/engineer/ce/rig
	NAME Stewart Caltrone
	SAY Quiet down airman. That's classified. But I'll tell you something... I wouldn't trust a Nanotrasen crew with more complicated than a paperclip.
	DELAY 20
	NAME Joshua Griggs
	PRESET /datum/preset_holoimage/engineer
	SAY That's true...but don't you think it's a little dishonest how we're hiding this from them?
	DELAY 20
	PRESET /datum/preset_holoimage/engineer/ce/rig
	NAME Stewart Caltrone
	SAY It's a need to know basis. Central is lending them this ship on humanitarian grounds and nothing more. To be honest, the Syndicate have only openly declared hostilities towards Nanotrasen, not us. This isn't really a SolGov problem at all.
	DELAY 20
	NAME Joshua Griggs
	PRESET /datum/preset_holoimage/engineer
	SAY I guess. Just doesn't sit right with me. I just hope that whichever crew that ends up inheriting this ship takes good care of it.
	DELAY 20
	PRESET /datum/preset_holoimage/captain
	NAME Dayton Lux
	SAY Airmen, you've got a job to do. Cut the chatter and move down to frame 5 J-7, the supervisor wants to see you.
	DELAY 20
	NAME Joshua Griggs
	PRESET /datum/preset_holoimage/engineer
	SAY Sir yes sir!
	DELAY 20
	SAY START METADATA
	SAY RECORDED 12-17-0000
	SAY SECURITY CLASS: CLASSIFIED
	SAY END METADATA
"}

/obj/item/disk/holodisk/enterprise_log/two
	name = "SGC Enterprise Audit Log CV-9658"
	desc = "A diskette with a symbol of a large sun surrounded by wings. A date has been hastily scrawled onto it with a permanent marker."
	preset_image_type = /datum/preset_holoimage/researcher
	preset_record_text = {"
	NAME Stewart Lance
	DELAY 20
	SAY So..you hear about NT's new Hammerhead class of ships?
	DELAY 20
	PRESET /datum/preset_holoimage/engineer
	NAME Joshua Griggs
	SAY I heard that they're big. What of it?
	DELAY 20
	PRESET /datum/preset_holoimage/researcher
	NAME Stewart Lance
	SAY Y'know, the ones that replaced their godawful Aegis class...
	DELAY 20
	PRESET /datum/preset_holoimage/engineer
	NAME Joshua Griggs
	SAY Not really. That's not really my department. I'm here to maintain SolGov ships, not worry about whatever the hell Nanotrasen are up to.
	DELAY 20
	PRESET /datum/preset_holoimage/researcher
	NAME Stewart Lance
	SAY That's fair... well rumour has it that the Hammerhead's prototype was built in a week. Least that's what I heard from my cousin Francis.
	DELAY 20
	PRESET /datum/preset_holoimage/engineer
	NAME Joshua Griggs
	SAY A week!? how the hell can you plan and produce a ship in a week?!
	DELAY 20
	PRESET /datum/preset_holoimage/researcher
	NAME Stewart Lance
	SAY And get this....the Aegis prototype was produced in a weekend.
	DELAY 20
	PRESET /datum/preset_holoimage/engineer
	NAME Joshua Griggs
	SAY Jesus. I knew NT liked to cut corners, but that's just something else. I'm starting to think I made the right choice when I signed on with SolGov.
	DELAY 20
	PRESET /datum/preset_holoimage/captain
	NAME Dayton Lux
	SAY Engineer, Researcher. Are you done cleaning out the Akulas yet? The supervisor needs someone to unload the cargo shuttle.
	DELAY 20
	PRESET /datum/preset_holoimage/engineer
	NAME Joshua Griggs
	SAY Yessir. I'll take care of it.
	DELAY 20
	SAY START METADATA
	SAY RECORDED 12-19-0000
	SAY SECURITY CLASS: CLASSIFIED
	SAY END METADATA
"}

/datum/preset_holoimage/curator
	outfit_type = /datum/outfit/job/curator

/obj/item/disk/holodisk/galactica_history
	name = "SGC Solaria History #1 - A battleship to surpass them all!"
	desc = "An informational holodisk carrying information about the history of the SGV Solaria."
	preset_image_type = /datum/preset_holoimage/curator
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #1
	SAY WELCOME TO THE SOLARIA.
	NAME Joe 'Schlomo' Speedwagon
	SAY Welcome to the SGV Solaria! I'm Joe, and I'll be your guide.
	DELAY 30
	SAY This is the first of several informational holotapes recorded by VICKER media on behalf of the Solarian Government.
	DELAY 30
	SAY We start our journey 30 years ago, when this ship was first built. She was designed as a battleship to head the SolGov fleet in a response to Nanotrasen's aggressive military expansion in the 2210s, and boasted an impressive amount of firepower.
	DELAY 30
	SAY Estimates put this ship's firepower on par with three Nanotrasen Aegis class light cruisers, however it has since been decommissioned and turned into a museum due to its historical significance!
	DELAY 30
	SAY In the next installment, you can find out about the Solaria's importance in several key conflicts. But for now, goodbye! And please, enjoy the museum...
	DELAY 30
	SAY END OF RECORDING. PLEASE INSERT NEXT FLOPPY DISK.
"}

/obj/item/disk/holodisk/galactica_history/history
	name = "SGC Solaria History #2 - Historical significance"
	desc = "An informational holodisk carrying information about the history of the SGV Solaria, part 2 in the series."
	preset_image_type = /datum/preset_holoimage/curator
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #2
	SAY WELCOME TO THE SOLARIA.
	NAME Joe 'Schlomo' Speedwagon
	SAY Welcome to the SGV Solaria! I'm Joe, and I'll be your guide.
	DELAY 30
	SAY This is the second installment of several informational holotapes recorded by VICKER media on behalf of the Solarian Government.
	DELAY 30
	SAY The Solaria participated in many border skirmishes, however as she was created primarily as a peacekeeping ship, she rarely saw heavy combat.
	DELAY 30
	SAY Most famously, the Solaria dealt a crushing blow to the Jovian felinid-abduction rings, taking on an entire fleet of transport ships by itself!
	DELAY 30
	SAY Unfortunately, that's all I've got time for today. Tune in to the next installment to find out all about the Solaria's technical specifications. For now, goodbye! And please, enjoy the museum...
	DELAY 30
	SAY END OF RECORDING. PLEASE INSERT NEXT FLOPPY DISK.
"}

/obj/item/disk/holodisk/galactica_history/tech_specs
	name = "SGC Solaria History #3 - Technical Specifications"
	desc = "An informational holodisk carrying information about the history of the SGV Solaria, the final part in the series."
	preset_image_type = /datum/preset_holoimage/curator
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #3
	SAY WELCOME TO THE SOLARIA.
	NAME Joe 'Schlomo' Speedwagon
	SAY Welcome to the SGV Solaria! I'm Joe, and I'll be your guide.
	DELAY 30
	SAY This is the final installment of several informational holotapes recorded by VICKER media on behalf of the Solarian Government.
	DELAY 30
	SAY Last installment, I told you all about the Solaria's rich history, but now it's time to talk tech!
	DELAY 30
	SAY The Solaria boasts 8 Gauss cannon, 4 electromagnetic railguns, and even more torpedo tubes!
	DELAY 30
	SAY She's rated to withstand a thermonuclear blast of up to 200MT, though this has never been tested!
	DELAY 30
	SAY The Solaria is capable of long range faster-than-light travel, and boasted an experimental class 2 stormdrive at its peak, capable of delivering megawatts of power! Though unfortunately, after decomissioning, the Solaria's stormdrive was replaced with a more stable fission reactor.
	DELAY 30
	SAY Thank you for joining me on this journey, and hopefully your quest for knowledge doesn't end here! There's plenty of reading material for you around the museum, or you can look at some of the ship's departments - preserved exactly as they would've been used 30 years ago!.
	DELAY 30
	SAY This is me, Joe Speedwagon, Signing off.
	SAY END OF SERIES.
"}

//Nsv galactica 3 log files!
/obj/item/disk/holodisk/nsv_history
	name = "VICKER educational chronicles issue #1 - The fall of Dolos"
	desc = "An informational holodisk carrying information about the history of the SGV Solaria."
	preset_image_type = /datum/preset_holoimage/curator
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #1
	SAY WELCOME TO THE NSV GALACTICA.
	NAME David 'Record Keeper' Bregg
	SAY Welcome to VICKER media educational chronicles! Throughout this series, you will learn all about crucial historical events as they happened.
	DELAY 20
	SAY Edit me!
	DELAY 30
	SAY We start our journey 30 years ago, when this ship was first built. She was designed as a battleship to head the SolGov fleet in a response to Nanotrasen's aggressive military expansion in the 2210s, and boasted an impressive amount of firepower.
	DELAY 30
	SAY Estimates put this ship's firepower on par with three Nanotrasen Aegis class light cruisers, however it has since been decommissioned and turned into a museum due to its historical significance!
	DELAY 30
	SAY In the next installment, you can find out about the Solaria's importance in several key conflicts. But for now, goodbye! And please, enjoy the museum...
	DELAY 30
	SAY END OF RECORDING. PLEASE INSERT NEXT FLOPPY DISK.
"}

/obj/item/disk/holodisk/nsv_history/galactica
	name = "NSV Galactica History #1 - Introduction!"
	desc = "An informational holodisk carrying information about the history of the NSV Galactica."
	preset_image_type = /datum/preset_holoimage/engineer
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #1
	SAY WELCOME TO THE NSV GALACTICA.
	NAME Senior Fleetyard Engineer Beck
	SAY The NSV Galactica, initially developed under the title 'Iowa' is the current Nanotrasen flagship. Weighing in at 500,000 tonnes it's the largest ship in active service to date!
	DELAY 20
	SAY Third in the line of great ships to bear the name Galactica, this iteration is by far the most destructive of its lineage.
	DELAY 30
	SAY Coming from the SGV Solaria, SolGov flagship of yore, the original Galactica sailed briefly a few years ago, culminating in the battle of Tartarus, where heroic engineer Patel blew up a planet in the name of the corporation.
	DELAY 30
	SAY Patel sacrificed himself to destroy a Syndicate sleeper agent programming facility, however the original Galactica's voyage ended soon after as it was caught in the wake of the explosion.
	DELAY 30
	SAY After the destruction of the Galactica, CaracalCorp scavengers immediately began salvage operations. Entire departments had been torn asunder and left relatively in-tact...
	DELAY 30
	SAY END OF RECORDING. PLEASE INSERT NEXT FLOPPY DISK.
"}

/obj/item/disk/holodisk/nsv_history/galactica/two
	name = "NSV Galactica History #2 - Breakthroughs"
	preset_image_type = /datum/preset_holoimage/engineer
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #2
	SAY WELCOME TO THE NSV GALACTICA.
	NAME Senior Fleetyard Engineer Beck
	SAY After salvage operations came to a close due to Syndicate interference, the remaining pieces of the former Solaria were shipped back to fleetyard.
	DELAY 20
	SAY TitanWerks engineers have been studying the wrecks for several years now, but an important discovery was made... Before handing the Solaria over to us to become the Galactica, SolGov stripped it of all their signature tech.
	DELAY 30
	SAY As it turns out, the ship still had all the necessary focal points for shield generation in-tact, despite being stripped of all shield projection aparatus.
	DELAY 30
	SAY While I can't physically record the technical specs of the ship in too much detail, what I can say is this: the Galactica is one of a kind.
	DELAY 30
	SAY END OF RECORDING. PLEASE INSERT NEXT FLOPPY DISK.
"}

/obj/item/disk/holodisk/nsv_history/galactica/three
	name = "NSV Galactica History #3 - Firepower"
	preset_image_type = /datum/preset_holoimage/engineer
	preset_record_text = {"
	SAY LOADING INFORMATIONAL HOLOTAPE #2
	SAY WELCOME TO THE NSV GALACTICA.
	NAME Senior Fleetyard Engineer Beck
	SAY The NSV Galactica is a ship of war. You are unlikely to find luxury amenities here, it's built for one purpose, at which it excels.
	DELAY 20
	SAY The NSV Galactica is equipped with 4 main batteries, featuring 8 NT-BSG gauss guns, 6 NT-HOOD naval artillery cannon and an experimental Bluespace Artillery.
	DELAY 30
	SAY Alongside its impressive physical artillery, the bluespace artillery beam is a new breakthrough in bluespace technology, and does not in-fact violate any SolGov sanctions!
	DELAY 30
	SAY The Galactica was built in direct response to Syndicate aggression and is equipped to level colonies and entire fleets alike.
	DELAY 30
	SAY That concludes our miniseries on technical specs, enjoy the rest of the museum!
	DELAY 30
	SAY END OF RECORDING. PLEASE INSERT NEXT FLOPPY DISK.
"}

/obj/item/disk/holodisk/pdsr
	name = "Project 'Zelbinion' Operational Notes (CLASSIFIED)"
	desc = "A holodisk plastered with 'classified' labels, the name has been somewhat redacted."
	preset_image_type = /datum/preset_holoimage/engineer
	preset_record_text = {"
	NAME Almayer Gervais
	DELAY 10
	SAY This holotape and its contents are classified under ARD-level C8 clearance.
	DELAY 20
	SAY Before continuing, ensure that this room is sealed. No officers except the flag officer of Engineering should be present.
	DELAY 20
	SAY You have 15 seconds to comply.
	DELAY 150
	SAY Project Zelbinion is a defensive screen reactor. It works by projecting hardened particles around the ship.
	DELAY 50
	SAY The reactor runs off of Nucleium, a byproduct of plasma enriched nuclear fission.
	DELAY 50
	SAY Once activated, the reactor must be run constantly until termination. The particle stream cannot be interrupted, or you risk an emission.
	DELAY 50
	SAY Project Zelbinion is equipped with automated shutdown measures which should prevent causality failure, however your ship will NOT be unscathed.
	DELAY 50
	SAY The reactor runs off of two consoles. Use them in tandem to control the reaction.
	DELAY 50
	SAY The first stat you have control over is input power. Ensure you do not exceed the stated maximum power, or be below the minimum. This will lead to emission.
	DELAY 50
	SAY As you raise your input power, you also raise the ability for the PDSR to project particles around the ship, leading to a stronger particle screen.
	DELAY 50
	SAY The next reaction variable you can control is Nucleium injection rate. A higher rate, like power, leads to a more powerful shield.
	DELAY 50
	SAY Nucleium injection can be spiked for a quick combat boost, but be warned that this will destabilise the reactor.
	DELAY 50
	SAY The shield variables themselves can be controlled separately. Use them to your advantage.
	DELAY 50
	SAY The reactor's stability is affected by the reaction polarity. Flip the injection polarity from negative to positive as needed to keep the polarity as close to 0 as possible.
	DELAY 50
	SAY If you need to shut down the reactor, lower the nucleium injection rate slowly. You can cycle coolant in an emergency for a quick cooling boost.
	DELAY 50
	SAY The reaction can be terminated when the reactor core is under 200 Celsius. Ensure cooling is adequate to achieve this.
	DELAY 50
	SAY Finally. If your minimum input power ever starts to converge on the maximum, you are heading towards an emission. Rectify this immediately, or shut down the reactor safely.
	DELAY 50
	SAY In the event that the Iowa is lost, the Chief Engineer is authorised to destroy the PDSR using the included evidence removal terminal.
	DELAY 50
	SAY Do your duty. This tape should be destroyed after use. Shield technology does not exist. Glory to Nanotrasen.
	NAME Burst Data
	LANGUAGE /datum/language/machine
	DELAY 20
	SAY START METADATA
	SAY RECORDED 5-25-0000
	SAY SECURITY CLASS: ARD-C8 CLASSIFIED
	SAY END METADATA
"}

/datum/outfit/centcom_intern/cone
	head = /obj/item/clothing/head/cone
	glasses = null

/datum/preset_holoimage/budget_intern_guide
	outfit_type = /datum/outfit/centcom_intern/cone
	species_type = /datum/species/lizard

/obj/item/disk/holodisk/hvrc_brief
	name = "High Velocity Railcannon Briefing (Classified)"
	desc = "A holodisk that seems to contain a briefing on a certain new weapon system. The \"classified\" label on it appears to have been hastily crossed out."
	preset_image_type = /datum/preset_holoimage/budget_intern_guide
	preset_record_text = {"
	NAME Valish-Tal
	DELAY 20
	SAY Thisss holotape and itsss contentsss are 'classsified' and ssshould only be viewed by the ssship'sss munitionsss and engineering ssstaff.
	DELAY 80
	SAY However, I'll be quite honessst, I'm pretty sssure they aren't actually watching thessse prior to ssshipping, ssso have my opinion: 'sss long 'sss thisss heap of metal doesss not explode have a midssshipman in here for all I care.
	DELAY 100
	SAY Regardlesss. Letsss get to what thisss isss about. You may have noticed that you have a new piece of heavy ordnance on your vesssel.
	DELAY 70
	SAY Ssshe firesss ssslugsss of metallic alloy, sssomething that your ssshipkin ssshould have no difficulty procuring.
	DELAY 50
	SAY Make sssure to feed her plenty of power and ssshe will keep you sssafe, by causssing sssome very big holesss in anything ssshe isss pointed towardsss.
	DELAY 80
	SAY Oh right, yeah, asss you already may have noticed, thisss thing isss fixed to your hull ssso you will have to point the entire ssship towardsss what isss to be removed from the sssyssstem.
	DELAY 80
	SAY At leassst it isss pretty armored though, nothing ssshould be able to break her permanently. Jussst sssome repairsss and ssshe will be back in all her roaring might.
	DELAY 110
	SAY Onwardsss, lassstly, they asssked usss to ssstrip part of the sssafeguardsss and power flow limitersss, which meansss you will have to watch out for the railsss losssing alignment assswell asss posssible violent dissschargesss.
	DELAY 80
	SAY Might be able to get even more of a blassst out of her when sssetup right, if the risssk of combussstion isss nothing to you.. But that likely won't ssshake any of you given your 'reputation'.
	DELAY 80
	SAY Keep sssome ssshock protection around, keep the railsss happy and you will probably be fine.
	DELAY 30
	SAY That ssshould be all. I am sssure thisss kind of weapon sssuitsss you.
	DELAY 30
	LANGUAGE /datum/language/draconic
	SAY Glory to the Draconic Empire. Burn bright 'sss the ssstarsss themssselvesss.
	DELAY 40
	"}

/datum/preset_holoimage/engineer/dempire
	species_type = /datum/species/lizard

/obj/item/disk/holodisk/hvrc_safety_measures
	name = "High Velocity Railcannon Safety Measures"
	desc = "A holodisk most likely detailing safety matters related to the HVRC. Probably important!"
	preset_image_type = /datum/preset_holoimage/engineer/dempire
	preset_record_text = {"
	NAME Vebarak-Jiruk
	DELAY 30
	SAY Modified Railcannon Sssafety Precautionsss, partially declasssified for Whiterapidsss ussse.
	DELAY 60
	SAY Critical: Ensssure grounding of area nearby the sssyssstem at ALL timesss. Internal sssafety measssuresss were partially ssstripped during nanotrasssen modificationsss.
	DELAY 100
	SAY Critical: Maintain dissscharge rail alignment to zero divergence. Rail modificationsss may lead to to losss off alignment essspecially at high voltagesss.
	DELAY 90
	SAY Critical: Keep clear of the front of the firing apparatusss. Five kilogramsss of titanium-wolfram alloy sssee everything asss a target.
	DELAY 80
	SAY Important: Do not manually dissscharge energized accellerator railsss if posssible. Complicationsss may arissse if charge isss dumped without passsing it to a ssslug.
	DELAY 70
	SAY Important: Do not let capacitorsss dissscharge to zero while railsss are energized. While manually dissscharging them isss not advisssed, it isss better than the consssequencesss of thisss.
	DELAY 100
	SAY Important: Wear insssulated equipment around any weapon apparatusss. You are a better conductor than air.
	DELAY 60
	SAY While following thessse inssstructionsss will reduce likelyhood of accidentsss, perform frequent maintenance and remain coordinated with Bridge Crew to avoid missshapsss.
	DELAY 70
	SAY Good luck.
	DELAY 40
	LANGUAGE /datum/language/draconic
	SAY If any kin are aboard, pleassse treat thisss marvel better than nanotrasssen'sss \'modification\' team did. Watching them ssstrip critical sssafeguardsss wasss hurtful.
	DELAY 90
	SAY In any cassse. May the sssunsss ssshow the path unssshadowed.
	DELAY 80
	"}
