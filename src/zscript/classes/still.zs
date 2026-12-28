class TraySeen : VOTLGateSignal {}
class TrayFree : VOTLGateSignal {}
class HouseCold : VOTLGateSignal {}
class ShelterPattern : VOTLGateSignal {}
class ClockRequest : VOTLGateSignal {}
class OathEnded : VOTLGateSignal {}

class FordTether : QuaySpeaker
{
    Default { +SHOOTABLE Health 1; +NOBLOOD +DONTTHRUST }
    void BreakCord()
    {
        Level.ExecuteSpecial(21,self,null,false,181,32,0,0,0);
        A_StartSound("votl/door",CHAN_BODY);
        bSolid=false;
        bUseSpecial=false;
        bShootable=false;
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("GroundRod")) Note("The iron is drawn tight enough to snap.");
        else
        {
            BreakCord();
            Note("The current runs into the Rod. The last axle clears the ford.");
            Destroy();
        }
        return true;
    }
    States
    {
    Spawn:
        VPRT O -1 Bright;
        Stop;
    Death:
        TNT1 A 1 { BreakCord(); }
        Stop;
    }
}
class RiverBasin : QuaySpeaker
{
    int pours;
    override String Greeting(Actor u)
    {
        Surface(189,"MWATER",232,true);
        A_StartSound("votl/door",CHAN_BODY);
        if (++pours==1) return "A wagon crosses overhead. The road above is empty.";
        SetStateLabel("Print");
        return "A bare footprint. It faces the bowl.";
    }
    States { Spawn: VGRV I -1 Bright; Stop; Print: VGRV H -1 Bright; Stop; }
}
class BreadHost : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("HouseCold")) return "The oven has gone out. The roof plate in the Hall is loose.";
        u.GiveBody(100);
        if (level.MapName=="CMP21") return "Eat. The carts have been bringing us iron instead of flour.";
        if (level.MapName=="CMP22")
            return u.FindInventory("WatchBegun") ? "The water is sweet again."
                : "I put my hands around the flame. I left room for it to breathe.";
        if (level.MapName=="CMP20")
            return u.FindInventory("OathEnded") ? "The bread is still warm. Take some for the road."
                : "See the little flame by the arch?\nThe wind comes at it from both sides.";
        if (u.FindInventory("TrayFree"))
        {
            u.SetInventory("ShelterPattern",1);
            return "Cup your hands like this. Leave the wind outside.\nThe warmth belongs to everyone under the roof.";
        }
        return "Bread, while it is warm. You crossed the scar?\nI remember the bridge. I never knew the river.";
    }
    States { Spawn: VSTL A -1; Stop; }
}
class RefugeGuest : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (level.MapName=="CMP20")
        {
            u.SetInventory("ClockRequest",1);
            return "I will wind it today. Let me answer again tomorrow.\nThe desk has a place for a bell cord.";
        }
        return "That bridge is barely older than this loaf.";
    }
    States { Spawn: VSTL D -1; Stop; }
}
class ShiftServer : QuaySpeaker
{
    bool seated;
    override void Tick()
    {
        Super.Tick();
        if (level.MapName=="CMP18" && !seated && players[0].mo && players[0].mo.FindInventory("TrayFree"))
        {
            seated=true;
            SetOrigin((-512,1344,8),false);
            SetStateLabel("Rest");
        }
    }
    override bool Used(Actor u)
    {
        if (level.MapName=="CMP20") Note("I made it through. For the first time, I have no idea where I am going.");
        else if (seated) Note("I had forgotten how loud the room is when you sit down.");
        else if (!u.FindInventory("TraySeen"))
        {
            u.SetInventory("TraySeen",1);
            SetOrigin((-512,1344,8),false);
            A_StartSound("port/high",CHAN_BODY);
            Note("I took one step past the arch. How am I back in the kitchen?");
        }
        else Note("I signed for one shift. The desk beyond the red cloth\nstill has my mark on the tray.");
        return true;
    }
    States { Spawn: VSTL B -1; Stop; Rest: VSTL C -1; Stop; }
}
class CourtLatch : QuaySpeaker
{
    bool cold;
    Default { -SOLID }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        bool frost=u.FindInventory("HouseCold")!=null;
        if (cold!=frost)
        {
            cold=frost;
            Surface(182,cold?"HSLATE":"VPLANK",cold?92:236);
        }
        if (u.FindInventory("TrayFree") && u.FindInventory("ShelterPattern"))
        {
            Level.ExecuteSpecial(21,self,null,false,183,32,0,0,0);
            Destroy();
        }
    }
    override String Greeting(Actor u)
    {
        if (u.FindInventory("TrayFree")) return "A flame gutters under the arch. In the kitchen, the host cups her hands.";
        return "A serving tray is stamped into the lock. A man in red carries its twin.";
    }
    States { Spawn: VSTL G -1; Stop; }
}
class ReadingDesk : VillageSpeaker
{
    Default { +SOLID Radius 34; Height 46; }
    override String Greeting(Actor u)
    {
        if (u.FindInventory("TrayFree")) return "One line has dried. The rest are still wet.";
        if (level.MapName=="CMP18")
            return "The ink runs off the page and across the threshold.\nBeyond it, brass feet strike the floor.";
        if (pos.y >= 1024) return "Two impressions. A roof over many heads. A tray in one hand.";
        return "Every page records the same hour.\nA red ribbon marks the original contract.";
    }
    States { Spawn: VSTL I -1; Stop; }
}
class HallWarden : QuaySpeaker
{
    int phase;
    bool stopped;
    void Shift(int id,bool up)
    {
        Level.ExecuteSpecial(up?23:20,self,null,false,id,32,96,0,0);
    }
    override void Tick()
    {
        Super.Tick();
        if (stopped) return;
        phase=(phase+1)%210;
        if (phase==1) Shift(184,true);
        if (phase==78) Shift(184,false);
        if (phase==106) Shift(185,true);
        if (phase==183) Shift(185,false);
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("GroundRod")) Note("A forked notch under the brass foot.");
        else
        {
            stopped=true;
            bUseSpecial=false;
            bSolid=false;
            SetStateLabel("Sleep");
            Note("The Rod stills the brass foot.");
        }
        return true;
    }
    States
    {
    Spawn:
        VSTL F -1 Bright;
        Stop;
    Sleep:
        VSTL F 26;
        VSTL F -1 { Level.ExecuteSpecial(21,self,null,false,184,32,0,0,0);
                     Level.ExecuteSpecial(21,self,null,false,185,32,0,0,0); }
        Stop;
    }
}
class AssignmentLever : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("TrayFree")) return "The name has lifted cleanly. The house still stands.";
        u.SetInventory("TraySeen",1);
        return "One shift only. The server signed for the tray.\nSomeone pressed his name through to the roof plate.";
    }
    States { Spawn: VVIL H -1; Stop; }
}
class RoofSeal : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (u.FindInventory("TrayFree")) { Note("The roof holds."); return true; }
        bool cool=!u.FindInventory("HouseCold");
        u.SetInventory("HouseCold",cool?1:0);
        Surface(186,cool?"HSLATE":"VPAVING",cool?88:231);
        if (cool) SetStateLabel("Frost");
        else SetStateLabel("Spawn");
        Note(cool?"The roof seal lifts. Every cup turns cold.":"The roof settles. Steam rises in the kitchen.");
        return true;
    }
    States { Spawn: VSTL H -1; Stop; Frost: VSTL H -1 Bright; Stop; }
}
class TraySeal : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("TraySeen")) Note("An unfamiliar signature. A scrap of red ribbon sticks to the wax.");
        else if (u.FindInventory("HouseCold")) Note("Frost binds the tray. The roof plate sits crooked in its socket.");
        else
        {
            u.SetInventory("TrayFree",1);
            Level.ExecuteSpecial(21,self,null,false,191,32,0,0,0);
            Note("One shift, completed. The serving hatch opens.\nThrough it, the smell of fresh bread.");
            Destroy();
        }
        return true;
    }
    States { Spawn: VSTL G -1 Bright; Stop; }
}
class HiddenPlate : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        SetStateLabel("Print");
        return "Two wet palm prints on the underside. One stays whole across the opening drawer.";
    }
    States { Spawn: VSTL I -1 Bright; Stop; Print: VGRV H -1 Bright; Stop; }
}
class CordDesk : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("ClockRequest")) Note("An empty line where the next name goes.");
        else
        {
            Level.ExecuteSpecial(21,self,null,false,187,26,0,0,0);
            A_StartSound("port/mid",CHAN_BODY);
            Note("The cord catches. The clock takes a breath.");
            bUseSpecial=false;
        }
        return true;
    }
    States { Spawn: VSTL I -1 Bright; Stop; }
}
class RefugeClock : VillageSpeaker
{
    Default { -SOLID }
    override String Greeting(Actor u)
    {
        if (level.MapName=="CMP20")
            return "The seated guest hums a beat ahead of the pendulum.";
        return u.FindInventory("TrayFree") ? "A minute has passed."
            : "The hands go round. The hour never changes.";
    }
    States { Spawn: VSTL E -1; Stop; }
}
class OldCord : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (u.FindInventory("TideBell"))
        {
            SetStateLabel("Answer");
            Note("Dust falls from the old cord before the Bell sounds.");
        }
        else Note("The frayed end runs straight into the rock.");
        return true;
    }
    States
    {
    Spawn:
        VPRT O -1;
        Stop;
    Answer:
        VPRT O 15;
        VPRT O 75 A_StartSound("port/high",CHAN_BODY);
        VPRT O 10 A_StartSound("port/low",CHAN_BODY);
        Goto Spawn;
    }
}
class WindLamp : QuaySpeaker
{
    Default { Scale 2.0; }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("ShelterPattern")) Note("The flame gutters. The host shelters it with her hands.");
        else
        {
            Level.ExecuteSpecial(21,self,null,false,188,32,0,0,0);
            Surface(192,"RFPAVE",248);
            Note("One fleck of ash hangs still. A step passes the arch without returning.");
            Spawn("ShiftServer",(96,960,0),ALLOW_REPLACE);
            bSolid=false;
            bUseSpecial=false;
            SetStateLabel("Steady");
        }
        return true;
    }
    States { Spawn: VTRD L 14 Bright; VTRD L 7; Loop; Steady: VTRD L -1 Bright; Stop; }
}
class OathGuard : RootboundBeast
{
    Default { Scale 0.35; +USESPECIAL Tag "Oath Guard"; }
    override bool Used(Actor u)
    {
        Console.MidPrint(null,"The Rod finds no current. A quill scratches at the west desk.");
        return true;
    }
    override void Tick()
    {
        // The previous summit's GuardQuiet signal does not apply to this guard.
        Super.Tick();
        if (bShootable && players[0].mo && players[0].mo.FindInventory("OathEnded"))
        {
            bShootable=false;
            bUseSpecial=false;
            bSolid=false;
            target=null;
            SetStateLabel("Still");
        }
    }
    States
    {
    Spawn:
        OTHG A 5 A_Look;
        Loop;
    See:
        OTHG AB 4 Bright A_Chase;
        OTHG AC 4 A_Chase;
        Loop;
    Melee:
        OTHG D 21 Bright A_FaceTarget;
        OTHG E 12 A_CustomMeleeAttack(8,"votl/hit");
        Goto See;
    Pain:
        OTHG F 5 A_Pain;
        Goto See;
    Death:
        OTHG F 0 { if (players[0].mo) players[0].mo.SetInventory("OathEnded",1); }
        OTHG F 3 A_Scream;
        OTHG G 3 A_NoBlocking;
        OTHG HI 4;
        OTHG J -1;
        Stop;
    Still:
        OTHG G -1;
        Stop;
    }
}
class OathDesk : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("OathEnded")) return "The guard's name has faded from the page.";
        u.SetInventory("OathEnded",1);
        return "The duty ends. The armor stands empty.";
    }
    States { Spawn: VSTL I -1 Bright; Stop; }
}
class PassingArmor : QuaySpeaker
{
    bool released;
    override void Tick()
    {
        Super.Tick();
        if (!released && players[0].mo && players[0].mo.FindInventory("OathEnded"))
        {
            released=true;
            bSolid=false;
            Level.ExecuteSpecial(21,self,null,false,190,32,0,0,0);
            A_StartSound("votl/door",CHAN_BODY);
            SetOrigin((95,1664,0),false);
        }
    }
    override String Greeting(Actor u)
    {
        if (!u.FindInventory("OathEnded")) return "The guard's name is still bound to the desk.";
        return "No tracks inside the armor. Beyond the rings, a hundred more suits are walking.";
    }
    States { Spawn: VSTL F -1; Stop; }
}
