class RoadOak : Actor
{
	Default { +SOLID Radius 13; Height 128; }
	States { Spawn: VTRD A -1; Stop; }
}
class RoadAutumn : RoadOak { States { Spawn: VTRD B -1; Stop; } }
class RoadSnag : RoadOak { States { Spawn: VTRD C -1; Stop; } }
class RoadBlight : RoadOak
{
	States { Spawn: VTRD D -1; Stop; }
}
class RoadCloth : Actor { States { Spawn: VTRD E -1 Bright; Stop; } }
class RoadToken : Inventory
{
	Default
	{
		+INVENTORY.ALWAYSPICKUP
		Radius 16;
		Height 24;
		Inventory.MaxAmount 1;
		Inventory.PickupMessage "Keeper's token";
		Inventory.PickupSound "votl/pickup";
	}
	States { Spawn: VTRD F -1 Bright; Stop; }
}
class RoadCart : RoadOak
{
	Default { Radius 39; Height 64; }
	States { Spawn: VTRD G -1; Stop; }
}
class RoadWright : VillageSpeaker
{
	override String Greeting(Actor visitor)
	{
		if (level.MapName == "CMP09")
		{
			if (visitor.FindInventory("ClampFree")) return "Quiet now. For a moment I could hear myself breathing twice.";
			return "Put your ear to the back of that post.\nA man keeps asking me to find his daughter.";
		}
		if (level.MapName == "CMP06") return "Mind the wet boards. The bell stand's just inside.";
		// The cartwright at the north gate, not the one in the yard.
		if (level.MapName == "CMP02" && pos.y > 2000 && visitor.FindInventory("GroveStill"))
		{
			if (visitor.FindInventory("FerryHome"))
				return "She's ashore? Thank you. I'll take the next cart down.\nShe used to ring the bell at Tide Court, out on the pier.";
			return "I heard the roots let go. My daughter's on the ferry\nat Tide Court. Will you look for her when you get there?";
		}
		if (level.MapName == "CMP02") return "I used to hear the mill from this yard.\nNow I hear every loose spoke.";
		return "Last night the road fell in. The tollhouse still stands.\nI saw a light under it, down in the wash.";
	}
	States { Spawn: VTRD K -1; Stop; }
}
class RoadBell : Actor { States { Spawn: VTRD H -1 Bright; Stop; } }
class RoadFern : Actor { States { Spawn: VTRD I -1; Stop; } }
class RoadMill : Actor { States { Spawn: VTRD J -1 Bright; Stop; } }
class RoadLantern : Actor { States { Spawn: VTRD L -1 Bright; Stop; } }
class RoadRubble : Actor { States { Spawn: VTRD M -1; Stop; } }
