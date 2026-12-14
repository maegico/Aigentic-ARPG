# ARPG Demo: Project Blueprint

**Engine:** Unreal Engine 5.8.4 (C++), new project not yet created
**Status:** Planning only. No project, code, or source control until Sean gives the go-ahead.
**Last updated:** 2026-12-14

---

## 1. Vision and pillars

- **Core fantasy:** Undecided (see Open questions).
- **Inspirations for feel:** Path of Exile 2, Diablo 4, Titan Quest 2.
- **Combat feel:** Weighty, built around chaining a few abilities together.
- **Priority order:** Gameplay first, visual polish last.

## 2. Scope and milestones

- **Shape of the demo:** Plays like a full game, but contains one full level (comparable to one PoE2 zone/act section).
- **Budget:** Small. Prefer free tools, assets, and services wherever possible.
- **Timeline:** No hard deadline. Target a playable prototype within about one month.

### Definition of done

The demo is done when all of these exist and work:

1. Finished main menu.
2. One finished level with checkpoints, multiple enemy types, and a boss.
3. Basic tiered loot system.
4. Fully functioning combat systems.
5. One class with a list of abilities that can be customized (details TBD).
6. Pause with a pause menu.
7. Basic crafting system.
8. Save system that stores character state, can reset that state, and can start a new game with fresh state.

### Suggested milestone order (proposal, not agreed)

1. Project setup, source control, build/test pipeline for agents.
2. Movement, camera, input.
3. Core combat (custom system): abilities, mana, dodge, block, hit stop, knockback.
4. Enemies and AI (fodder, medium, big), then boss.
5. Procedural level with checkpoints.
6. Loot, inventory, crafting.
7. Progression: leveling, weapon and class talent trees, respec.
8. Save system.
9. Menus and HUD.
10. Placeholder audio pass.
11. Stretch: free assets and visual polish.

## 3. World

- **Setting and tone:** High fantasy with some grit.
- **Story:** A small, contained story for the single level. Enough world structure to support it, but not a major focus.
- **Level generation:** Procedural.

## 4. Art style

- **Target look:** Stylized, almost watercolor.
- **Assets:** Placeholders only for the finished demo. Replacing them with free assets is a stretch goal.
- **Polish:** Last step of the process.

## 5. Combat design

- **Movement:** WASD.
- **Basis:** Weapon-driven combat. Ranged and melee are both supported.
- **Weapons (playstyles):**
  - Staff
  - Greatsword (can block)
  - Wand + grimoire
- **Ability count:** About 5: one movement ability plus 3 to 4 combat abilities.
- **Defense:** Dodge available to all weapons. Block only with the greatsword.
- **Resource:** Mana. Details need more game design discussion.
- **Game feel:**
  - Hit stop: yes.
  - Knockback: only on certain monster abilities and on the greatsword.
- **System:** Custom combat system (not Gameplay Ability System).

## 6. Loot design

- **In the demo:** Yes.
- **Model:** Mimics Path of Exile 2's affix system, with one extra tier.
- **Rarity tiers:**

| Tier   | Modifiers                                   |
|--------|---------------------------------------------|
| Normal | None                                        |
| Magic  | Up to 1 prefix + 1 suffix                   |
| Rare   | Up to 2 prefixes + 2 suffixes               |
| Epic   | Up to 3 prefixes + 3 suffixes               |
| Unique | Hand-made, fixed modifiers, any number      |

  _Confirmed by Sean 2026-12-14 (see D-006)._
- **Inventory:** Grid with uniform item sizes (Diablo 4 style), split into an items section and a crafting resources section.
- **Crafting:** Basic system required for done (details TBD).
- **Iteration:** Loot will need heavy iteration; "done" depends on feel.

## 7. Player character and progression

- **Classes:** One class (warlock-styled) with multiple playstyles tied to weapons.
- **Progression:** Leveling.
- **Talent trees:**
  - Weapon skill tree.
  - Class skill tree with actives and passives.
  - Combining both trees defines the playstyle.
- **Gear:** Supplements the trees rather than defining the build.
- **Respec:** Easy and free.

## 8. Enemies and AI

- **Enemy types:** 7 to 9 total.
  - A few fodder enemies.
  - A few medium enemies that pair with fodder.
  - A few big enemies that pair with fodder and medium.
  - 1 boss.
- **Boss:** At least 2 phases. Phase 2 triggers when phase 1 health is depleted. Behavior driven by abilities rather than heavy scripting.

## 9. Camera and controls

- **Camera:** Fixed isometric.
- **Input:** Mouse and keyboard.

## 10. UI and feedback

- **HUD:** Abilities, health, mana, XP bar.
- **Damage numbers:** Optional toggle for the player's skills.
- **Health bars:** Over enemies, plus a central boss bar at the top of the screen.
- **Main menu:** New Game, Saves, Quit.
- **In-game screens:** Pause menu, inventory, character sheet, weapon talent tree, class talent tree.
- **Pause menu:** Options (including a master audio volume slider), Save, Quit.

## 11. Audio

- Placeholder only for now. Music comes later.

## 12. Technical foundation

- **Language:** C++.
- **Combat framework:** Custom.
- **Platform:** Windows.
- **Performance target:** 1080p windowed at 60 fps.
- **Players:** Single-player only.
- **Source control (decided):** Git with Git LFS for binary assets (D-015), hosted on GitHub (D-016), reusing Sean's existing .gitignore and .gitattributes (D-017). The repo is not initialized until the go-ahead.
- **File location:** E:\Projects\AI_ARPG
- **Decision log:** `decisions/` (see section 13)

## 13. Agentic workflow

- **Learning goal:** Build a workflow where Sean proposes changes, agents develop and test them, and Sean reviews at the final stage.
- **Autonomy:** Agents work on their own with Sean providing direction.
- **Build and test (decided):** A Claude Code session on Sean's PC compiles the project and runs Unreal automation tests from the command line (UnrealBuildTool / RunUAT), so agents can verify their own changes before Sean reviews. See D-011.
- **Decision log:** Decisions and ideas, with the reasons behind them, live in `decisions/`. Agents read `decisions/INDEX.md` first and open only the entries relevant to their task, so their context holds only what is needed. See `decisions/README.md` for the format.

---

## Open questions

Decide these before the go-ahead:

1. **Core fantasy:** One-sentence fantasy of the game.
2. **World and magic system:** Ideation needed before the warlock class is locked in.
3. **Mana:** Regeneration, costs, and how it interacts with each weapon.
4. **Class mechanics and ability customization:** How abilities are customized and how weapons interact with the warlock class.
5. **Crafting:** What a "basic" crafting system does (for example add, reroll, or remove modifiers).

When an open question is answered, add a decision file in `decisions/` and update the index.
