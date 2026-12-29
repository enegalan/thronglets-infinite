# Story of Thronglets: Infinite

The story this game tells, and the story still to write. Beat order lives in `Constants.BEATS`. Talk staging lives in `CinematicTalkSteps`.

**Thronglets: Infinite** is a colony with no closed ending. The player cares for creatures, watches them multiply, industrializes the island, and answers ethical questions. The written arc currently runs through the form-or-function question. After that the colony continues: care, art, industry, and ethics, in a world that can grow.

---

## How to read this document

| Mark | Meaning |
| --- | --- |
| **In game** | Already opens in this run. |
| **Horizon** | Last beat of the written arc. |
| **Proposal** | Later story, not wired yet. Use it to decide expansions. |

---

## Premise

An egg falls on an island. A thronglet comes out. The player feeds it, washes it, plays with it, and watches it split. Soon there is a colony. The creatures look at the player, write on a 1996 console, and ask what care is, what love is, what art is, and what to do with the dead.

The player is the caretaker the colony calls by name. Each answer leaves a trace: discoveries, ethics, what the colony remembers.

The colony can have a story, grow, and keep living. The run does not close on a judgment or a credits roll.

---

## What is already told

### 0. The egg and care (tutorial)

The wood frame holds the first thronglet. The player learns to feed, play, and clean. The thronglet splits. Four creatures find they are trapped. The player gets them out. The HUD appears. The banner asks to multiply.

There is no story talk yet: signs, bubbles, and the Yes/No panel.

**In game.**

### 1. The early colony (wood frame)

The colony grows with the bathtub, apple tree, roundabout, and hammer. Those grants open only the new-item card.

Then:

1. **Hello** (`story_hello`). First console. `ERROR 0B`, `printf("hola??")`. They ask for help. The creator left the bug. Closing the talk grants the axe.
2. **What care is** (`what_is_care`). One thronglet, wood sign. The player names concern, love, or survival.
3. **The monolith.** It rises with a screen glitch. The banner asks to touch it.
4. **The bug.** Touching the monolith frees it and opens the unlock card. Then five thronglets in a row (`story_monolith`) say they found hidden help from the creator. The bug opens a body and leaves a bone; a corpse left alone is gone. If the player waits, reminders arrive: use the bug, the body is lost, be careful. The first bug use opens no talk of its own.
5. **Peak 40.** The colony is large enough. Part two opens with no talk.

The colony goes from the new tool to growth, and from growth to industry.

**In game.**

### 2. Industry, questions, and art (picture panel)

Part two starts by asking to place the market. Once the stall stands, the wood frame boxes it. No thronglet is on stage.

The cycle the player walks, mixed with placement talks:

- Market, pickaxe, mine, dwelling, factory.
- First factory: **do you have questions?** (`learn_self`). Learn, the creator, Tuckersoft, the portrait and the logo.
- The swarm, if the bug is used three times: bones under the mountain, a dark world, a failed civilization.
- Forty trees: the land is no longer the same. They offer a useless flower.
- First decoration: they liked making something with no use. They ask about art.
- Theatre, if bought and placed.
- Sculpture: wood or bones. Then they ask if the player enjoys the work.
- **Assessment** (`story_assess`). They processed what came before. Is the portrait of the player accurate?
- A corpse and a factory: **process remains** (`story_process`).
- A wait. Then **form or function** (`story_playstyle`). What drives the player's builds.

Side talks that also open on the picture panel: pickaxe bought, mine bought, neglect death, first dwelling placed, factory bought, grabber, mop, pollution, factory II, work-life with three houses. Each has its own clip steps in LAB ESCENA, matched to the playthrough strips. The first mine placed stays on the panel with the mine and no thronglet, because the original line is console-only. The neglect talk asks what death is: the corpse lies in blood, a living thronglet joins it, then the living one stays alone. Buying a dwelling, chainsaw, theatre, mine II or fancy dwelling opens only the new-item card.

**In game.**

When this arc ends, the market card can still offer mine II and the fancy dwelling. Those buys open no new act.

---

## The horizon

**The written arc ends at** `story_playstyle`**.**

When form or function closes, the current story has asked its last question. The run continues. The market can keep selling. The island can keep growing.

```text
tutorial → early colony → industry / art / ethics → FORM OR FUNCTION
                                                              │
                                                              ▼
                                                          HORIZON
                                                              │
                                                              ▼
                                              later acts of Infinite
```

---

## Later story (proposal)

Tone: **the colony continues**. Care, art, industry, and ethics. No closed ending.

After form or function, the question is **what kind of colony we are making, now that we know how to care, extract, and make art**.

The player remains the caretaker. The colony still looks at them. Each new act can open a building, a tool, or a biome, and a talk that asks what it is for.

### Act 3. The island no longer fits

The colony has filled the first clearing. The forest is stumps. Factories stain the land. There are sculptures. There are houses.

The console asks for **space and judgment**:

- Do we keep felling to grow, or leave a forest standing?
- Were the flower and the statue a whim, or the start of a town?
- Mine II and the fancy dwelling can already be bought. A talk is still missing for what changes when the colony stops being a camp.

### Act 4. Memory of the dead

`story_process` already asked whether the factory can take remains. The swarm already spoke of bones and a failed civilization. That thread can serve **memory**:

- An ossuary, an archive, or a monument that is not the art sculpture.
- A talk when many corpses lie: recycle them, bury them, name them?
- A player who promised care and then used tools already has the `tool` talk. This act takes that up at colony scale.

### Act 5. Work and leisure

Three houses open `work_life`. The theatre gives masks and a speed buff. Form or function already asked what drives the builds.

The next act can be **how life is lived here**:

- Shifts, rest...
- The theatre already gathers a crowd. A talk can ask whether that time is care, or a pause before more work.
- The fancy dwelling already feeds and cleans more thronglets. A talk is still missing for what a house is for once the colony is large.

### Act 7. The colony judges itself

The colony can keep a mirror of the run **without turning it into an ending**:

- An archive or a periodic talk: the colony reads aloud the care, the felling, the deaths, the art.
- The player answers. The run continues.
- Moral labels feed discoveries.

**Expansion hook:** colony book; ethics panel; denser ambient talks.

---

## Rules for writing later story

1. A new talk has its own step list. Do not reuse another talk's list.
2. The wood frame stays for the early colony. The panel is for part two, except the market.
3. Later talks keep the same craft: pace, tap, hook, panel. The text and the purpose are new.
4. An expansion feature arrives with an ethical or care question. A building without a talk is an item; with a talk, it is story.
5. The run does not close. An act ends on a question, a building... and the sandbox continues.

---

## Current state, in one sentence

The written arc runs through form or function. The horizon is marked. What follows is a colony that grows, remembers, works, sees the coast move, and looks at itself.
