class RootboundBeast : VOTLMeleeEnemy
{
    Default
    { Scale 0.32;
        Health 60;
        Height 66;
        Radius 28;
        Speed 10;
        PainChance 64;
        +NOBLOOD
        Tag "Rootbound Beast";
    }

    States
    {
    Spawn:
        ROOT A 5 A_LookEx(0, 0, 0, 1000);
        Loop;
    See:
        ROOT A 3 A_Chase;
        ROOT A 0 A_JumpIfCloser(400, "Windup");
        ROOT B 3 A_Chase;
        ROOT B 0 A_JumpIfCloser(400, "Windup");
        ROOT A 3 A_Chase;
        ROOT A 0 A_JumpIfCloser(400, "Windup");
        ROOT C 3 A_Chase;
        ROOT C 0 A_JumpIfCloser(400, "Windup");
        Loop;
    Melee:
    Windup:
        ROOT D 0 A_FaceTarget;
        ROOT D 24 Bright A_StartSound("votl/hurt", CHAN_BODY);
        ROOT AAABBBAAACCCAAABBB 1
        {
            State nextFrame = null;
            if (CheckMeleeRange())
            {
                A_CustomMeleeAttack(12, "votl/hit");
                return ResolveState("Recover");
            }
            // Lock heading throughout the rush. A sidestep beats it.
            A_ChangeVelocity(18, 0, 0, CVF_RELATIVE | CVF_REPLACE);
            return nextFrame;
        }
    Recover:
        ROOT A 28 A_Stop;
        Goto See;
    Pain:
        ROOT F 0 A_Stop;
        ROOT F 5 Bright A_Pain;
        Goto See;
    Death:
        ROOT F 0 A_Stop;
        ROOT F 3 A_Scream;
        ROOT G 3 A_NoBlocking;
        ROOT HI 4;
        ROOT J -1;
        Stop;
    }
}

class OrchardTree : RoadOak { States { Spawn: VORC E -1; Stop; } }

class SluiceKey : Key
{
    Default
    {
        Radius 18;
        Height 32;
        Inventory.PickupMessage "Sluice key. A wooden gate drops behind the shed.";
        Inventory.PickupSound "votl/pickup";
        Inventory.Icon "VORCF0";
    }
    States { Spawn: VORC F -1 Bright; Stop; }
}

class OrchardWicket : Actor
{
    bool bOpened;
    States { Spawn: TNT1 A -1; Stop; }
    override void Tick()
    {
        Super.Tick();
        if (!bOpened && players[0].mo && players[0].mo.FindInventory("SluiceKey"))
        {
            bOpened = true;
            Level.ExecuteSpecial(21, self, null, false, 72, 24, 0, 0, 0);
        }
    }
}

class KeeperGrave : VillageSpeaker
{
    bool open;
    override String Greeting(Actor visitor)
    {
        if (!open && visitor.FindInventory("RoadToken"))
        {
            open=true;
            Level.ExecuteSpecial(21,self,null,false,74,24,0,0,0);
            A_StartSound("votl/door",CHAN_BODY);
            return "The tree on the token fits. Water wells up behind the stone.";
        }
        if (visitor.FindInventory("RoadToken") && visitor.FindInventory("WitnessLantern"))
            return "In the blue light a man shuts the sluice.\nA black root runs upstream beneath his feet.";
        if (visitor.FindInventory("RoadToken"))
            return "The token fits the hollow exactly.\nBeneath it: Bring a light that remembers.";
        return "A keeper of trees lies here.\nA round hollow interrupts the carving.";
    }
    States { Spawn: VORC G -1; Stop; }
}

class KeeperEcho : VillageSpeaker
{
    override String Greeting(Actor visitor)
    {
        if (visitor.FindInventory("WitnessLantern"))
            return "An old man holds the sluice shut. A second pair of hands\nholds it from below. Neither can let go.";
        return "Someone knocks twice under the boards.\nA moment later your knuckles do the same.";
    }
    States { Spawn: VGRV H -1 Bright; Stop; }
}

class OrchardApples : Health
{
    Default { Inventory.Amount 20; Inventory.MaxAmount 100; }
}

class PickerBasket : CustomInventory
{
    Default
    {
        +INVENTORY.ALWAYSPICKUP
        Inventory.PickupMessage "Picker's basket: apples and four charges.";
        Inventory.PickupSound "votl/pickup";
    }
    States
    {
    Spawn:
        VORC H -1;
        Stop;
    Pickup:
        TNT1 A 0 A_GiveInventory("VOTLAmmo", 4);
        TNT1 A 0 A_GiveInventory("OrchardApples", 1);
        Stop;
    }
}

class MillLatch : VillageSpeaker
{
    bool lowered;
    override bool Used(Actor user)
    {
        if (!user || !user.player) return false;
        if (!user.FindInventory("SluiceKey"))
        {
            Console.MidPrint(null, "An apple branch is stamped into the brass.");
            return true;
        }
        if (!lowered)
        {
            Level.ExecuteSpecial(21, user, null, false, 73, 24, 0, 0, 0);
            lowered = true;
            bUseSpecial = false;
            A_StartSound("votl/door", CHAN_BODY);
            SetStateLabel("Open");
            Console.MidPrint(null, "The mill gate opens.");
        }
        return true;
    }
    Default { -SOLID Radius 44; }
    States
    {
    Spawn:
        VORC F -1 Bright;
        Stop;
    Open:
        TNT1 A -1;
        Stop;
    }
}
