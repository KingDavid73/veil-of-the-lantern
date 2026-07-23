class VOTLStatusBar : BaseStatusBar
{
	HUDFont mItemFont;

	override void Init()
	{
		Super.Init();

		Font fnt = SmallFont;
		mItemFont = HUDFont.Create(fnt, fnt.GetCharWidth("0"), Mono_CellLeft);
	}

	override void Draw(int state, double TicFrac)
	{
		Super.Draw(state, TicFrac);

		if (CPlayer == null || CPlayer.mo == null)
		{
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
