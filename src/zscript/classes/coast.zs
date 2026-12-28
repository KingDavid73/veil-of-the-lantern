class BasinLow : VOTLGateSignal {}
class FloatFree : VOTLGateSignal {}
class DockReady : VOTLGateSignal {}
class OarMount : VOTLGateSignal {}
class TideBell : VOTLGateSignal {}
class FerryHome : VOTLGateSignal {}
class ClampFree : VOTLGateSignal {}
class LostLedger : VOTLGateSignal {}

class QuaySpeaker : MillControl
{
    Default { Height 64; }
    void Note(String message)
    {
        A_StartSound("votl/button",CHAN_BODY);
        Console.MidPrint(null,message);
    }
}
class Fishmonger : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("FerryHome")) return "The fish have turned. They're swimming out to sea again.";
        if (pos.x < -700) return "The clerk took the books up the east steps.\nEven the ink was starting to taste of salt.";
        return "Every net came up full of river fish.\nThe nearest river is two days east.";
    }
    States { Spawn: VPRT C -1; Stop; }
}
class RedSail : Actor { States { Spawn: VPRT E -1; Stop; } }
class QuayFerry : Actor { States { Spawn: VPRT F -1; Stop; } }
class WharfCrane : Actor { States { Spawn: VPRT G -1; Stop; } }
class FishStall : VillageStall { States { Spawn: VPRT H -1; Stop; } }
class LobsterPots : Actor { States { Spawn: VPRT I -1; Stop; } }
class QuayBollard : Actor
{
    States
    {
    Spawn:
        VPRT J 1;
        VPRT J -1 A_StartSound("port/quay",CHAN_BODY,CHANF_LOOPING,0.48);
        Stop;
    }
}
class DockLight : Actor { States { Spawn: VPRT K -1 Bright; Stop; } }

class RidgeGate : Actor
{
    Default { +USESPECIAL Radius 20; Height 64; }
    override bool Used(Actor u)
    {
        Console.MidPrint(null,u.FindInventory("FerryHome")
            ? "The wheel kicks in time with the bell beyond the sanctuary's east wall."
            : "A clamp holds the wheel. A bell is stamped into the iron.");
        return true;
    }
    override void Tick()
    {
        Super.Tick();
        if (players[0].mo && players[0].mo.FindInventory("ClampFree"))
        {
            Level.ExecuteSpecial(21,self,null,false,123,28,0,0,0);
            A_StartSound("votl/door",CHAN_BODY);
            Destroy();
        }
    }
    States { Spawn: VPRT M -1; Stop; }
}

class Ferryman : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("ClampFree")) return "Look at the teeth on that clamp. They twitch\nevery time the ridge lights up past the west market.";
        if (u.FindInventory("FerryHome")) return "All ashore. That other bell's still ringing\nbeyond the east wall of the Bell Sanctuary.";
        if (u.FindInventory("DockReady") && u.FindInventory("OarMount")) return "Hear that? The sanctuary bell is missing a note.";
        if (u.FindInventory("DockReady")) return "The pontoon holds. The registry kept a brass fitting\nfor every boat that sailed from here.";
        return "Two bells out there. Only one ferry.\nThe pontoon's sunk. The pump is down by the wheel.";
    }
    States { Spawn: VPRT A -1; Stop; }
}
class Archivist : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (level.MapName=="CMP08") return "The last ferry left two red cuts in the wax.\nThe clerk kept its mount between salt and grain.";
        if (u.FindInventory("OarMount")) return "I know those marks. The Split Oar never sailed without its bell.";
        return "See the red cloth above the pump?\nThe dry records are up there. Look for a split oar.";
    }
    States { Spawn: VPRT B -1; Stop; }
}
class SailingList : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (level.MapName == "CMP08") return "BRASS MOUNTS: One per vessel.\nMatch the wax to the oars on the cabinet.";
        return "LAST SAILING: Split Oar.\nTwo strokes of red wax beside the name.";
    }
    States { Spawn: VVIL H -1; Stop; }
}
class HarborBeacon : Actor
{
    States { Spawn: VPRT L -1 Bright; Stop; }
}
class LandingLock : QuaySpeaker
{
    bool lifted;
    Default { -SOLID }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u || !u.FindInventory("DockReady")) return;
        if (!lifted)
        {
            lifted=true;
            Level.ExecuteSpecial(23,self,null,false,110,16,42,0,0);
            A_StartSound("votl/door",CHAN_BODY);
        }
        if (u.FindInventory("OarMount"))
        {
            Level.ExecuteSpecial(21,self,null,false,111,32,0,0,0);
            Destroy();
        }
    }
    override String Greeting(Actor u) { return "A split oar cut into the socket. Red wax, like the registry steps."; }
    States { Spawn: VMIL H -1 Bright; Stop; }
}
class OldBerth : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("LostLedger") && u.FindInventory("TideBell"))
        {
            SetStateLabel("Wake");
            return "A rope pulls tight around empty air.\nWet footprints lead away from the water.";
        }
        return "A mooring ring worn through on the landward side.";
    }
    States { Spawn: VMIL H -1; Stop; Wake: VGRV H -1 Bright; Stop; }
}
class BasinLever : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("BasinLow"))
        {
            u.SetInventory("BasinLow",1);
            Level.ExecuteSpecial(21,self,null,false,112,24,0,0,0);
            SetStateLabel("Down");
            Note("The basin drains. Wood grinds against the float.");
        }
        else Note("The lower stop is set.");
        return true;
    }
    States { Spawn: VPRT M -1; Stop; Down: VMIL H -1; Stop; }
}
class FloatSpar : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("BasinLow")) Note("The spar is wedged fast under pressure.");
        else
        {
            u.SetInventory("FloatFree",1);
            Surface(124,"HGLASS",239);
            Note("The spar snaps. The chain rings against the far rim.");
            Destroy();
        }
        return true;
    }
    States { Spawn: VTRD E -1 Bright; Stop; }
}
class ServiceLever : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("FloatFree")) Note("The float is jammed. Red cloth flutters below.");
        else if (!u.FindInventory("DockReady"))
        {
            u.SetInventory("DockReady",1);
            Surface(124,"HSLATE",145);
            Level.ExecuteSpecial(23,self,null,false,112,16,88,0,0);
            Level.ExecuteSpecial(23,self,null,false,122,16,88,0,0);
            A_StartSound("votl/door",CHAN_BODY);
            Note("Two catches strike stone. The landing holds.");
            SetStateLabel("Latched");
        }
        else Note("The chain hangs slack.");
        return true;
    }
    States { Spawn: VPRT M -1; Stop; Latched: VMIL H -1; Stop; }
}
class OarCabinet : QuaySpeaker
{
    override bool Used(Actor u)
    {
        u.SetInventory("OarMount",1);
        Level.ExecuteSpecial(21,self,null,false,113,32,0,0,0);
        Note("Split Oar. The brass mount is still warm.\nBeyond the shutter, a boat bound for Tide Court.");
        Destroy();
        return true;
    }
    States { Spawn: VPRT P -1 Bright; Stop; }
}
class SealedRecord : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (pos.y < 0) return "Salt lighter. One white seal.\nWritten below in a child's hand: Father came home twice.";
        return "A grain barge. The seal is unbroken.";
    }
    States { Spawn: VVIL H -1; Stop; }
}
class EmptyShelf : SealedRecord
{
    override String Greeting(Actor u)
    {
        u.SetInventory("LostLedger",1);
        return "One more name than fares. The ink runs uphill\ntoward a sketch of the old western berth.";
    }
}

// The bell keeps the sequence in the map, even if the player walks away.
class BellStand : QuaySpeaker
{
    Default { Scale 0.52; }
    int step;
    bool started;
    int NextRope() { return step==0 ? 2 : step==1 ? 0 : 1; }
    void Cue()
    {
        started=true;
        Surface(114+NextRope(),"MGATE",255);
        Surface(117+NextRope(),"MWATER",255);
        Surface(125+NextRope(),"HGLASS",238);
        if (NextRope()==0) A_StartSound("port/low",CHAN_BODY);
        else if (NextRope()==1) A_StartSound("port/mid",CHAN_BODY);
        else A_StartSound("port/high",CHAN_BODY);
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("OarMount")) Note("The bell is missing its brass mount.");
        else if (started && step<3) Cue();
        else if (step<3)
        {
            u.SetInventory("TideBell",1);
            SetStateLabel("Fitted");
            Note("The mount fits. One rope catches the light.");
            Cue();
        }
        else if (u.FindInventory("ClampFree")) Note("Only the tide answers now.");
        else Note("The answering bell echoes through the east passage.");
        return true;
    }
    void Pull(Actor u,int rope)
    {
        if (step>=3) return;
        if (!u.FindInventory("TideBell")) { Note("The ropes hang slack."); return; }
        if (rope!=NextRope()) { Note("The rope hangs loose. Across the floor, another line trembles."); Cue(); return; }
        Level.ExecuteSpecial(21,self,null,false,114+rope,32,0,0,0);
        Surface(117+rope,"HTIDE",255);
        Surface(125+rope,"HPLANK",148);
        step++;
        if (step<3) Cue();
        else
        {
            u.SetInventory("FerryHome",1);
            Spawn("QuayFerry",(-110,1408,-34),ALLOW_REPLACE);
            Level.ExecuteSpecial(23,self,null,false,120,12,40,0,0);
            Level.ExecuteSpecial(21,self,null,false,121,28,0,0,0);
            Surface(121,"HPLANK",255);
            Surface(128,"HPLANK",236);
            Spawn("DockLight",(640,314,0),ALLOW_REPLACE);
            Note("The ferry noses in. The sanctuary's east wall slides open.\nA second bell rattles beyond it.");
        }
    }
    States { Spawn: VPRT N -1; Stop; Fitted: VPRT N -1 Bright; Stop; }
}
class HarborRope : QuaySpeaker
{
    bool showingCue;
    int Index() { return self is 'ShelterRope' ? 1 : self is 'DepartureRope' ? 2 : 0; }
    BellStand Stand()
    {
        let it=ThinkerIterator.Create("BellStand");
        return BellStand(it.Next());
    }
    override void Tick()
    {
        Super.Tick();
        let bell=Stand();
        if (!bell) return;
        bool active=bell.step<3 && bell.NextRope()==Index() && bell.started;
        if (active) scale=(1.28+0.18*sin(level.time*9),1.0);
        if (active!=showingCue)
        {
            showingCue=active;
            scale=active ? (1.35,1.0) : (1.0,1.0);
            if (active) SetStateLabel("Glow");
            else SetStateLabel("Spawn");
        }
    }
    override bool Used(Actor u)
    {
        let bell=Stand();
        if (bell)
        {
            int before=bell.step;
            bell.Pull(u,Index());
            if (bell.step>before)
            {
                A_StartSound("votl/button",CHAN_BODY);
                Destroy();
            }
        }
        return true;
    }
    States { Spawn: VPRT O -1; Stop; Glow: VPRT O -1 Bright; Stop; }
}
class ShelterRope : HarborRope {}
class DepartureRope : HarborRope {}
class ShrineClamp : QuaySpeaker
{
    override void Tick()
    {
        Super.Tick();
        if (bUseSpecial && players[0].mo && players[0].mo.FindInventory("FerryHome"))
            scale = (1.35,1.35) * (1 + 0.10 * sin(level.time * 6));
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("FerryHome"))
        {
            Note("The line is taut. The ferry is still out there.");
            return true;
        }
        u.SetInventory("ClampFree",1);
        scale=(1,1);
        Note("The false bell falls silent. Beneath the clamp,\nthe scar from the grove. A gate rattles west of the quay.");
        SetStateLabel("Scar");
        bUseSpecial=false;
        return true;
    }
    States { Spawn: VMIL H -1 Bright; Stop; Scar: VGRV H -1 Bright; Stop; }
}
class FerryPassenger : QuaySpeaker
{
    Default { -SOLID -USESPECIAL }
    override void Tick()
    {
        Super.Tick();
        if (!bUseSpecial && players[0].mo && players[0].mo.FindInventory("FerryHome"))
        {
            bUseSpecial=true;
            SetStateLabel("Ashore");
        }
    }
    override String Greeting(Actor u)
    {
        return "Tell my father at the north gate I made it.\nThere was a second boat alongside us.\nWe could hear our own voices from the dark.";
    }
    States { Spawn: TNT1 A -1; Stop; Ashore: VPRT D -1; Stop; }
}

class BoundGuard : RootboundBeast
{
    Default { Scale 0.34; }
    override void Tick()
    {
        Super.Tick();
        if (health>0 && players[0].mo && players[0].mo.FindInventory("ClampFree")) Die(null,null);
    }
    States
    {
    Spawn: DROW A 6 A_Look; Loop;
    See: DROW ABAC 4 A_Chase; Loop;
    Melee:
        DROW D 18 Bright A_FaceTarget;
        DROW E 14 A_CustomMeleeAttack(12,"votl/hit");
        Goto See;
    Pain: DROW F 6 A_Pain; Goto See;
    Death:
        DROW F 3 A_Scream;
        DROW G 3 A_NoBlocking;
        DROW HI 4;
        DROW J -1;
        Stop;
    }
}
