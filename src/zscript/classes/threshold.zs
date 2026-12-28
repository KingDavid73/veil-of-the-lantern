class BellAnswered : VOTLGateSignal {}
class ArchTurned : VOTLGateSignal {}
class HornSilent : VOTLGateSignal {}
class LeftSlack : VOTLGateSignal {}
class RightSlack : VOTLGateSignal {}
class OrderBroken : VOTLGateSignal {}
class PatternShown : VOTLGateSignal {}
class BypassOpen : VOTLGateSignal {}
class NarrowWay : VOTLGateSignal {}
class WatchBegun : VOTLGateSignal {}

class GateScout : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        if (u.FindInventory("HornSilent") && u.FindInventory("ArchTurned")) return "The ranks have stopped. One order is still coming through.";
        if (u.FindInventory("ArchTurned")) return "No more carts. The horn still hears our feet.";
        if (u.FindInventory("HornSilent")) return "The light has gone out. The carts still carry armor to the arch.";
        return "The horn to the east hears us. The carts to the west carry nobody.\nWhen they reach the arch, the armor gets up.";
    }
    States { Spawn: VEND A -1; Stop; }
}
class EmptyArch : Actor { States { Spawn: VEND E -1 Bright; Stop; } }
class DryMooring : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("TideBell")) Note("An empty berth. No water for miles.");
        else
        {
            u.SetInventory("BellAnswered",1);
            A_StartSound("port/low",CHAN_BODY);
            Note("The Bell answers from the storehouse. The wheel comes loose.");
            bUseSpecial=false;
        }
        return true;
    }
    States { Spawn: VPRT J -1 Bright; Stop; }
}
class DispatchWheel : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("BellAnswered")) Note("A mooring line holds it. The same knot as the ferryman's.");
        else
        {
            u.SetInventory("ArchTurned",1);
            Surface(201,"HPLANK",143);
            Surface(214,"HPLANK",236);
            Level.ExecuteSpecial(21,self,null,false,203,32,0,0,0);
            Note("The chain falls slack. No more ranks will come through.");
            A_StartSound("watch/winch",CHAN_ITEM);
            bUseSpecial=false;
            scale=(0.8,0.55);
        }
        return true;
    }
    States { Spawn: VEND F -1; Stop; }
}
class HollowRank : VOTLMeleeEnemy
{
    Default { Scale 0.35; Health 32; Height 72; Speed 8; +NOBLOOD }
    States
    {
    Spawn:
        RANK A 6 A_Look;
        Loop;
    See:
        RANK ABAC 4 A_Chase;
        Loop;
    Melee:
        RANK D 18 Bright A_FaceTarget;
        RANK E 14 A_CustomMeleeAttack(7,"votl/hit");
        Goto See;
    Pain:
        RANK F 6 A_Pain;
        Goto See;
    Death:
        RANK F 3 A_Scream;
        RANK G 3 A_NoBlocking;
        RANK HI 4;
        RANK J -1;
        Stop;
    }
}
class TrackingEye : ThornBearer
{
    Default { Scale 1.0; +INVULNERABLE -COUNTKILL Speed 0; }
    override void Tick()
    {
        Super.Tick();
        if (players[0].mo && players[0].mo.FindInventory("HornSilent")) Destroy();
    }
    States
    {
    Spawn:
        VEND D 6 A_Look;
        Loop;
    See:
        VEND D 8 A_FaceTarget;
        VEND D 0 A_JumpIfTargetInLOS("Missile");
        Loop;
    Missile:
        VEND D 44 Bright A_FaceTarget;
        VEND D 1 A_StartSound("port/high",CHAN_BODY);
        VEND D 4 A_SpawnProjectile("ThornShot",42);
        VEND D 81 A_SpawnProjectile("ThornShot",42);
        Goto See;
    }
}
class Receiver : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("GroundRod")) Note("A forked socket in the horn.");
        else
        {
            u.SetInventory("HornSilent",1);
            Surface(202,"HSLATE",120);
            Surface(215,"HPLANK",236);
            Level.ExecuteSpecial(21,self,null,false,204,32,0,0,0);
            Level.ExecuteSpecial(21,self,null,false,205,32,0,0,0);
            Note("The pulse folds back into the lens. A door opens to the east.");
            bUseSpecial=false;
            scale=(1,0.48);
        }
        return true;
    }
    States { Spawn: VEND D -1 Bright; Stop; }
}
class ReserveSweep : MillControl
{
    Default { -SOLID -USESPECIAL }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u || u.pos.x<630 || u.pos.y<396) return;
        if (!u.FindInventory("ArchTurned"))
        {
            for(int k=0;k<2;k++)
            {
                let troop=Spawn("HollowRank",(750+k*130,927,0),ALLOW_REPLACE);
                if (troop) { troop.target=u; troop.SetStateLabel("See"); }
            }
            A_StartSound("port/mid",CHAN_BODY);
        }
        Destroy();
    }
    States { Spawn: TNT1 A -1; Stop; }
}
class DustEcho : QuaySpeaker
{
    override String Greeting(Actor u)
    {
        SetStateLabel("Trace");
        return "Your print fades first. The taller one waits.";
    }
    States { Spawn: VGRV H -1 Bright; Stop; Trace: VEND B 78; VGRV H -1; Stop; }
}
class DispatchGate : QuaySpeaker
{
    Default { -SOLID }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (u && u.FindInventory("ArchTurned") && u.FindInventory("HornSilent"))
        {
            Level.ExecuteSpecial(21,self,null,false,206,32,0,0,0);
            Destroy();
        }
    }
    override String Greeting(Actor u) { return "An ear and a hollow helmet are pressed into the bar."; }
    States { Spawn: VEND F -1; Stop; }
}
class TensionWheel : QuaySpeaker
{
    Default { -SOLID }
    override bool Used(Actor u)
    {
        if (self is 'RightWheel') u.SetInventory("RightSlack",1);
        else u.SetInventory("LeftSlack",1);
        Surface(self is 'RightWheel'?208:207,"HPLANK",162);
        Note("The cable goes slack. Someone draws breath.");
        A_StartSound("watch/winch",CHAN_ITEM);
        SetStateLabel("Free");
        bUseSpecial=false;
        bSolid=false;
        return true;
    }
    States
    {
    Spawn: VEND F -1 Bright; Stop;
    Free:
        VEND G 3
        {
            if (players[0].mo && players[0].mo.FindInventory("OrderBroken"))
                SetStateLabel("Released");
        }
        Loop;
    Released:
        VEND G 28 Bright;
    Vanish:
        VEND G 1 A_FadeOut(0.035);
        Loop;
    }
}
class RightWheel : TensionWheel {}
class OldOrder : QuaySpeaker
{
    bool heard;
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!heard && u && u.pos.y>0)
        {
            heard=true;
            Console.MidPrint(null,"A voice: Wait. There are still people on the line.\nMalakar looks at them. Open it, he says again.");
        }
    }
    override String Greeting(Actor u)
    {
        if (u.FindInventory("OrderBroken")) return "I can hear the river again.";
        return "When the copper shines, he charges. The winches hold us here.";
    }
    States { Spawn: VEND G -1; Stop; }
}
class OrderCommander : HollowRank
{
    bool right;
    int lane;
    Default { Scale 0.49; Health 135; Radius 30; Height 105; PainChance 0; }
    void LightLane(int tag,int amount)
    {
        let it=level.CreateSectorTagIterator(tag);
        int i;
        while ((i=it.Next())>=0) level.sectors[i].SetLightLevel(amount);
    }
    States
    {
    Spawn:
        CMDR A 5
        {
            let u=players[0].mo;
            if (u && u.pos.y>140 && u.health>0) { target=u; SetStateLabel("Wind"); }
        }
        Loop;
    Wind:
        CMDR A 0 Bright
        {
            let u=players[0].mo;
            bool l=u.FindInventory("LeftSlack")!=null;
            bool r=u.FindInventory("RightSlack")!=null;
            if (l && r) { health=0; Die(u,u); return; }
            right=l || (!r && !right);
            lane=right?208:207;
            LightLane(lane,255);
            angle=270;
            A_StartSound("port/low",CHAN_BODY);
        }
        CMDR DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD 1 Bright
        {
            double dx=(right?256:-256)-pos.x;
            A_ChangeVelocity(clamp(dx,-16.,16.),0,0,CVF_REPLACE);
        }
        CMDR AAAABBBBAAAACCCCAAAABBBBAAAACCCCAAAA 1
        {
            A_ChangeVelocity(0,-21,0,CVF_REPLACE);
            if (target && Distance2D(target)<68)
            {
                A_CustomMeleeAttack(14,"votl/hit");
                SetStateLabel("Recover");
            }
        }
        Goto Recover;
    Recover:
        CMDR A 0 { A_Stop(); LightLane(lane,145); }
        CMDR A 43;
        CMDR AAAABBBBAAAACCCCAAAABBBBAAAACCCCAAAABBBBAAAA 1
        {
            A_ChangeVelocity(0,clamp(832.-pos.y,0.,18.),0,CVF_REPLACE);
        }
        CMDR A 1 A_Stop;
        Goto Spawn;
    Death:
        CMDR A 1
        {
            A_Stop();
            A_NoBlocking();
            if (lane) LightLane(lane,145);
            players[0].mo.SetInventory("OrderBroken",1);
            Console.MidPrint(null,"The commander's voice falls silent. The captives breathe.\nBeyond the gate, something still pushes through.");
            A_StartSound("watch/lock",CHAN_BODY);
            Level.ExecuteSpecial(21,self,null,false,209,32,0,0,0);
        }
        CMDR F 3 Bright A_Scream;
        CMDR GHIJ 4;
    Unravel:
        CMDR J 1 A_FadeOut(0.025);
        Loop;
    }
}
class Fracture : QuaySpeaker

{
    override String Greeting(Actor u) { return "Two brothers. The same warning.\nFrom this side of the crack it sounds like fear."; }
    States { Spawn: VEND G -1; Stop; }
}

class WatchArch : Actor
{
    Default { +NOINTERACTION +NOGRAVITY }
    States { Spawn: VARC A -1; Stop; }
}

class BrassEye : ThornBearer
{
    Default { Scale 0.28; Health 54; Height 60; Tag "Brass Eye"; +NOGRAVITY }
    States
    {
    Spawn: BRSE AB 6 A_Look; Loop;
    See:
        BRSE AB 8 A_FaceTarget;
        BRSE A 0 A_JumpIfTargetInLOS("Missile");
        Loop;
    Missile:
        BRSE D 30 Bright A_StartSound("port/high",CHAN_BODY);
        BRSE E 0 A_SpawnProjectile("ThornShot",32,0,-13);
        BRSE E 0 A_SpawnProjectile("ThornShot",32,0,13);
        BRSE E 52 A_SpawnProjectile("ThornShot",32);
        Goto See;
    Pain: BRSE F 5 Bright; Goto See;
    Death:
        BRSE F 3 A_Scream;
        BRSE G 3 A_NoBlocking;
        BRSE HI 4;
        BRSE J -1;
        Stop;
    }
}

class ColdRunner : HollowRank
{
    Default { Scale 0.34; Health 38; Speed 14; Tag "Rimebound"; }
    States
    {
    Spawn: RIME A 5 A_Look; Loop;
    See:
        RIME AB 3 A_Chase;
        RIME AC 3 Bright A_Chase;
        Loop;
    Melee:
        RIME D 13 Bright A_FaceTarget;
        RIME E 12 A_CustomMeleeAttack(10,"votl/hit");
        Goto See;
    Pain: RIME F 6 Bright; Goto See;
    Death:
        RIME F 3 A_Scream;
        RIME G 3 A_NoBlocking;
        RIME HI 4;
        RIME J -1;
        Stop;
    }
}
