class VOTLStatusBar : BaseStatusBar
{
	HUDFont mItemFont;

	override void Init()
	{
		Super.Init();

		Font fnt = SmallFont;
		mItemFont = HUDFont.Create(fnt, fnt.GetCharWidth("0"), Mono_CellLeft);
	}

	// The automap recalls evidence from this region, never future objectives.
	String FieldNote(Actor h)
	{
		if (level.MapName >= "CMP21")
		{
			if (h.FindInventory("WatchBegun")) return "";
			if (h.FindInventory("NarrowWay")) return "The stream runs free. The stone can shelter the bank.";
			if (h.FindInventory("BypassOpen")) return "The water moves. The brass still strains.";
			if (h.FindInventory("PatternShown")) return "The shelter stopped the current and the reaching hand.";
			if (h.FindInventory("OrderBroken")) return "The order has ended. The pressure remains.";
			if (h.FindInventory("LeftSlack") || h.FindInventory("RightSlack")) return "A slack cable takes a lane out of the charge.";
			if (level.MapName == "CMP22") return "Two copper tracks run from the winches.";
			if (h.FindInventory("ArchTurned") && h.FindInventory("HornSilent")) return "The timber paths meet at the open dispatch gate.";
			if (h.FindInventory("BellAnswered") && !h.FindInventory("ArchTurned")) return "The mooring line went slack at the wheel.";
			if (h.FindInventory("ArchTurned")) return "The western arch is quiet. The eastern horn still listens.";
			if (h.FindInventory("HornSilent")) return "The horn is silent. Empty armor still marches west.";
		}
		else if (level.MapName >= "CMP18")
		{
			if (h.FindInventory("OathEnded")) return "The last guard has laid down his duty.";
			if (h.FindInventory("ShelterPattern")) return "The host kept the wind out without smothering the flame.";
			if (h.FindInventory("TrayFree")) return level.MapName=="CMP19" ? "The serving hatch smells of the kitchen." : "The server sat down. Bread is still warm in the kitchen.";
			if (h.FindInventory("HouseCold")) return "Lifting the roof seal froze the kitchen.";
			if (h.FindInventory("TraySeen")) return "The server signed for one shift. His tray keeps coming back.";
		}
		else if (level.MapName >= "CMP14")
		{
			if (h.FindInventory("SeamOpen")) return "A hand inside the stone holds the last clamp.";
			if (h.FindInventory("FurnaceGrounded")) return "The clamps no longer pull against each other.";
			if (h.FindInventory("FaceCold")) return "One live feed runs west from both clamps.";
			if (h.FindInventory("ConvoySafe")) return "The last cart crossed. A bell rang at the shrine.";
			if (h.FindInventory("RampFixed") && h.FindInventory("CoverFixed") && h.FindInventory("StreetWet")) return "Both banks hold. The carts wait for two knocks.";
			if (h.FindInventory("StoredHeat")) return "Heat runs along the pipe from the axle to the kiln.";
			if (level.MapName=="CMP16" && h.FindInventory("RampFixed")) return "The ramp holds. A second pin stands on the far bank.";
			if (level.MapName=="CMP16" && h.FindInventory("CoverFixed")) return "The far panel holds. The ramp chain hangs loose.";
			if (h.FindInventory("StreetWet")) return "Water reaches the street. The ford has two pins.";
		}
		else if (level.MapName >= "CMP10")
		{
			if (h.FindInventory("StormStill")) return level.MapName=="CMP13" ? "The west passage leads back to the station." : "The west shutter at the station is open.";
			if (level.MapName=="CMP12") return "The pilgrims touched blue fire and the steps rose.";
			if (level.MapName=="CMP13" && !h.FindInventory("GroundRod")) return "A forked rod glows beside the copper screen.";
			if (h.FindInventory("GunQuiet") && h.FindInventory("GuardQuiet")) return "Both copper feeds are cold. The ring is still live.";
			if (h.FindInventory("GunQuiet")) return "The gun fell silent. The guard is still bound.";
			if (h.FindInventory("GuardQuiet")) return "The guard is free. The gun still turns.";
			if (level.MapName=="CMP11" && h.FindInventory("YardPower")) return "The rail stop woke the freight lift.";
		}
		else if (level.MapName >= "CMP06")
		{
			if (h.FindInventory("ClampFree")) return "A gate opened west of the quay.";
			if (h.FindInventory("FerryHome")) return "A bell rings through the sanctuary's east passage.";
			if (h.FindInventory("TideBell")) return "One rope trembles when the bell sounds.";
			if (level.MapName=="CMP08" && h.FindInventory("OarMount")) return "A boat waits behind the records shutter.";
			if (level.MapName=="CMP07" && !h.FindInventory("DockReady"))
			{
				if (h.FindInventory("FloatFree")) return "The chain rings against the far rim.";
				if (h.FindInventory("BasinLow")) return "The basin drained. Something caught beneath the float.";
			}
			if (h.FindInventory("OarMount") && h.FindInventory("DockReady")) return "The landing holds. The mount bears the same split oar.";
			if (h.FindInventory("OarMount")) return "The mount fits the split oar. The landing is still sunk.";
			if (h.FindInventory("DockReady")) return "The landing holds. A split oar is cut into the socket.";
			if (h.FindInventory("FloatFree")) return "The float pulls against its chain.";
			if (h.FindInventory("BasinLow")) return "The basin drained. Something caught beneath the float.";
		}
		else
		{
			if (h.FindInventory("GroveStill")) return "The roots let go of the north road.";
			if (h.FindInventory("KeeperAwake")) return "A drop rang in the chipped cup on the south bank.";
			if (level.MapName=="CMP05")
			{
				String wet="Water in the carving:";
				if (h.FindInventory("PrunedMemory")) wet.AppendFormat(" branch");
				if (h.FindInventory("DrawnMemory")) wet.AppendFormat(" cup");
				if (h.FindInventory("PouredMemory")) wet.AppendFormat(" drop");
				if (wet!="Water in the carving:") return wet;
				return "Dry channels cut into the bank of the pool.";
			}
			if (h.FindInventory("WitnessLantern"))
			{
				if (level.MapName == "CMP04") return "The west bridge leads back to Wayfarer's Rest.";
				if (level.MapName == "CMP02") return "Water runs east from the north road into the roots.";
				return "The grove answered the blue flame.";
			}
			if (h.FindInventory("MillRestored")) return "Both channels run. A blue flame caught in the east gallery.";
			if (h.FindInventory("MillReversed")) return "Iron scraped beneath the west trough as it drained.";
			if (h.FindInventory("MillPrimed")) return "The divider feeds one channel at a time.";
			if (h.FindInventory("SluiceKey")) return "The key from the orchard bears the miller's mark.";
		}
		return "";
	}

	override void Draw(int state, double TicFrac)
	{
		Super.Draw(state, TicFrac);

		if (CPlayer == null || CPlayer.mo == null)
		{
			return;
		}

		if (level.MapName.Left(3) == "CMP")
		{
			BeginHUD();
			let hero = VOTLPlayer(CPlayer.mo);
			if (hero && hero.finalTicks > 0)
			{
				int t = hero.finalTicks;
				Screen.Dim("Black",min(1.,t/70.),0,0,Screen.GetWidth(),Screen.GetHeight());
				if (t >= 80 && t < 268)
				{
					DrawString(mItemFont,"They kept the road open.",(0,-12),DI_SCREEN_CENTER|DI_TEXT_ALIGN_CENTER,Font.CR_GOLD);
					if (t >= 146)
						DrawString(mItemFont,"You kept the watch.",(0,10),DI_SCREEN_CENTER|DI_TEXT_ALIGN_CENTER,Font.CR_GOLD);
				}
				return;
			}
			if (automapactive && hero)
			{
				String note=FieldNote(hero);
				if (note!="")
				{
					Fill(Color(208,13,12,16),0,38,640,26,DI_SCREEN_LEFT_TOP);
					DrawString(mItemFont,note,(12,45),DI_SCREEN_LEFT_TOP,Font.CR_GOLD);
				}
			}
			else if (hero && hero.health > 0 && hero.useInReach)
			{
				for (int y = -5; y <= 5; y++)
				{
					int half = 5 - abs(y);
					Fill(Color(210,25,16,8), -half-1, y, half*2+3, 1, DI_SCREEN_CENTER);
					Fill(Color(255,255,214,111), -half, y, half*2+1, 1, DI_SCREEN_CENTER);
				}
			}
			if (level.MapName == "CMP01" || (level.MapName == "CMP22" && hero.pos.y > 3000)) return;
			let charges = CPlayer.mo.FindInventory("VOTLAmmo");
			DrawString(mItemFont, String.Format("Health %d    Charges %d", CPlayer.mo.Health,
				charges != null ? charges.Amount : 0), (12, -20), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
			if (level.MapName >= "CMP18")
			{
				if (hero.FindInventory("ShelterPattern"))
					DrawString(mItemFont, "Shelter", (12,-34), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
				return;
			}
			if (level.MapName >= "CMP14")
			{
				if (hero.FindInventory("EmberVessel"))
					DrawString(mItemFont, hero.FindInventory("StoredHeat") ? "Ember Vessel: hot" : "Ember Vessel",
						(12,-34), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
				return;
			}
			if (level.MapName >= "CMP10")
			{
				if (hero.FindInventory("GroundRod"))
					DrawString(mItemFont, "Grounding Rod", (12,-34), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
				return;
			}
			if (level.MapName >= "CMP06")
			{
				if (hero.FindInventory("DockReady"))
					DrawString(mItemFont, "Landing secured", (12,-34), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
				if (hero.FindInventory("OarMount"))
					DrawString(mItemFont, hero.FindInventory("TideBell") ? "Tide Bell" : "Split Oar mount",
						(12,-48), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
				return;
			}
			if (CPlayer.mo.FindInventory("SluiceKey"))
				DrawString(mItemFont, "Sluice key", (12, -34), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
			if (CPlayer.mo.FindInventory("WitnessLantern"))
				DrawString(mItemFont, "Witness Lantern", (12, -48), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
			return;
		}
		bool hasKey = CPlayer.mo.FindInventory("VOTLHubKey") != null;
		bool gateOpen = CPlayer.mo.FindInventory("VOTLGateSignal") != null;
		bool hubDoorOpen = CPlayer.mo.FindInventory("VOTLHubDoorSignal") != null;
		let ammo = CPlayer.mo.FindInventory("VOTLAmmo");
		int bullets = ammo != null ? ammo.Amount : 0;

		BeginHUD();
		DrawString(mItemFont, String.Format("Key: %s", hasKey ? "yes" : "no"),
			(12, -62), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
		DrawString(mItemFont, String.Format("Third gate: %s", gateOpen ? "open" : "closed"),
			(12, -48), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
		DrawString(mItemFont, String.Format("Hub door: %s", hubDoorOpen ? "open" : "closed"),
			(12, -34), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);
		DrawString(mItemFont, String.Format("Ammo: %d", bullets),
			(12, -20), DI_SCREEN_LEFT_BOTTOM, Font.CR_GOLD);

		let dialog = CPlayer.mo.FindInventory("VOTLDialogueState");
		if (dialog != null)
		{
			DrawDialogueBox(dialog.Amount);
		}
	}

	void DrawDialogueBox(int page)
	{
		Fill(Color(225, 8, 8, 10), -286, -150, 572, 112, DI_SCREEN_CENTER_BOTTOM);
		Fill(Color(255, 216, 182, 98), -286, -150, 572, 2, DI_SCREEN_CENTER_BOTTOM);
		Fill(Color(255, 216, 182, 98), -286, -40, 572, 2, DI_SCREEN_CENTER_BOTTOM);
		Fill(Color(255, 216, 182, 98), -286, -150, 2, 112, DI_SCREEN_CENTER_BOTTOM);
		Fill(Color(255, 216, 182, 98), 284, -150, 2, 112, DI_SCREEN_CENTER_BOTTOM);

		DrawString(mItemFont, "Lantern Keeper", (-270, -139), DI_SCREEN_CENTER_BOTTOM, Font.CR_GOLD);

		if (page == 1)
		{
			DrawString(mItemFont, "The stones remember every door that has opened here.", (-270, -120), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "If you listen long enough, the hub begins to answer back.", (-270, -106), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Choose what to ask:", (-270, -88), DI_SCREEN_CENTER_BOTTOM, Font.CR_GOLD);
			DrawString(mItemFont, "Fire: What is this place?", (-252, -70), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Alt-fire: What should I do next?", (-252, -56), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Use: leave the conversation.", (-252, -42), DI_SCREEN_CENTER_BOTTOM, Font.CR_GOLD);
		}
		else if (page == 2)
		{
			DrawString(mItemFont, "This court is a knot between older paths.", (-270, -116), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Each spoke returns changed, and each return teaches the hub a new shape.", (-270, -102), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Press Enter, Space, or Esc to close.", (-270, -70), DI_SCREEN_CENTER_BOTTOM, Font.CR_GOLD);
		}
		else
		{
			DrawString(mItemFont, "Carry what you find back to the center.", (-270, -116), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Locks, switches, and memory all matter more than the shortest path.", (-270, -102), DI_SCREEN_CENTER_BOTTOM, Font.CR_UNTRANSLATED);
			DrawString(mItemFont, "Press Enter, Space, or Esc to close.", (-270, -70), DI_SCREEN_CENTER_BOTTOM, Font.CR_GOLD);
		}
	}
}
