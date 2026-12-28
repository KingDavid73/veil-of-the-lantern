class VillageWell : Actor
{
    Default { +SOLID Radius 40; Height 110; }
    States { Spawn: VVIL A -1; Stop; }
}
class VillageStall : VillageWell { States { Spawn: VVIL B -1; Stop; } }
class VillageBarrels : VillageWell
{
    Default { Radius 21; Height 42; }
    States { Spawn: VVIL C -1; Stop; }
}
class VillageLaundry : Actor { States { Spawn: VVIL G -1; Stop; } }
class VillageOven : VillageWell { States { Spawn: VVIL I -1 Bright; Stop; } }

class VillageSpeaker : Actor
{
    Default { +SOLID +USESPECIAL Radius 15; Height 56; }
    virtual String Greeting(Actor visitor) { return ""; }
    override bool Used(Actor user)
    {
        if (!user || !user.player) return false;
        Console.MidPrint(null, Greeting(user));
        return true;
    }
}
class VillageGrower : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        if (visitor.FindInventory("GroveStill")) return "The buds have opened. Even on the north row.";
        if (visitor.FindInventory("MillRestored")) return "The ditch is running again. I watched the water\nturn east at the north road, straight into the roots.";
        if (visitor.FindInventory("SluiceKey")) return "Father's sluice key! He'd cross the square\nto the big wheel before the sun was up.";
        if (visitor.FindInventory("RoadToken"))
            return "That tree on your token... my father cut it.\nHe kept the sluice key in the picking shed, west of the well.";
        return "We lost the north row last night.\nFather kept the mill's sluice key in the picking shed.";
    }
    States { Spawn: VVIL D -1; Stop; }
}
class VillageCart : RoadCart
{
    Default { -SOLID }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        if (!u.FindInventory("GroveStill")) { bInvisible=true; return; }
        bInvisible=false;
        if (!u.FindInventory("CartsCalled")) return;
        if (pos.y>=2200) { Destroy(); return; }
        SetOrigin((pos.x,pos.y+3,0),false);
    }
}

class VillageScout : VillageSpeaker
{
    bool atBoard;
    override void Tick()
    {
        Super.Tick();
        if (!atBoard && players[0].mo && players[0].mo.FindInventory("GroveStill"))
        {
            atBoard=true;
            SetOrigin((32,1088,6),false);
        }
    }
    override String Greeting(Actor visitor)
    {
        if (visitor.FindInventory("CartsCalled")) return "The first wagon made the bend. I can breathe again.";
        if (visitor.FindInventory("GroveStill")) return "The drivers are listening for two knocks.";
        return "Roots across the north road. Nobody moves.\nThe grower by the apple trees knows where the key went.";
    }
    States { Spawn: VVIL E -1; Stop; }
}
class VillageTender : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        if (visitor.FindInventory("MillRestored"))
            return "Two full pails already. Listen.\nThe roots up by the grove are drinking too.";
        if (visitor.FindInventory("SluiceKey")) return "I know that key. The trough ends at its lock.";
        return "Dry all the way to the mill. The orchard keeper\nwas the last one through that gate.";
    }
    States { Spawn: VVIL F -1; Stop; }
}
class VillageBoard : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        if (visitor.FindInventory("GroveStill"))
        {
            if (!visitor.FindInventory("CartsCalled"))
            {
                visitor.SetInventory("CartsCalled",1);
                SetStateLabel("Knock");
            }
            if (visitor.FindInventory("FerryHome"))
                return "The carts roll north. Word from Tide Court:\nAll passengers accounted for. The ferry is safe.";
            return "The carts roll north. A rider brings word:\nThe ferry went down. No one saw it sink.";
        }
        if (visitor.FindInventory("MillRestored"))
            return "Water for every hearth. The carts still wait for two knocks.\nA blue light shines between the dead trees.";
        return "WATER RATION: One pail per hearth.\nBread at dusk. Bring your own cloth.";
    }
    States
    {
    Spawn:
        VVIL H -1;
        Stop;
    Knock:
        VVIL H 9 A_StartSound("votl/button",CHAN_BODY);
        VVIL H 9 A_StartSound("votl/button",CHAN_BODY);
        Goto Spawn;
    }
}
