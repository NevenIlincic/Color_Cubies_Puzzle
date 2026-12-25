# Color Cubies

> **Colorful puzzle game**


[![Engine](https://img.shields.io/badge/Engine-Godot%204.7-478CBF?logo=godot-engine&logoColor=white)](#)
[![Platform](https://img.shields.io/badge/Platform-PC,%20Web%20%28PC%20&%20Mobile%29-blue)](#)
[![Status](https://img.shields.io/badge/Status-Finished-success)](#)

<a href="https://mexa123.itch.io/color-cubies">
  <img src="https://cdn.simpleicons.org/itchdotio/FA5C5C" alt="itch.io" width="24" height="24" valign="middle" />
  Itch.io game page
</a>
<br>
<a href="https://www.youtube.com/watch?v=YFr887qqojo">
  <img src="https://cdn.simpleicons.org/youtube/FF0000" alt="YouTube" width="24" height="24" valign="middle" />
  YouTube trailer video
</a>
<br>
<a href="https://playgama.com/game/color-cubies">
  <img src="https://www.google.com/s2/favicons?domain=playgama.com&sz=64" alt="Playgama" width="24" height="24" valign="bottom" />
  Playgama game page
</a>

---

## Game Trailer Preview

![Gameplay preview](./docs/Gameplay_Trailer.gif)

| Main Menu | Level Selection Menu |
| :---: | :---: |
| ![Screenshot 1](./docs/Main_Menu.png) | ![Screenshot 2](./docs/Level_Selection_Menu.png) |

| Level 4 | Level 5 | Level 7 |
| :---: | :---: | :---: |
| ![Screenshot 4](./docs/Level_4.png) | ![Screenshot 5](./docs/Level_5.png) | ![Screenshot 6](./docs/Level_7.png) |

---

## Key game features

- 10 levels.
- Camera shake and tile glowing based on background music playing - can be turned on/off.
- 5 instrumental background music
---

## Technical focus

- **Main project focus:** The main focus was experimenting with Godot's particle system. The game was inspired by the "Ninja Painter" game.

- **Optimization:** To optimize the game, tile glow effect pooling was implemented. When already glowing tile has to change color, existing effect is reused instead of creating new one over it.

- **Encountered difficulties:** On web export, the game sometimes freezes when the background music swithces to next one. The problem - web export being single-threaded. On PC export, the problem is not there.
---

## Assets
- **2D Sprites:**
    - [Piskel](https://www.piskelapp.com/)
- **Audio:**
    - All background music was "composed" by myself using [n-Track Studio 10 (Demo version)](https://ntrack.com/digital-audio-workstation.php)
    - [Sound effects](https://www.bfxr.net/) - Bfxr

