class ThornShot : VOTLTestProjectile
{
    Default { Speed 11; Damage 1; }
    override int DoSpecialDamage(Actor victim, int amount, Name kind)
    {
        return 8;
    }
}

class ThornBearer : VOTLRangedEnemy
{
    // Signal damage independently of the random pain state and its stun.
    int lastHealth;
    override void Tick()
    {
        Super.Tick();
        if (health > 0 && health < lastHealth)
            Spawn("ThornImpact",pos+(0,0,height*0.65),ALLOW_REPLACE);
        lastHealth=health;
    }
    Default
    { Scale 0.34;
        Health 90;
        Radius 21;
        Height 72;
        PainChance 70;
        +NOBLOOD
        Tag "Thorn Bearer";
    }
    States
    {
    Spawn:
        THRN A 5 A_LookEx(0, 0, 0, 0, 360);
        Loop;
    See:
        THRN A 6 A_FaceTarget;
        THRN A 0 A_JumpIfTargetInLOS("Missile");
        Loop;
    Missile:
        THRN D 31 Bright A_FaceTarget;
        THRN D 0 A_StartSound("votl/hurt",CHAN_WEAPON);
        THRN E 9 Bright A_SpawnProjectile("ThornShot",40);
        THRN E 5 Bright A_SpawnProjectile("ThornShot",40);
        THRN D 45;
        Goto See;
    Pain:
        THRN F 5 A_Pain;
        Goto See;
    Death:
        THRN F 3 A_Scream;
        THRN G 3 A_NoBlocking;
        THRN HI 4;
        THRN J -1;
        Stop;
    }
}

class ThornImpact : Actor
{
    Default { +NOGRAVITY +NOINTERACTION Scale 1.8; RenderStyle "Add"; }
    States { Spawn: VORB CDE 2 Bright; Stop; }
}

class FlourSacks : Actor { States { Spawn: VMIL I -1; Stop; } }
class MillReversed : VOTLGateSignal {}
class MillPrimed : VOTLGateSignal {}
class MillRestored : VOTLGateSignal {}
class WitnessLantern : Key
{
    Default
    {
        Radius 22;
        Height 48;
        Inventory.Icon "VMILE0";
        Inventory.PickupMessage "Witness Lantern. Water rushes under the bridge toward town.";
        Inventory.PickupSound "votl/pickup";
    }
    States { Spawn: VMIL E -1 Bright; Stop; }
}

class MillControl : VillageSpeaker
{
    Default { Radius 20; Height 44; }
    void Surface(int tag, String material, int light, bool above=false)
    {
        let it = level.CreateSectorTagIterator(tag);
        int i;
        while ((i=it.Next()) >= 0)
        {
            let sec = level.sectors[i];
            sec.SetTexture(above ? Sector.ceiling : Sector.floor, TexMan.CheckForTexture(material));
            sec.SetLightLevel(light);
        }
    }
    bool Restored()
    {
        return players[0].mo && players[0].mo.FindInventory("MillRestored") != null;
    }
}

class MillDivider : MillControl
{
    int readyAt;
    override bool Used(Actor user)
    {
        if (Restored())
        {
            Console.MidPrint(null,"Both channels are running.");
            return true;
        }
        if (level.time < readyAt) return true;
        readyAt=level.time+6;
        bool right = !user.FindInventory("MillReversed");
        user.SetInventory("MillReversed",right ? 1 : 0);
        user.SetInventory("MillPrimed",1);
        Surface(88,right?"VPLANK":"MWATER",right?248:221);
        Level.ExecuteSpecial(37,self,null,false,88,32,right?80:96,0,0);
        Surface(83,right?"VRPATH":"MWATER",right?157:245);
        Surface(84,right?"MWATER":"VRPATH",right?245:157);
        Surface(85,"MMASON",118,true);
        if (right) SetStateLabel("RightFlow");
        else SetStateLabel("Spawn");
        A_StartSound("votl/button",CHAN_BODY);
        Console.MidPrint(null,right?"The grove fills. Water drains from the west trough.\nIron scrapes against the boards.":"The well fills. The grove runs dry.");
        return true;
    }
    States
    {
    Spawn:
        VMIL G -1;
        Stop;
    RightFlow:
        VMIL N -1;
        Stop;
    }
}

class MillBypass : MillControl
{
    Default { -SOLID }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        bool visible=!Restored() && (self is 'WorkshopCrank' ||
            (u.FindInventory("MillReversed") && floorz<=80));
        if (visible && bInvisible) A_StartSound("port/high",CHAN_ITEM);
        bInvisible=!visible;
        bUseSpecial=visible;
    }
    override bool Used(Actor user)
    {
        if (Restored()) return true;
        if (!(self is 'WorkshopCrank') && !user.FindInventory("MillReversed"))
        {
            Console.MidPrint(null,"The ring strains against the current.");
            return true;
        }
        Level.ExecuteSpecial(37,self,null,false,88,32,96,0,0);
        user.SetInventory("MillRestored",1);
        Surface(88,"MWATER",245);
        Surface(83,"MWATER",245);
        Surface(84,"MWATER",245);
        Surface(81,"MWATER",220);
        Level.ExecuteSpecial(23,self,null,false,81,12,40,0,0);
        Level.ExecuteSpecial(23,self,null,false,82,12,48,0,0);
        A_StartSound("votl/door",CHAN_BODY);
        Console.MidPrint(null,"Both channels fill. A blue flame catches on the east gallery.");
        bUseSpecial=false;
        bSolid=false;
        SetStateLabel("Open");
        return true;
    }
    States
    {
    Spawn:
        VMIL H -1 Bright;
        Stop;
    Open:
        TNT1 A -1;
        Stop;
    }
}

class WorkshopCrank : MillBypass
{
    States { Spawn: VPRT M -1 Bright; Stop; }
}

class MillWheel : MillControl
{
    Default { -SOLID +USESPECIAL }
    bool AshWheel() { return level.MapName=="CMP14" || level.MapName=="CMP15"; }
    bool Running()
    {
        if (!AshWheel()) return Restored();
        return players[0].mo && players[0].mo.FindInventory("StreetWet") != null;
    }
    override String Greeting(Actor visitor)
    {
        if (Running()) return "The wheel turns under the weight of the water.";
        if (!AshWheel()) return "Dry paddles. The channels meet on the upper gallery.";
        if (level.MapName=="CMP14") return "The paddles are dry. The channel runs west.";
        if (visitor.FindInventory("StoredHeat")) return "The axle turns freely. The kiln beyond it is drawing air.";
        return "The axle is hot enough to blister the wood.";
    }
    States
    {
    Spawn:
        VMIL D 4 A_JumpIf(Running(),"Turning");
        Loop;
    Turning:
        VMIL DJKLM 4;
        Loop;
    }
}

class MillLamp : MillControl
{
    Default { -SOLID -USESPECIAL }
    override void Tick()
    {
        Super.Tick();
        if (Restored())
        {
            Spawn("WitnessLantern",Pos,ALLOW_REPLACE);
            // Mark the newly usable return crossing, not the sunken bridge.
            Spawn("RoadCloth",(-665,-64,0),ALLOW_REPLACE);
            Spawn("RoadLantern",(-512,-54,0),ALLOW_REPLACE);
            Spawn("RoadLantern",(128,54,0),ALLOW_REPLACE);
            Destroy();
        }
    }
    States { Spawn: VTRD L -1; Stop; }
}

class VillageFlow : MillControl
{
    Default { -SOLID -USESPECIAL }
    override void Tick()
    {
        Super.Tick();
        if (Restored())
        {
            Surface(87,"MWATER",238);
            Destroy();
        }
    }
    States { Spawn: TNT1 A -1; Stop; }
}

class MillTestCup : MillControl
{
    override bool Used(Actor user)
    {
        Surface(85,"MMASON",112,true);
        SetStateLabel("Pour");
        Console.MidPrint(null,"The stone overhead darkens before the water falls.");
        return true;
    }
    States
    {
    Spawn:
        VGRV I -1;
        Stop;
    Pour:
        VGRV I 24;
        VGRV I 44 A_StartSound("votl/pickup",CHAN_BODY);
        VGRV I 1 { Surface(85,"STNFLOOR",184,true); }
        Goto Spawn;
    }
}

class WorkshopRing : MillControl
{
    Default { -SOLID Radius 24; }
    override bool Used(Actor user)
    {
        Level.ExecuteSpecial(21,self,null,false,86,24,0,0,0);
        A_StartSound("votl/door",CHAN_BODY);
        Console.MidPrint(null,"A shaft runs from the workshop crank to both channels.");
        Destroy();
        return true;
    }
    States { Spawn: VMIL H -1; Stop; }
}

class CasterLens : CustomInventory
{
    Default
    {
        +INVENTORY.ALWAYSPICKUP
        Inventory.PickupMessage "Caster lens. Capacity increased by 20.";
        Inventory.PickupSound "votl/pickup";
    }
    States
    {
    Spawn:
        VMIL F -1 Bright;
        Stop;
    Pickup:
        TNT1 A 0 A_GiveInventory("VOTLAmmo", 10);
        TNT1 A 0
        {
            let rounds = FindInventory("VOTLAmmo");
            if (rounds) rounds.MaxAmount += 20;
        }
        Stop;
    }
}

class CellarPlan : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        return "A plan of the mill. Someone circled an iron ring\nbelow the waterline on the west wall.";
    }
    States { Spawn: VVIL H -1; Stop; }
}
