# games

Links to the tools I use in several games, kept as [git submodules](https://git-scm.com/book/en/v2/Git-Tools-Submodules). Each tool lives in its own upstream repository; this repo just pins a version of each and groups them by game.

## Tools

### Path of Exile

| Game | Tool | What it is | Path |
| --- | --- | --- | --- |
| PoE 1 | [NeverSink-Filter](https://github.com/NeverSinkDev/NeverSink-Filter) | Loot filter | `poe/poe1/NeverSink-Filter` |
| PoE 1 | [Awakened PoE Trade](https://github.com/SnosMe/awakened-poe-trade) | Price-checking / trade overlay | `poe/poe1/awakened-poe-trade` |
| PoE 2 | [NeverSink-Filter-for-PoE2](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2) | Loot filter | `poe/poe2/NeverSink-Filter-for-PoE2` |
| PoE 2 | [Exiled Exchange 2](https://github.com/Kvan7/Exiled-Exchange-2) | Price-checking / trade overlay | `poe/poe2/Exiled-Exchange-2` |
| PoE 2 | [Path of Building (PoE2)](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) | Build planner | `poe/poe2/PathOfBuilding-PoE2` |
| PoE 2 | [RuneshapePriceChecker](https://github.com/Barragek0/RuneshapePriceChecker) | Expedition rune reward price overlay | `poe/poe2/RuneshapePriceChecker` |
| PoE 2 | [poe2pricer](https://github.com/saxe78/poe2pricer) | Ritual, Expedition and stash price overlay | `poe/poe2/poe2pricer` |

## Usage

Clone with every submodule:

```sh
git clone --recurse-submodules https://github.com/brunolm/games.git
```

Or fetch only the ones you need after a plain clone:

```sh
git submodule update --init poe/poe2/NeverSink-Filter-for-PoE2
```

Third-party tools are marked `shallow` in `.gitmodules`, so only their pinned commit is downloaded, not their full history.

Bump every submodule to its upstream's latest commit:

```sh
git submodule update --remote
```
