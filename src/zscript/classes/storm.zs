class YardPower : VOTLGateSignal {}
class GroundRod : VOTLGateSignal {}
class GunQuiet : VOTLGateSignal {}
class GuardQuiet : VOTLGateSignal {}
class StormStill : VOTLGateSignal {}

class FreightCar : Actor { States { Spawn: VSTM B -1; Stop; } }
class RidgeFlag : Actor { States { Spawn: VSTM C -1; Stop; } }
class BrokenHalo : Actor { States { Spawn: VSTM E -1 Bright; Stop; } }
class ColdBowl : Actor { States { Spawn: VSTM G -1 Bright; Stop; } }

class RidgeEngineer : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("StormStill")) return "The shutter's clear. There, beyond the fields.\nThey're marching on the granaries.";
        return "The freight cage follows the copper down to the yard.\nThe pilgrims touched the blue fires. Stone rose underfoot.";
    }
    States { Spawn: VSTM A -1; Stop; }
}

class StormSwitch : QuaySpeaker
{
    Default { Scale 0.82; }
    void Settle(String message)
    {
        scale=(0.63,0.54);
        bUseSpecial=false;
        bSolid=false;
        SetStateLabel("Off");
        Note(message);
    }
    States { Spawn: VSTM F -1 Bright; Stop; Off: VSTM F -1; Stop; }
}

class StormPulse : MillControl
{
    Default { -SOLID -USESPECIAL }
    int count;
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        bool station=level.MapName=="CMP10";
        if (station && u.FindInventory("StormStill"))
        {
            Level.ExecuteSpecial(21,self,null,false,131,32,0,0,0);
            Level.ExecuteSpecial(21,self,null,false,132,32,0,0,0);
            Surface(130,"HPLANK",174);
            Destroy();
            return;
        }
        if (!station && u.FindInventory("YardPower")) { Destroy(); return; }
        count=(count+1)%165;
        int id=station ? 130 : 133;
        if (count==55)
        {
            Surface(id,"HGLASS",255);
            A_StartSound("votl/pistol",CHAN_BODY);
        }
        if (count==65) Surface(id,"HBRASS",155);
    }
    States { Spawn: TNT1 A -1; Stop; }
}

class RailStop : StormSwitch
{
    override bool Used(Actor u)
    {
        u.SetInventory("YardPower",1);
        Surface(133,"HGLASS",255);
        Surface(135,"HGLASS",230);
        Settle("The pit sings. The freight cage rattles awake.");
        return true;
    }
}

class FreightLift : StormSwitch
{
    bool high;
    override void BeginPlay()
    {
        Super.BeginPlay();
        Spawn("RoadBell",(0,1320,128),ALLOW_REPLACE);
    }
    // Recall the empty cage when returning along the lower freight lane.
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (high && u && u.pos.y<928 && u.pos.z<32 && pos.z>=128)
        {
            if (Level.ExecuteSpecial(20,self,null,false,134,20,128,0,0))
                high=false;
        }
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("YardPower")) Note("No current. The copper runs back to the iron stop.");
        else if (Level.ExecuteSpecial(high?20:23,self,null,false,134,20,128,0,0))
        {
            high=!high;
            A_StartSound("votl/door",CHAN_BODY);
        }
        return true;
    }
    Default { -SOLID }
}
class FirstOffering : StormSwitch
{
    override void BeginPlay()
    {
        Super.BeginPlay();
        if (self is 'SecondOffering')
        {
            // A visible destination framed by the two summit banners.
            Spawn("RoadBell",(384,1456,160),ALLOW_REPLACE);
        }
        else
        {
            Spawn("PickerBasket",(-704,1216,0),ALLOW_REPLACE);
        }
    }
    override void Tick()
    {
        Super.Tick();
        if (bUseSpecial) scale=(1,1) * (1.05 + 0.09*sin(level.time*6));
    }
    override bool Used(Actor u)
    {
        bool upper=self is 'SecondOffering';
        int baseTag=upper ? 145 : 140;
        Surface(upper?137:136,"HGLASS",233);
        for(int n=0;n<5;n++)
        {
            Level.ExecuteSpecial(23,self,null,false,baseTag+n,12,16*(n+1),0,0);
            Surface(baseTag+n,"HCOBBLE",242);
        }
        Settle(upper ? "The last steps rise. A bell waits between the banners."
                     : "Stone steps rise between the flags. Footfalls, but no feet.");
        return true;
    }
    States { Spawn: VSTM G -1 Bright; Stop; Off: VGRV H -1 Bright; Stop; }
}
class SecondOffering : FirstOffering {}

class RodRack : QuaySpeaker
{
    override bool Used(Actor u)
    {
        u.SetInventory("GroundRod",1);
        Note("Grounding Rod. A spark leaps toward the broken contact.");
        Destroy();
        return true;
    }
    States { Spawn: VSTM D -1 Bright; Stop; }
}
class ScreenContact : StormSwitch
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("GroundRod")) Note("A forked recess. The rack holds its twin.");
        else
        {
            Level.ExecuteSpecial(21,self,null,false,150,48,0,0,0);
            Settle("Two live feeds. One sets the gun turning. One binds the guard.");
        }
        return true;
    }
}
class GunContact : StormSwitch
{
    override bool Used(Actor u)
    {
        if (self is 'GuardContact')
        {
            u.SetInventory("GuardQuiet",1);
            Surface(154,"HSLATE",118);
            Settle("The chain slips free. The guard folds its hands.");
        }
        else
        {
            u.SetInventory("GunQuiet",1);
            Surface(153,"HSLATE",118);
            Settle("The barrel falls silent.");
        }
        return true;
    }
}
class GuardContact : GunContact {}

class RepairBook : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (level.MapName=="CMP10") return "A column moves below the station.\nThree crooked pegs in the cartwright's wagon.";
        if (level.MapName=="CMP12") return "A warm bunk. A fourth bowl.\nOnly three keepers in the register.";
        if (level.MapName=="CMP11") return "An old mounting scar. The gun once faced the sea.";
        return "Each repair leaves a wider gap.\nThe current still crosses it.";
    }
    States { Spawn: VVIL H -1; Stop; }
}
class ThirdContact : StormSwitch
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("GunQuiet") || !u.FindInventory("GuardQuiet"))
            Note("The ring pulls against the live feed.");
        else
        {
            u.SetInventory("StormStill",1);
            Surface(151,"HPLANK",160);
            Surface(155,"HGLASS",234);
            A_StartSound("port/low",CHAN_VOICE);
            Level.ExecuteSpecial(21,self,null,false,152,32,0,0,0);
            Settle("The storm breaks over the pit. The west passage opens.");
        }
        return true;
    }
}
class CrownGun : ThornBearer
{
    Default { Scale 1.0; Speed 0; +INVULNERABLE -COUNTKILL Height 100; Radius 32; }
    override void Tick()
    {
        Super.Tick();
        if (bShootable && players[0].mo && players[0].mo.FindInventory("GunQuiet"))
        {
            bShootable=false;
            target=null;
            SetStateLabel("Still");
        }
    }
    States
    {
    Spawn:
        VSTM H 5 A_Look;
        Loop;
    See:
        VSTM H 6 A_FaceTarget;
        VSTM H 0 A_JumpIfTargetInLOS("Missile");
        Loop;
    Missile:
        VSTM H 34 Bright A_FaceTarget;
        VSTM H 1 A_StartSound("votl/pistol",CHAN_BODY);
        VSTM H 65 A_SpawnProjectile("ThornShot",44);
        Goto See;
    Still:
        VSTM H -1;
        Stop;
    }
}
class CrownGuard : RootboundBeast
{
    Default { Scale 0.41; Speed 6; Health 160; Height 88; }
    override void Tick()
    {
        Super.Tick();
        if (bShootable && players[0].mo && players[0].mo.FindInventory("GuardQuiet"))
        {
            bShootable=false;
            bSolid=false;
            target=null;
            SetStateLabel("Still");
        }
    }
    States
    {
    Spawn:
        CRGD A 5 A_Look;
        Loop;
    See:
        CRGD ABAC 4 A_Chase;
        Loop;
    Melee:
        CRGD D 19 Bright A_FaceTarget;
        CRGD E 4 A_CustomMeleeAttack(12,"votl/hit");
        CRGD D 24;
        Goto See;
    Pain:
        CRGD F 4 A_Pain;
        Goto See;
    Death:
        CRGD F 3 A_Scream;
        CRGD G 3 A_NoBlocking;
        CRGD HI 4;
        CRGD J -1;
        Stop;
    Still:
        CRGD G -1;
        Stop;
    }
}
