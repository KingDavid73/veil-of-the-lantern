class PrunedMemory : VOTLGateSignal {}
class DrawnMemory : VOTLGateSignal {}
class PouredMemory : VOTLGateSignal {}
class KeeperAwake : VOTLGateSignal {}
class GroveStill : VOTLGateSignal {}
class CartsCalled : VOTLGateSignal {}

class GroveLight : Actor { States { Spawn: VGRV J -1 Bright; Stop; } }
class RootArch : Actor { States { Spawn: VGRV K -1; Stop; } }

class GroveRelief : MillControl
{
    bool lit;
    Default { Radius 24; Height 76; }
    virtual void Remember(Actor user) {}
    override bool Used(Actor user)
    {
        if (!user || !user.player) return false;
        if (!user.FindInventory("WitnessLantern"))
        {
            Console.MidPrint(null,"The grooves are cold. Bring the light from the mill.");
            return true;
        }
        bool last=false;
        if (!lit)
        {
            lit = true;
            Remember(user);
            Surface(self is 'PruningStone' ? 94 : self is 'DrawingStone' ? 95 : 96,"MWATER",247);
            SetStateLabel("Witnessed");
            if (user.FindInventory("PrunedMemory") && user.FindInventory("DrawnMemory") &&
                user.FindInventory("PouredMemory"))
            {
                user.SetInventory("KeeperAwake",1);
                last=true;
            }
        }
        A_StartSound("votl/pickup",CHAN_BODY);
        String memory=Greeting(user);
        if (last) memory.AppendFormat("\nA drop rings in the chipped cup on the south bank.");
        Console.MidPrint(null,memory);
        return true;
    }
    States { Witnessed: VGRV H -1 Bright; Stop; }
}

class PruningStone : GroveRelief
{
    override void Remember(Actor user) { user.SetInventory("PrunedMemory",1); }
    override String Greeting(Actor visitor)
    {
        return "Your hands are old. The shears know the joint.\nOne black branch falls. The tree lives.";
    }
    States { Spawn: VGRV E -1; Stop; }
}
class DrawingStone : GroveRelief
{
    override void Remember(Actor user) { user.SetInventory("DrawnMemory",1); }
    override String Greeting(Actor visitor)
    {
        return "You lift a brimming cup. A child drinks first.\nAt your feet the roots draw tight.";
    }
    States { Spawn: VGRV F -1; Stop; }
}
class OfferingStone : GroveRelief
{
    override void Remember(Actor user) { user.SetInventory("PouredMemory",1); }
    override String Greeting(Actor visitor)
    {
        return "Your thumb finds the chip in the rim.\nYou tip the last mouthful back into the pool.";
    }
    States { Spawn: VGRV G -1; Stop; }
}

class ChippedCup : VillageSpeaker
{
    Default { Radius 18; Height 34; }
    override bool Used(Actor user)
    {
        if (!user || !user.player) return false;
        if (!user.FindInventory("KeeperAwake"))
        {
            String dry="Still dry on the rim:";
            if (!user.FindInventory("PrunedMemory")) dry.AppendFormat("  A branch.");
            if (!user.FindInventory("DrawnMemory")) dry.AppendFormat("  A cup.");
            if (!user.FindInventory("PouredMemory")) dry.AppendFormat("  A drop.");
            Console.MidPrint(null,dry);
        }
        else if (!user.FindInventory("GroveStill"))
        {
            user.SetInventory("GroveStill",1);
            A_StartSound("votl/pickup",CHAN_BODY);
            Console.MidPrint(null,"The cup whispers: Wayfarer's Rest.\nFar off, roots crack. A wagon bell answers.");
        }
        else Console.MidPrint(null,"A dry cup. The sound of a deep river.");
        return true;
    }
    bool answered;
    override void Tick()
    {
        Super.Tick();
        let hero = players[0].mo;
        if (hero && hero.FindInventory("KeeperAwake") && !hero.FindInventory("GroveStill"))
        {
            if (!answered) { A_StartSound("port/high",CHAN_BODY); answered=true; }
            scale = (1.25,1.25) * (1 + 0.10 * sin(level.time * 6));
        }
        else scale = (1,1);
    }
    States { Spawn: VGRV I -1 Bright; Stop; }
}

class FragmentedKeeper : Actor
{
    int stage;
    Default
    { Scale 0.51;
        Monster;
        -COUNTKILL
        -SOLID
        -SHOOTABLE
        +NOGRAVITY
        Health 80;
        Radius 26;
        Height 112;
        Speed 7;
        PainChance 80;
        +NOBLOOD
        Tag "Fragmented Keeper";
        DeathSound "votl/death";
    }
    override void Tick()
    {
        Super.Tick();
        let hero=players[0].mo;
        if (!hero || health<=0 || stage==2) return;
        if (hero.FindInventory("GroveStill"))
        {
            stage=2;
            bShootable=false;
            bSolid=false;
            target=null;
            SetStateLabel("Kneel");
        }
        else if (stage==0 && hero.FindInventory("KeeperAwake"))
        {
            stage=1;
            target=hero;
            bShootable=true;
            bSolid=true;
            SetStateLabel("Rise");
        }
    }
    States
    {
    Spawn:
        TNT1 A -1;
        Stop;
    Rise:
        KPER A 140 Bright A_FaceTarget;
        KPER A 105 A_StartSound("votl/door",CHAN_BODY);
        Goto See;
    See:
        KPER ABAC 4 A_Chase;
        Loop;
    Melee:
        KPER D 20 Bright A_FaceTarget;
        KPER E 4 A_CustomMeleeAttack(12,"votl/hit");
        KPER D 25;
        Goto See;
    Pain:
        KPER F 5 A_StartSound("votl/hurt",CHAN_BODY);
        Goto See;
    Kneel:
        KPER G -1;
        Stop;
    Death:
        KPER F 3 A_Scream;
        KPER G 3 A_NoBlocking;
        KPER HI 4;
        KPER J -1;
        Stop;
    }
}

class ListeningRoots : Actor
{
    bool revealed;
    override void Tick()
    {
        Super.Tick();
        if (players[0].mo && players[0].mo.FindInventory("GroveStill") && !revealed)
        {
            revealed=true;
            SetStateLabel("Listen");
        }
    }
    States
    {
    Spawn:
        TNT1 A -1;
        Stop;
    Listen:
        VGRV M 175 Bright;
        Stop;
    }
}

class FourthPrint : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        return "This one was wet when you arrived.\nThe smallest finger is on the wrong side.";
    }
    States { Spawn: VGRV H -1 Bright; Stop; }
}
class GroveCarving : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        return "A wheel. A stair. A ring under the waterline.\nThe same cut runs through the mill's west wall.";
    }
    States { Spawn: VGRV L -1; Stop; }
}

class GrovePass : MillControl
{
    bool open;
    Default { -SOLID Radius 50; }
    override String Greeting(Actor visitor)
    {
        return "The roots curl around an empty lamp.\nThe glass bears the miller's mark.";
    }
    override void Tick()
    {
        Super.Tick();
        if (!open && Restored() && players[0].mo.FindInventory("WitnessLantern"))
        {
            open=true;
            Surface(93,"MWATER",231);
            Level.ExecuteSpecial(21,self,null,false,91,32,0,0,0);
            Destroy();
        }
    }
    States { Spawn: VTRD L -1; Stop; }
}

class NorthRoots : VillageSpeaker
{
    Default { -SOLID Radius 94; Height 96; }
    override void BeginPlay()
    {
        Super.BeginPlay();
        // Keep the use target on the approach side of the closed gate.
        SetOrigin(pos-(0,38,0),false);
    }
    override String Greeting(Actor visitor)
    {
        if (visitor.FindInventory("MillRestored"))
            return "Roots grip the gate. Behind you, water runs east.";
        return "Roots strain against the boards. The ditch is bone dry.";
    }
    override void Tick()
    {
        Super.Tick();
        if (players[0].mo && players[0].mo.FindInventory("GroveStill"))
        {
            Level.ExecuteSpecial(21,self,null,false,92,24,0,0,0);
            Destroy();
        }
    }
    States { Spawn: VGRV K -1; Stop; }
}
