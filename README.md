# rigged 🎲

rigged is a little 3D poker roguelike where u try to break the house. i made it in godot 4.

u get dealt 8 cards, pick up to 5, and play poker hands to score chips x mult. beat the target score before ur out of hands. win the round and u get to hit the shop and keep going. win all 9 rounds and the house is broken. lose and ur busted.

u can also cheat. click the loaded dice once a round for free chips or mult, but it makes the dealer suspicious. stash a card in ur sleeve and swap it back later if u need it. get too sus and u get caught and lose a hand. some rounds have a boss and a shot clock so dont sit there forever.

![rigged main menu](game_main.png)

## controls

- click cards to select them
- `Play Hand` to score
- `Discard` to redraw
- `Stash to Sleeve` to hide one card
- click the dice once per round
- `Esc` to pause

## so what do u actually do?

first u just play poker. pick ur best 5 cards, try to make pairs, straights, flushes, whatever scores enough to hit the target.

after u win a round u go to the shop. u can buy curses that change how hands score, vouchers for permanent buffs like extra hands or extra cash, and rigged chips that upgrade a single card. u can also take a loan if ur broke, but pay it back or the boss takes a hand from u.

before u hit play u can pick a stake if u want it harder, pick a different deck preset, or turn on endless mode. theres also a compendium that shows all the curses ull find.

## want to run the code?

```bash
git clone https://github.com/FBIopeningUPP/rigged.git
cd rigged/main
```

open godot 4, hit "Import", pick `project.godot` and press play. thats it.

## stuff i didn't make

- [Kenney Casino Audio](https://kenney.nl/assets/casino-audio) (CC0)
- [Kenney Fantasy UI Borders](https://kenney.nl/assets/fantasy-ui-borders) (CC0)
- [EB Garamond](https://fonts.google.com/specimen/EB+Garamond) font

## about AI

yep, i used some. it helped me fix bugs and broken godot scenes, hook up systems like the shop, saving, bosses and dice, and balance the numbers.
