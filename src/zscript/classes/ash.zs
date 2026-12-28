class EmberVessel : VOTLGateSignal {}
class StoredHeat : VOTLGateSignal {}
class StreetWet : VOTLGateSignal {}
class RampFixed : VOTLGateSignal {}
class CoverFixed : VOTLGateSignal {}
class ConvoySafe : VOTLGateSignal {}
class FaceCold : VOTLGateSignal {}
class FurnaceGrounded : VOTLGateSignal {}
class WestLoose : VOTLGateSignal {}
class EastLoose : VOTLGateSignal {}
class SeamOpen : VOTLGateSignal {}

class GrainStack : Actor { States { Spawn: VASH C -1; Stop; } }
class KilnShell : Actor
{
    Default { +USESPECIAL Radius 28; Height 68; }
    override bool Used(Actor u)
    {
        String message="The kiln vents into the western channel.";
        if (level.MapName=="CMP17")
            message="A hollow shell. A copper lead runs under the floor to the west.";
        else if (pos.y>1200) message="The shrine lies beyond the embers.";
        else if (u.FindInventory("StreetWet")) message="The bricks are cooling. Water beads on the clay.";
        Console.MidPrint(null,message);
        return true;
    }
    States { Spawn: VASH F -1; Stop; }
}
class CrossingWagon : Actor
{
    Default { +NOINTERACTION +NOGRAVITY }
    override void Tick()
    {
        Super.Tick();
        if (pos.y>=1216) Destroy();
        else SetOrigin(pos+(0,6,0),false);
    }
    States { Spawn: VASH A -1; Stop; }
}
class AshWagon : Actor
{
    override void Tick()
    {
        Super.Tick();
        if (players[0].mo && players[0].mo.FindInventory("ConvoySafe")) Destroy();
    }
    States { Spawn: VASH A -1; Stop; }
}
class WagonMaster : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("SeamOpen")) return "No hand could reach that far through stone.";
        if (u.FindInventory("ConvoySafe")) return "Every wagon made it. The hearth doors are open.";
        if (!u.FindInventory("StreetWet")) return "Hot enough to burn a wheel clean off.\nThe aqueduct lies past the kiln.";
        return "The granary is east. A pin on each bank.\nTwo knocks on the granary board and we roll.";
    }
    States { Spawn: VASH B -1; Stop; }
}
class RefugeGate : MillControl
{
    bool wet;
    Default { -SOLID -USESPECIAL }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        if (!wet && u.FindInventory("StreetWet"))
        {
            Surface(170,"MWATER",218);
            wet=true;
        }
        if (u.FindInventory("ConvoySafe"))
        {
            Level.ExecuteSpecial(21,self,null,false,171,30,0,0,0);
            Destroy();
        }
    }
    States { Spawn: TNT1 A -1; Stop; }
}
class VesselRack : QuaySpeaker
{
    override bool Used(Actor u)
    {
        u.SetInventory("EmberVessel",1);
        Note("Ember Vessel. The handles stay cold.");
        Destroy();
        return true;
    }
    States { Spawn: VASH D -1 Bright; Stop; }
}
class AshControl : StormSwitch
{
    States { Spawn: VASH E -1 Bright; Stop; Off: VASH E -1; Stop; }
}
class SeizedAxle : AshControl
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("EmberVessel")) Note("A vessel-shaped hollow. The same shape as the urn by the entry.");
        else
        {
            u.SetInventory("StoredHeat",1);
            Surface(173,"HSLATE",145);
            Surface(178,"ASMETAL",247);
            Settle("Heat runs into the urn. Three hot seams lead to the kiln.");
        }
        return true;
    }
}
class FireBox : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("StoredHeat")) Note("Cold ash. A copper pipe leads back to the axle.");
        else
        {
            u.SetInventory("StoredHeat",0);
            u.SetInventory("StreetWet",1);
            SetStateLabel("Fired");
            Surface(172,"MWATER",220);
            Surface(173,"MWATER",205);
            Surface(178,"HSLATE",156);
            bUseSpecial=false;
            Note("The wheel turns. Cold water runs down the evacuation street.");
            A_StartSound("port/quay",CHAN_BODY,CHANF_LOOPING);
        }
        return true;
    }
    States { Spawn: VASH F -1; Stop; Fired: VASH F -1 Bright; Stop; }
}
class BankPin : AshControl
{
    override bool Used(Actor u)
    {
        if (self is 'FarPin')
        {
            Level.ExecuteSpecial(23,self,null,false,175,20,112,0,0);
            u.SetInventory("CoverFixed",1);
            Surface(180,"HPLANK",165);
            Settle("The far panel locks upright.");
        }
        else
        {
            Level.ExecuteSpecial(23,self,null,false,174,20,64,0,0);
            u.SetInventory("RampFixed",1);
            Surface(179,"HPLANK",165);
            Settle("The ramp catches on the opposite bank.");
        }
        return true;
    }
}
class FarPin : BankPin {}
class Clinker : RootboundBeast
{
    Default { Scale 0.28; Health 30; Speed 8; Radius 19; }
    States
    {
    Spawn:
        CLNK A 5 Bright A_Look;
        Loop;
    See:
        CLNK ABAC 4 Bright A_Chase;
        Loop;
    Melee:
        CLNK D 14 Bright A_FaceTarget;
        CLNK E 14 A_CustomMeleeAttack(6,"votl/hit");
        Goto See;
    Pain:
        CLNK F 5 A_Pain;
        Goto See;
    Death:
        CLNK F 3 A_Scream;
        CLNK G 3 A_NoBlocking;
        CLNK HI 4;
        CLNK J -1;
        Stop;
    }
}
class SignalBoard : QuaySpeaker
{
    // Keep the original completed value for existing hub saves.
    const Complete = 3;
    const LastCart = 4;
    Actor first,second;
    int wave,timer;
    Actor crossing;
    Actor Rush(Actor u,int x,int y)
    {
        let attacker=Spawn("Clinker",(x,y,0),ALLOW_REPLACE);
        if (attacker)
        {
            attacker.target=u;
            attacker.SetStateLabel("See");
        }
        return attacker;
    }
    bool wet;
    override bool Used(Actor u)
    {
        if (!u.FindInventory("StreetWet")) Note("The road still burns. No water from the aqueduct.");
        else if (!u.FindInventory("RampFixed")) Note("The ramp chain hangs loose. Red cloth marks the near pin.");
        else if (!u.FindInventory("CoverFixed")) Note("The ramp holds. Across the ford, a second red strip flaps in the heat.");
        else if (!wave)
        {
            wave=1;
            bSolid=false;
            bUseSpecial=false;
            first=Rush(u,-80,896);
            second=Rush(u,72,872);
            Note("Two knocks. Something climbs the ramp.");
            SetStateLabel("Signal");
        }
        return true;
    }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        if (!wet && u.FindInventory("StreetWet")) { Surface(176,"MWATER",218); wet=true; }
        if (!wave || wave==Complete || (first && first.health>0) || (second && second.health>0)) return;
        if (crossing) return;
        if (wave!=LastCart && ++timer<18) return;
        if (wave==1)
        {
            crossing=Spawn("CrossingWagon",(-100,360,0),ALLOW_REPLACE);
            first=Rush(u,144,850);
            second=Rush(u,-140,800);
            timer=0;
            wave=2;
            Note("First cart on the ramp! Fire on the far bank.");
        }
        else if (wave==2)
        {
            wave=LastCart;
            crossing=Spawn("CrossingWagon",(-100,360,0),ALLOW_REPLACE);
            Note("The last cart rolls onto the ramp.");
        }
        else
        {
            wave=Complete;
            u.SetInventory("ConvoySafe",1);
            Spawn("WagonMaster",(0,1088,0),ALLOW_REPLACE);
            Note("The last wagon clears the ford. A bell at the shrine.");
        }
    }
    States { Spawn: VVIL H -1; Stop; Signal: VVIL H 9 A_StartSound("watch/knock",CHAN_BODY); TNT1 A -1 A_StartSound("watch/reply",CHAN_BODY); Stop; }
}
// Follow the west aisle to the raised hearth, then branch to both clamps.
class FurnaceSpark : Actor
{
    Default { +NOINTERACTION +NOGRAVITY Scale 0.42; RenderStyle "Add"; }
    override void Tick()
    {
        Super.Tick();
        if (players[0].mo && players[0].mo.FindInventory("FurnaceGrounded")) Destroy();
    }
    States { Spawn: VORB AB 5 Bright; Loop; }
}
class FurnaceFace : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("ConvoySafe")) Note("The wagons are still on the ford. The furnace strains against their weight.");
        else if (!u.FindInventory("EmberVessel")) Note("The heat would take your hand.");
        else
        {
            u.SetInventory("FaceCold",1);
            Surface(177,"HSLATE",140);
            for (int x=-384; x<=0; x+=32)
                Spawn("FurnaceSpark",(x,448,8),ALLOW_REPLACE);
            for (int y=480; y<864; y+=32)
                Spawn("FurnaceSpark",(0,y,y>=736 ? 24 : 8),ALLOW_REPLACE);
            for (int x=-192; x<=192; x+=32)
                Spawn("FurnaceSpark",(x,864,24),ALLOW_REPLACE);
            Note("The facing cools. Two clamps still hum.");
            bUseSpecial=false;
            bSolid=false;
            SetStateLabel("Cold");
        }
        return true;
    }
    States { Spawn: VASH F -1 Bright; Stop; Cold: TNT1 A -1; Stop; }
}
class FurnaceFeed : AshControl
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("FaceCold")) Note("The furnace burns too hot to touch.");
        else if (!u.FindInventory("GroundRod")) Note("The forked contact fits a grounding rod.");
        else
        {
            u.SetInventory("FurnaceGrounded",1);
            Settle("The current drains away.");
        }
        return true;
    }
}
class FurnaceClamp : AshControl
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("FurnaceGrounded")) Note("The clamp snaps back. Current runs through the floor.");
        else
        {
            if (self is 'EastClamp') u.SetInventory("EastLoose",1);
            else u.SetInventory("WestLoose",1);
            Settle("The iron gives way.");
            if (u.FindInventory("WestLoose") && u.FindInventory("EastLoose"))
            {
                u.SetInventory("SeamOpen",1);
                Spawn("StoneHand",(0,960,16),ALLOW_REPLACE);
                Note("A third clamp. The hand fastening it is inside the wall.");
            }
        }
        return true;
    }
}
class EastClamp : FurnaceClamp {}
class FurnaceSilent : VOTLGateSignal {}
class StoneHand : QuaySpeaker
{
    bool warned;
    override bool Used(Actor u)
    {
        if (level.MapName=="CMP18")
        {
            Note("Warm on this side. The path back lies under the brass arch.");
            return true;
        }
        if (!u.FindInventory("FurnaceSilent")) Note("The warden still holds the other end.");
        else if (!warned)
        {
            warned=true;
            Note("The road turns under your feet.\nUse the hand again to cross. You can still return.");
        }
        else Level.ExecuteSpecial(74,u,null,false,118,0,0,0,0);
        return true;
    }
    States { Spawn: VASH I -1 Bright; Stop; }
}
class AshReader : QuaySpeaker
{
    bool open;
    override String Greeting(Actor u)
    {
        if (level.MapName=="CMP14") return "A cold hearth. Six dents in the frost.";
        if (level.MapName=="CMP15")
        {
            if (open) return "The clay is still soft. The prints are centuries old.";
            if (!u.FindInventory("StoredHeat") && !u.FindInventory("StreetWet"))
                return "Frost outlines a door in the bricks. At its foot,\na round hollow the size of the kiln vessel.";
            open=true;
            Level.ExecuteSpecial(21,self,null,false,181,24,0,0,0);
            A_StartSound("votl/door",CHAN_BODY);
            return "The clay drinks the warmth. A room exhales.";
        }
        if (level.MapName=="CMP16") return "Tiny chalk wheels. Someone measured a way out for the children.";
        return "The donor's crest. On the back, a list of winters without fire.";
    }
    States { Spawn: VVIL H -1; Stop; }
}
class ClayImpression : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        return "A hundred palms pressed into wet clay.\nOld hands, small hands. The same scar on every one.";
    }
    States { Spawn: VGRV H -1 Bright; Stop; }
}
class FurnaceWarden : ThornBearer
{
    Default { Scale 0.36; Health 60; }
    States
    {
    Spawn:
        FRGE A 5 A_Look;
        Loop;
    See:
        FRGE A 6 A_FaceTarget;
        FRGE A 0 A_JumpIfTargetInLOS("Missile");
        Loop;
    Missile:
        FRGE D 34 Bright A_FaceTarget;
        FRGE E 54 A_SpawnProjectile("ThornShot",44);
        Goto See;
    Pain:
        FRGE F 5 A_Pain;
        Goto See;
    Death:
        FRGE F 0 { if (players[0].mo) players[0].mo.SetInventory("FurnaceSilent",1); }
        FRGE F 3 A_Scream;
        FRGE G 3 A_NoBlocking;
        FRGE HI 4;
        FRGE J -1;
        Stop;
    }
}
