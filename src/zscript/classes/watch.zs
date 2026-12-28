class LivingBranch : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("PatternShown")) Note("A hand reaches down into a stream. A child just beyond it.");
        else
        {
            u.SetInventory("BypassOpen",1);
            Surface(210,"MWATER",235);
            Surface(216,"MWATER",221);
            Surface(217,"HBRASS",255);
            Note("The shallow stream moves again. The brass wheel strains against its pin.");
            SetStateLabel("Loose");
            bUseSpecial=false;
        }
        return true;
    }
    States { Spawn: VEND F -1; Stop; Loose: VGRV H -1 Bright; Stop; }
}
class DeepBranch : QuaySpeaker
{
    override bool Used(Actor u)
    {
        if (!u.FindInventory("PatternShown")) Note("Two currents meet beneath the handprint.");
        else if (!u.FindInventory("BypassOpen")) Note("A child's sleeve is caught in the still water across the channel.");
        else
        {
            u.SetInventory("NarrowWay",1);
            Surface(211,"HSLATE",130);
            Surface(217,"HSLATE",130);
            Surface(210,"MWATER",248);
            SetStateLabel("Loose");
            Note("The brass falls still. She wades toward the bank.\nThe bell can bear the strain now.");
            bUseSpecial=false;
        }
        return true;
    }
    States { Spawn: VEND F -1; Stop; Loose: VGRV H -1 Bright; Stop; }
}
class ProtectionStone : QuaySpeaker
{
    int shelterTicks;
    override void Tick()
    {
        Super.Tick();
        if (shelterTicks<=0) return;
        if (--shelterTicks==35) Surface(213,"HBRASS",255);
        if (shelterTicks==0)
        {
            Level.ExecuteSpecial(37,self,null,false,213,48,0,0,0);
            Surface(213,"HPLANK",202);
            A_StartSound("votl/door",CHAN_BODY);
        }
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("ShelterPattern")) Note("The host's handprint is still warm.");
        else if (!u.FindInventory("PatternShown"))
        {
            Surface(210,"HSLATE",126);
            Surface(211,"HSLATE",126);
            Surface(216,"MWATER",246);
            Surface(217,"HSLATE",126);
            u.SetInventory("PatternShown",1);
            Note("The surge stops. So does the hand reaching for the child.");
        }
        else if (!u.FindInventory("BypassOpen"))
        {
            u.TakeInventory("PatternShown",1);
            Surface(210,"MWATER",223);
            Surface(211,"HBRASS",215);
            Surface(216,"HPLANK",189);
            Surface(217,"HPLANK",189);
            Note("You lift your hands. The water runs. Her fingers move again.");
        }
        else if (!u.FindInventory("NarrowWay")) Note("Water runs under the stone. The brass still shakes.");
        else if (u.FindInventory("WatchBegun")) Note("Only the little stream is moving.");
        else if (!shelterTicks && Level.ExecuteSpecial(37,self,null,false,213,64,128,0,0))
        {
            shelterTicks=210;
            Surface(213,"HSLATE",158);
            Note("Stone rises against the high walk. The stream keeps running.");
        }
        return true;
    }
    States { Spawn: VEND H -1 Bright; Stop; }
}
class RiverFamily : Actor
{
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u) return;
        if (u.FindInventory("NarrowWay"))
        {
            if (pos.x < -128) SetOrigin((pos.x+2,pos.y,0),false);
        }
        else if (!u.FindInventory("PatternShown"))
            SetOrigin((pos.x,1984+12*sin(level.time*3),-8),false);
    }
    States { Spawn: VEND I -1 Bright; Stop; }
}
class VeilShadow : Actor
{
    Default { +NOINTERACTION +NOGRAVITY }
    States { Spawn: VMAL A -1 Bright; Stop; }
}
class WatchSeal : VeilShadow
{
    States { Spawn: VSEA A -1 Bright; Stop; }
}
class WatchBell : QuaySpeaker
{
    int wave;
    int pressure;
    int turnTime;
    Actor shadow, seal;
    void HoldBoundary()
    {
        // Allow time to turn from the flanking attacker without taking camera control.
        let u=players[0].mo;
        if (!pressure && u && ++turnTime<105 &&
            abs(deltaangle(u.angle,atan2(2550-u.pos.y,-u.pos.x)))>40) return;
        pressure++;
        if (pressure==1)
        {
            shadow=Spawn("VeilShadow",(0,2660,0),ALLOW_REPLACE);
            A_StartSound("port/low",CHAN_BODY,0,1,0);
            Surface(211,"HBRASS",255);
        }
        if (shadow)
        {
            double surge=min(1.,pressure/44.)*clamp((113-pressure)/57.,0.,1.);
            shadow.scale=(1,1)*(0.5+surge*0.55);
            shadow.SetOrigin((0,2660-145*surge,5),false);
        }
        if (pressure==44)
        {
            seal=Spawn("WatchSeal",(0,2460,12),ALLOW_REPLACE);
            A_StartSound("watch/lock",CHAN_BODY,0,1,0);
            Surface(210,"MWATER",255);
            Surface(211,"HSLATE",100);
            level.ChangeSky(TexMan.CheckForTexture("FDAY"),level.skytexture2);
        }
        if (seal)
            seal.scale=(1,1)*(0.82+0.08*sin(pressure*14));
        if (pressure==112)
        {
            if (shadow) shadow.Destroy();
            Note("Malakar cannot cross. Somewhere beyond the gap, a bucket fills.");
            A_StartSound("port/high",CHAN_ITEM);
            Level.ExecuteSpecial(21,self,null,false,212,32,0,0,0);
            players[0].mo.SetInventory("WatchBegun",1);
        }
        if (pressure>=112 && seal)
        {
            double shrink=clamp((pressure-112)/45.,0.,1.);
            seal.scale=(1,1)*(0.88-0.46*shrink);
            seal.SetOrigin((0,2460,12+145*shrink),false);
        }
        if (pressure==157) wave=4;
    }
    Array<Actor> ranks;
    Actor Send(class<Actor> kind, int x, int y, int h)
    {
        let troop=Spawn(kind,(x,y,h),ALLOW_REPLACE);
        if (troop)
        {
            troop.target=players[0].mo;
            troop.SetStateLabel("See");
            ranks.Push(troop);
        }
        return troop;
    }
    override bool Used(Actor u)
    {
        if (!u.FindInventory("NarrowWay")) Note("The great current would tear the bell apart.");
        else if (!wave)
        {
            wave=1;
            A_StartSound("port/low",CHAN_BODY);
            for(int x=-3;x<=3;x+=2) Send("HollowRank",x*100,2570,0);
            Send("CinderHound",-470,2360,0);
            Send("CinderHound",470,2360,0);
            bUseSpecial=false;
            bSolid=false;
            SetStateLabel("Rung");
        }
        return true;
    }
    override void Tick()
    {
        Super.Tick();
        if (wave==3) { HoldBoundary(); return; }
        if (!wave || wave==4) return;
        for(int i=0;i<ranks.Size();i++)
            if (ranks[i] && ranks[i].health>0) return;
        ranks.Clear();
        if (wave==1)
        {
            wave=2;
            Spawn("PickerBasket",(0,2192,0),ALLOW_REPLACE);
            Send("ThornBearer",640,2432,80);
            Send("ColdRunner",-510,1880,0);
            Send("ColdRunner",-530,2100,0);
            Send("BladeMantle",150,2520,0);
            Send("PyreAcolyte",-340,2540,0);
            Note("A light on the high walk. Ice by the bypass.\nThe stone can shield you from the high walk.");
        }
        else
        {
            wave=3;
            Note("The gate buckles inward.");
        }
    }
    States { Spawn: VPRT N -1; Stop; Rung: TNT1 A -1; Stop; }
}
class SafeRoad : VOTLGateSignal {}
class RoadFarewell : VOTLGateSignal {}
class LastRail : QuaySpeaker
{
    bool called;
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (u && !called && u.pos.y>3250 && !u.FindInventory("SafeRoad"))
        {
            called=true;
            SetStateLabel("Knock");
        }
    }
    override bool Used(Actor u)
    {
        u.SetInventory("SafeRoad",1);
        bUseSpecial=false;
        SetStateLabel("Knock");
        return true;
    }
    States
    {
    Spawn:
        VVIL H -1;
        Stop;
    Knock:
        VVIL H 5 Bright A_StartSound("watch/knock",CHAN_BODY);
        VVIL H 4;
        VVIL H 5 Bright A_StartSound("watch/reply",CHAN_BODY);
        Goto Spawn;
    }
}
class LastCart : RoadCart
{
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u || !u.FindInventory("RoadFarewell")) return;
        bSolid=false;
        double line=pos.y<3950?120.:256.;
        SetOrigin((pos.x+clamp(line-pos.x,-1.5,1.5),pos.y+2.5,0),false);
        if (pos.y>4352) Destroy();
    }
}

class RoadTraveler : QuaySpeaker
{
    int delay;
    override String Greeting(Actor u)
    {
        delay=125;
        if (u.FindInventory("SafeRoad")) return "Two knocks. Gran taught me that.\nI'll tell the carters they can come through.";
        return "Gran planted the trees by the well.\nShe said there used to be a watchman here.";
    }
    override void Tick()
    {
        Super.Tick();
        let u=players[0].mo;
        if (!u || (!u.FindInventory("RoadFarewell") && !u.FindInventory("SafeRoad"))) return;
        if (++delay<(u.FindInventory("RoadFarewell")?35:175)) return;
        bSolid=false;
        bUseSpecial=false;
        SetOrigin((pos.x+(pos.y>3890?0.95:0.),pos.y+2.8,0),false);
        if (pos.y>4352) Destroy();
    }
    States { Spawn: VEND I -1 Bright; Stop; }
}

// The alarm comes from the court. Turning back answers it; lingering also works.
class LastWatch : Actor
{
    int elapsed;
    override void Tick()
    {
        Super.Tick();
        let u=VOTLPlayer(players[0].mo);
        if (!u || u.health<=0 || !u.FindInventory("WatchBegun")) return;
        if (u.finalTicks>0)
        {
            if (++u.finalTicks==285)
            {
                u.player.cheats &= ~CF_TOTALLYFROZEN;
                Level.ExecuteSpecial(243,u,null,false,0,0,0,0,0);
            }
            return;
        }
        if (!elapsed && u.pos.y<3450 && !u.FindInventory("SafeRoad")) return;
        if (u.pos.y<3000) return;
        elapsed++;
        if (elapsed==1) A_StartSound("port/quay",CHAN_BODY);
        if (elapsed==210)
        {
            u.SetInventory("RoadFarewell",1);
            Console.MidPrint(null,u.FindInventory("SafeRoad")?
                "The cart rolls on. Two knocks come back from the bend.":
                "A voice by the well: Save a place for me on the cart!");
        }
        if ((elapsed==218 || elapsed==227) && u.FindInventory("SafeRoad"))
            A_StartSound("watch/reply",CHAN_BODY);
        if (elapsed==360 || elapsed==410)
        {
            A_StartSound("port/low",CHAN_BODY,1,0);
            if (elapsed==360) Console.MidPrint(null,"Behind you, the warning bell of the Veil.");
        }
        if (elapsed>=630 || (elapsed>=440 && sin(u.angle)<-0.55))
        {
            u.finalTicks=1;
            u.player.cheats |= CF_TOTALLYFROZEN;
        }
    }
    States { Spawn: TNT1 A -1; Stop; }
}
