# Changelog

## 1.13.2

- **Fixed:** with ArkInventory's `outfit("Name")` rules, items could show up on the wrong outfit's bar after switching outfits until you pressed ArkInventory's Refresh. The bags now sort themselves again once the swap is done (after combat if you're fighting).
- **Fixed:** with Chonky Character Sheet, the Outfitter window opened on top of the wider character sheet, and the slot checkboxes were hidden behind its slot rows. The window now opens beside it and the checkboxes show.
- Thanks jsabin69 for finding these and sending the fixes (issue #23).

## 1.13.1

- **Fixed:** druids who already used Outfitter didn't get the new Druid: Aquatic Form outfit on their list (only new characters did). It now shows up once after updating; if you delete it, it stays gone. Thanks MiaAliceSuh (issue #22).

## 1.13.0

- **New:** a Druid: Aquatic Form outfit, worn while you're in Aquatic Form (like the other form outfits, with the same options in its automation settings). Thanks MiaAliceSuh (issue #21).

## 1.12.4

- **Fixed:** the Shaman: Ghost Wolf outfit didn't go on for Enhancement shamans with Improved Ghost Wolf. Outfitter now spots Ghost Wolf by its name and icon too, and one buff it can't read no longer stops it from seeing the buffs after it. Thanks nick1192 (issue #19).

## 1.12.3

- **Fixed:** hovering a ring, trinket or one-hand weapon while wearing two showed the outfit comparison on top of one of the game's two comparisons. It now goes after them, on whichever side has room. Thanks marsui20393 (issue #18).

## 1.12.2

- **Fixed:** with the Gamepad UI on, after "Update to current items", "Rebuild" or "Delete" in an outfit's menu, closing the character window or backing out of a menu said "OutfitterForever has been blocked from an action only available to the Blizzard UI". Outfitter now asks these questions in its own small window instead of the game's popup. The controller moves into it: A picks a button, B answers no. Thanks patnodewf for the taint log (issue #16).

## 1.12.1

- **Fixed:** the red close button didn't show in the Blizzard window style (the metal frame's corner was drawn over it).

## 1.12.0

- **New:** a Blizzard window style. Display → Colors → Window style → Blizzard gives Outfitter's window the game's own look, like the character window: metal frame, rock background, the logo in a round portrait, the red close button and red buttons. It switches straight away; pick Forever to go back. The color styles and your own colors are for the Forever style.

## 1.11.4

- **Fixed:** ArkInventory rules like `outfit("Resto")` didn't find Outfitter Forever's outfits (ArkInventory looked for an addon called "Outfitter"). They work now, and the bags sort again when you add, change, rename or delete an outfit. ItemRack and Equipment Manager sets still work in the same rule.

## 1.11.3

- **Fixed:** generating or rebuilding an outfit for a stat other than Strength, Agility, Stamina, Intellect or Spirit said "no items with that stat were found". Spell Healing, Spell Damage, Spell Power, Attack Power, armor, hit, crit, dodge, parry, block, defense, mana and health regeneration, resistances and item level are all read from your gear now, including "Equip:" lines like "Increases healing done by up to 15". Attack Power and Ranged Attack Power are in the stat list too.
- **Fixed:** the Outfits / Options / Display tabs at the top of the window could show no names when you use a font of your own. The text is drawn again once the font has loaded.
- **Fixed:** after any error in a delayed task, Outfitter's other delayed tasks stopped for the rest of the session.

## 1.11.2

From a player's report, thank you!

- **Fixed:** the ranged slot (idols, librams, totems, bows, guns, wands and thrown weapons) could be missing its checkbox when editing an outfit, so a Druid's idol was never part of an outfit and never swapped. The checkbox is always there now.

## 1.11.1

From a player's idea, thank you!

- **Changed:** arrows and bullets in Odds 'n Ends now show as one line per kind instead of one line for every stack. Ammo that one of your outfits uses isn't listed there at all.
- **Fixed:** an item from an outfit you deleted or changed now shows up in Odds 'n Ends straight away, instead of only after your bags changed.

## 1.11.0

From a player's idea, thank you!

- **New:** "Stat changes for outfit items" option on the Tooltips page of Options (off by default). When you compare an item, the comparisons with your outfits' items now also show the green and red +/- stat changes, the same way the game shows them for the item you're wearing. Handy for checking an upgrade for gear you aren't wearing right now. It needs "Outfits in item comparisons" on.

## 1.10.0

From a bear tank's idea, thank you!

- **New:** three dungeon options in the Bear Form and Cat Form outfits' automation settings. They also count raids.
  - **Don't equip in dungeons:** shifting into that form inside a dungeon doesn't change your gear. Tick it on Cat to keep your tank gear on while you shift to Cat.
  - **Keep on in dungeons (any form):** leaving the form inside a dungeon doesn't take the outfit off.
  - **Wear when entering a dungeon:** the outfit goes on whenever you zone into a dungeon, including from a summon, in any form. If you arrive in a fight, it goes on when the fight ends.

## 1.9.9

From a controller player's report, thank you!

- **Fixed:** with the Gamepad UI on, pressing A on a menu line with an arrow (Key Binding, Title, Outfit display, Bank, Script) showed its submenu, but the cursor couldn't move into it or leave it. Now A opens the submenu with the cursor inside, and B closes it again.

## 1.9.8

More for controller players, thank you for the idea!

- **New:** with the game's Gamepad UI turned on, the controller cursor now moves into Outfitter's menus and windows when they open: an outfit's menu, the icon picker, new outfit, rebuild, script settings, the outfit bar's settings and "copy from another character". Press A on a menu line with an arrow to open its submenu, and B to close a menu or window.
- **Fixed:** closing the character window while the outfit bar's settings or the icon picker was open could bring up "OutfitterForever has been blocked from an action only available to the Blizzard UI". Escape still closes them.

## 1.9.7

From a controller player's idea, thank you!

- **Fixed:** with the game's Gamepad UI turned on, the controller couldn't move to the Outfitter tab at the top of the character window's stats pane. You can now move to it with the D-pad and press A to open Outfitter.

## 1.9.6

From a paladin player's report, thank you!

- **Fixed:** outfits using the "Has buff" or "Has debuff" script (one for Devotion Aura and one for Retribution Aura, say) could swap back and forth in combat once you used an ability, trying to put the other outfit on. In combat the game hides your buffs from addons, and Outfitter took that as "the buff is gone". Now nothing changes while it can't see your buffs.
- **Changed:** those outfits now catch up as soon as combat ends, so an aura you switch in a fight puts the right outfit on when the fight is over.

## 1.9.5

From a druid player's report, thank you!

- **Fixed:** an outfit with no script (a healing set, say) could put itself on: after a Hearthstone or teleport, or now and then in a dungeon, even while you were in Bear Form. Your Bear or Cat outfit was being taken off whenever the game refreshed your talents, and Outfitter then went back to the last complete outfit you'd worn. Form outfits now stay on while you're in the form.

## 1.9.4

From a hunter player's report, thank you!

- **Fixed:** a Lua error from Outfitter's Mining script (and other gathering scripts) when you moused over something on the minimap, often right after login. The game now hides some tooltip lines from addons; Outfitter skips those lines instead of breaking.

## 1.9.3

From a druid player's report, thank you!

- **Fixed:** "Rebuild for" Stamina, Strength, Agility, Intellect or Spirit (and Total stats) couldn't see those stats on any item, so it picked gear more or less at random, often just what you had on. Rebuilding a caster outfit while wearing feral gear could save the feral gear as the caster outfit. It now picks the gear with the most of the stat you chose.
- **Fixed:** a rebuild no longer fills a slot with an item that has none of the chosen stat (an Agility chest in an Intellect outfit, say). If no item in your bags has the stat for a slot, the outfit keeps what it already had there.

## 1.9.2

Fixed by Rambomst, thank you!

- **Fixed:** with Pawn installed, hovering an item showed only the last of Outfitter's "compared with your outfits" tooltips, and Pawn printed "Pawn was trying to update the tooltip named OutfitterCompareTooltip0 but it doesn't exist". All the comparisons now stay up, and Pawn's upgrade info shows on them.

## 1.9.1

From the same player's report on 1.9.0, thank you!

- **Fixed:** weapons put on in combat could be swapped straight back a moment later, so the outfit's weapons never stayed on. They now stay on.
- **Fixed:** changing outfits in combat (from the broker's right-click, a key binding or the outfit bar) with Outfitter's window open could write the new weapons into the outfit and move complete outfits into the Accessories section, after which switching between them changed gear seemingly at random. Outfits are no longer changed by this, and complete outfits that were moved to Accessories go back by themselves the next time you log in (no need to delete and remake them).
- **Fixed:** ammo saved in an outfit could be lost at login.
- **Menus open where they fit.** A menu opened low on the screen now opens upward instead of running off the bottom (and to the left near the right edge), and at a bigger window size it opens right at the cursor.

## 1.9.0

From the same player's report, thank you!

- **Outfit icons in the outfit list.** Each outfit shows its icon, as on the outfit bar and your broker. Click it to pick another. It takes the place of the faint "W" box, which kept outfits in the game's Equipment Manager: that's now **Store outfit on server** in the outfit's menu.
- **The Outfitter Forever tab moves to the right end** of the character window's tabs (when "Use the Equipment Manager tab" is off), away from the button that folds the stats pane. With a pet out, it sits after the pet tab.

## 1.8.2

From a player's report on 1.8.1, thank you again!

- **Fixed:** weapons didn't change in combat; the whole outfit waited for combat to end, and the game showed an "AddOn tried to call a protected function" error. Weapons in your bags now go on at once in combat. Moving a weapon from one hand to the other, or emptying a hand, still waits for the end of combat, like armor (the game doesn't let addons do that in combat).
- **No more chat line in combat.** While an outfit's armor waits for combat to end, a pocket watch shows on it in the outfit list (hover over it for what it means), as on the outfit bar, and the minimap button's and broker's tooltip says so.
- **Fixed:** a thin dark gap between the window's edge and the tabs at some screen and window sizes.
- The **Outfit scripts** switch is now only in Options > Automation (it was also at the bottom of the Outfits tab).

## 1.8.1

- **Fixed:** the Options tab in 1.8.0 had no page buttons, and the settings from all three pages were drawn on top of each other. Each page now shows only its own settings, under its button.
- **Fixed:** the **Copy from...** button covered the Outfit scripts switch at the bottom of the Outfits tab. It's now a small button with a group icon, left of New Outfit (hover over it for its name).

## 1.8.0

- **Options tab in pages**, like the Display tab: buttons for Automation, Tooltips and Quick access at the top, and that page's settings in their own block below.
- **Copy outfits from another character.** A **Copy from...** button beside New Outfit lists your other characters on this account and their outfits; pick the ones you want. Each character's outfits are saved when you log in and when you log out or reload, so a character shows up once it has logged in with this version. A copy whose name you already use gets a number after it ("Fishing 2"), so nothing is overwritten; key bindings stay with their character.
- **Ammo in outfits.** The ammo slot has a slot checkbox like the others: an outfit can put on its arrows or bullets with its bow or gun. Outfits remember which ammo, not how much, and an outfit without ammo leaves yours alone.
- **Outfit bar:**
  - **Waiting for combat to end:** an outfit whose armor waits for combat has a pulsing gold edge and a pocket watch in its corner until it goes on.
  - **Missing gear:** an outfit missing an item you no longer carry (sold, or never had) has a red edge and a red icon, as it's red in the outfit menu.
  - **Key bindings:** each button shows its key in the corner, like action bars (S = Shift, C = Ctrl, A = Alt). **Show key bindings** in the bar's Settings turns it off.

## 1.7.3

- **Fixed:** after picking a font, some text (like the font field itself) could go blank. Text is drawn again once the font has loaded, and a font the game can't use leaves the text in its own font.

## 1.7.2

- **Fixed:** a Lua error that stopped Outfitter Forever when another addon (like Remove Sell Price NG) blanked a line of an item's tooltip.

## 1.7.1

- **Fixed:** the window's edge was missing beside the Outfits and Display tabs.
- **Fixed:** edges (around buttons, cards and the window) could be thinner on some sides than others at a window size or UI scale other than 100%. Every edge is now exactly one screen pixel.

## 1.7.0

From a player's feedback on 1.6, thank you again!

- **Weapons change in combat.** Armor still has to wait for the end of combat (the game's rule), but an outfit's weapons now go on at once: swap weapons for poisons, avoidance or threat mid-fight, by key binding, the outfit bar or the broker's right-click swap.
- **Open with the character window** (Options > Quick access): Outfitter Forever opens every time you open your character window.
- **Outfitter Forever tab beside the others:** with "Use the Equipment Manager tab" off, the game's Equipment Manager tab comes back and the Outfitter Forever tab sits beside the other tabs, with the small button too.
- **Display tab, Fonts page:** a separate font for headings, an outline (thin, thick, monochrome) and a text shadow.
- **Reset buttons** for every setting on the Display tab, besides Reset for everything.
- **Colors:** the header bar has its own color (Buttons no longer change it); every button and switch has an edge in the Highlight color, so it stays visible even in the color of what's behind it; all buttons now use the Buttons color.
- **Fixed:** Outfitter Forever closed when you switched to another tab of the character window (Reputation, say) and didn't come back. It does now.
- **Fixed:** the font list ran off the screen. It now shows ten at a time and scrolls.
- **Fixed:** the minimap button's and broker's tooltip ignored tooltip addons that move tooltips.

## 1.6.1

- **Your own colors** (Display > Colors): pick the background, panels, text, headings, buttons (Enable all and Enable none included) and highlight. Click a color for the game's color wheel, or type a code like #FFD100 and press Enter. Right-click a color to go back to the style's. They go on top of the style you picked.
- **Colors change at once.** Picking a color style or your own colors repaints the window, dialogs, outfit bar and menus straight away; no more reload.
- Enable all and Enable none are now buttons like the others.

## 1.6.0

From a player's detailed feedback on 1.5.0, thank you!

- **Right-click on the minimap button or your broker does what you pick** (Options > Quick access): open Outfitter Forever, show the outfit menu, or **swap between two outfits**. Pick the two in each outfit's menu (Right-click swap: first / second); every right-click puts on the other one, with the same message as a key binding. The tooltip says what a right-click will do. This replaces 1.4.2's "Open from minimap and broker" switch (turned off, it now reads as "show the outfit menu").
- **Display tab** has two pages, Size and text, and Colors:
  - **Type the exact size you want**, like 90.55, and press Enter. Window size goes from 50% to 200% and text size from 80% to 200%. The sliders still work.
  - **Font:** pick the font for the window, its dialogs and its menus. Fonts from other addons (LibSharedMedia) are listed too.
  - **Fixed:** "High contrast" was cut off. The four color styles are now two by two.
- The minimap button's tooltip now also shows with the game's Enhanced Tooltips turned off.

## 1.5.0

- **New Display tab**, for anyone who finds the window hard to read:
  - **Window size:** make the Outfitter Forever window, its dialogs and its menus bigger (up to 150%) or smaller.
  - **Text size:** Normal, Large or Larger text in the window, dialogs and menus.
  - **Colors:** Default, High contrast (black with white text and yellow highlights), Blue (no red, for red-green color blindness) or Light (dark text on a light background). New colors show after a reload; the tab has a Reload now button.
  - **Reset** puts everything back. These settings are shared by all your characters.

## 1.4.2

- **New option: Open from minimap and broker** (Options > Quick access). On WoW: Forever an addon can't open your character window, so right-clicking the minimap button or your data broker entry, or picking "Open Outfitter Forever" in their menu, only printed a reminder in chat while the window was closed. Turn this off and they're left out until you open your character window yourself; then they work as before. It's on by default.

## 1.4.1

- **Fixed: icons sticking out of the icon picker.** On some setups the last column of icons in "Choose an icon" went past the right edge of the window. The icons are now sized to fit.

## 1.4.0

- **Options tab, tidied up.**
  - Every option shows a tooltip saying what it does, even with the game's Enhanced Tooltips turned off.
  - Long option names in other languages wrap onto a second line instead of being cut off.
  - An option's name turns gold under your mouse, and clicking the empty space beside it no longer flips it.
  - The first card is now called Automation, and "Show in item comparisons" is now "Outfits in item comparisons".
  - A **Settings** button next to the outfit bar's switch opens the bar's size, transparency and lock settings.

## 1.3.9

- **Fixed: yellow triangles on icons.** Clicking an icon in the icon picker (or on the outfit bar) left a big yellow triangle over it. They no longer appear.

## 1.3.8

- **Your outfit on your data broker bar.** In Titan Panel, ChocolateBar and other LibDataBroker displays, Outfitter Forever's icon now changes to the icon of the outfit you're wearing, next to its name. The minimap button keeps the Outfitter Forever logo.

## 1.3.7

- **Fixed: a mistake in a custom script's settings line caused a Lua error.** A `-- $SETTING` line with no type, a number in place of a setting, or an expression that fails now gives a chat message saying which outfit's script didn't start and why. Other outfits' scripts keep working.

## 1.3.6

- **Outfit bar:** the check on the outfit you wear now shows. In 1.3.5 the gold badge in the corner covered it.

## 1.3.5

- **Outfit bar:** the outfit you wear is easier to spot: besides its gold edge it now has a gold check in the corner.

## 1.3.4

- **Outfit bar:** the outfit you wear now has a bright gold edge instead of a red wash, and the highlight under your mouse lines up with each button.

## 1.3.3

- **Outfit bar:** the buttons no longer overlap. Each sits in its own space on the dark panel.
- **Outfit bar settings:** Vertical, Lock Position and Hide Background each have their own switch again; they were drawn on top of each other.

## 1.3.2

- **The outfit bar and menus in the new look.** The outfit bar is a flat dark panel with a thin gold edge and flat icon buttons; the outfit you wear has a dark red wash. Its settings and the icon picker match the rest of Outfitter Forever, and every Outfitter menu is a flat dark panel with a dark red row under the mouse.
- **Update to current items** is now right under Rename at the top of the outfit menu: one click to save the gear you're wearing into an outfit.
- **Waiting for combat.** Gear can't change in combat. If you pick an outfit during a fight, one chat line says it goes on when combat ends. Outfit scripts (stances, forms) stay quiet.
- **Translations.** Outfitter Forever's own text is now in German, French, Chinese, Korean and Russian too.
- Smaller download: the old Outfitter manual is no longer included.

## 1.3.1

- **Edit Script dialog in the new look.** The window for an outfit's script now matches the rest of Outfitter Forever: a red header bar, Settings and Source tabs at the top, flat fields, on/off switches for yes/no settings, and flat Done and Cancel buttons. It works exactly as before.
- **One way to read the scripts switch.** In Options, "Disable all outfit scripts" is now an **Outfit scripts** switch that works like the one at the bottom of the outfit list: on means outfits with a script change by themselves. The two switches always agree.
- Fixed a rare error in a text helper shared with other addons.

## 1.3.0

The whole Outfitter Forever window has the new look now, not just its frame. Outfits work exactly as before.

- **Tabs at the top.** Outfits and Options sit under the red header bar instead of hanging below the window.
- **Outfit list.** Flat checkboxes, category names in orange capitals with a small arrow to fold them, and a flat menu button on each outfit. An outfit with a script shows the script's name in grey beside its name, where the gear icon was. The outfit you've selected has a dark red row with a red bar at its left.
- **Footer.** An **Outfit scripts** switch turns all automatic outfits off and on (the same as "Disable all outfit scripts" in Options), next to a flat **New Outfit** button.
- **Options.** On/off switches in three groups: Outfits, Tooltips and Quick access.
- **New Outfit dialog** and the checkboxes on your character's slots match the rest of the window.
- The outfit menu, the minimap menu and the outfit bar look the same as before.

## 1.2.2

- **Fixed: a reload could take gear off a new character.** On a character's first session, the gear you put on yourself wasn't saved. After a `/reload` or logging back in, the next automatic outfit change (a stance, a form, mounting) put you back in the gear you had when Outfitter first saw the character: newly filled slots were emptied, and chat showed "Can't find item" for anything you had sold. What you put on yourself is now saved properly.
- **Logging in never changes your gear.** Whatever you're wearing when you log in or reload is taken as it is, even if Outfitter's saved outfits say otherwise.

## 1.2.1

- **Works with Baganator.** If you use the Baganator bag addon with its equipment set groups, every outfit now gets its own group in your bags, not only the outfits stored on the server. The groups follow the order of your outfit list and update when you add, change, rename or delete an outfit. Nothing changes if you don't use Baganator.

## 1.2.0

- **Put your outfits in your own order.** Open the menu to the right of an outfit and pick **Move up** or **Move down**. The order is saved for each character and is used in the outfit list, the minimap menu and the outfit bar. New outfits go to the end of the list. **Sort this list by name** in the same menu puts a list back in A to Z order. Lists you haven't touched stay in A to Z order.
- **The Equipment Manager tab opens Outfitter Forever.** The second tab at the top of your character window (it used to say Equipment Manager) now shows the Outfitter Forever icon and opens and closes your outfits. The small Outfitter button is gone while that tab is showing; it comes back if you collapse the stats pane. To get the game's Equipment Manager tab back, untick **Use the Equipment Manager tab** in Options.
- The Outfits and Options tabs have a plain dark background. The large faded logo is gone.

## 1.1.1

- The scroll track beside the outfit list is flat and dark like the rest of the window. It was still the original stone art.

## 1.1.0

One look for Outfitter Forever, TauntMaster Forever and ToppedOff Forever.

- The Outfitter Forever window is a flat dark panel with a red header bar: the logo, then the name and version, and a flat X to close it.
- Chat lines start with the logo and "Outfitter Forever".
- Nothing else changes: the outfit list, tabs, buttons and dialogs are as they were.

## 1.0.4

Fixes from a code review. Nothing changes in how outfits work.

- Fixed: Outfitter wrote throwaway values into the game's shared variables every time it looked at an item in your bags or on your character. That can make the game blame Outfitter for blocked actions. Those values now stay inside Outfitter.
- Fixed: if something went wrong in the middle of a gear change, the game's sound effects could stay switched off (Outfitter mutes them while it swaps gear). They're now always switched back on.
- Fixed: the comparison tooltip (the item you're wearing, shown next to the one under your mouse) listed the outfits that use the item under your mouse. It now lists the outfits that use the item it shows, and a comparison tooltip the game isn't showing is left alone.
- Fixed: the icon picker's list of your items left out the items you're wearing.
- Fixed: four error messages that caused a Lua error instead of being shown (a menu item without its outfit, a missing window part, a stat item without a slot, and "bags are full" for a worn item).

## 1.0.3

- It's **Outfitter Forever** everywhere now: the window title, options, minimap menu, chat messages, tooltips and the keybindings group.
- The minimap button shows the Outfitter Forever logo. (It used to show the icon of the outfit you were wearing.)
- The Outfits and Options tabs have the logo as their faint background.
- The About tab is gone. The first tab is now called Outfits.

## 1.0.2

- Fixed: "Open Outfitter" from the minimap menu (or a right-click on the minimap button, or the keybinding) caused a Lua error, "attempt to compare a secret number value". On WoW: Forever an addon can't open or close the character window without breaking the game's own health and mana text. Outfitter now leaves that window to you: if it's closed, Outfitter asks you to open it and then opens along with it. Type `/reload` once after updating.

## 1.0.1

- Fixed for the latest WoW: Forever update (build 70170). The game now identifies itself differently to addons, and Outfitter stopped recognising it: Lua errors every time a tooltip closed, and Forever's own handling (ranged slot, stances, talent trees, the button by the character window) switched off. Outfitter recognises both the old and the new client now.
- Outfits that follow a buff (Hunter aspects, Ghost Wolf, dining, ...) no longer come off when combat starts. Buffs can't be read in combat, so they keep their state until after it.

## 1.0.0

First release: Outfitter on WoW: Forever. Based on Outfitter (Retrofit) 5.5.4.3.

- Loads on WoW: Forever.
- Manages the ranged slot (bows, guns, crossbows, wands, thrown, relics), with its own outfit checkbox.
- Warrior stance outfits follow Battle, Defensive and Berserker Stance.
- Scripts limited to some specializations use your talent trees.
- The Outfitter button and window fit Forever's character window.
- Escape closes Outfitter's dialogs without changing Blizzard's code.
- No errors from values Forever hides from addons (your health and mana, buffs in combat, some names).
- Outfit bar icon picker, outfit tooltips and quest checks use Forever's API.
- The Has Debuff and Cooking outfits, fish tracking, and helm and cloak display work on Forever.
- Buff and debuff outfits keep their state in combat instead of coming off.
- The Dining outfit stays on until the food or drink buff ends.
- The Outfitter Forever logo in the addon list, the addon compartment and broker displays.
- Outfitter hooks Blizzard's frames instead of replacing their scripts.
