## About
This snake is completly written in assembly and features some extra stuff like snake sprites. 

## Preview
 
### Start screen
![Start screen](start.png)
 
### In game
![In game](ingame.png)


## Todo

- [ ] highscores
- [ ] different sizes
- [ ] skins
- [ ] Windows support
- [ ] MacOS support
- [ ] gamemodes
(- [ ] easter eggs)

## Install

### Quick Start
Download the snake file and make it executable with `chmod +x snake`.

### Build
Clone this repo or download the snake.asm file and build it using nasm:
´´´
nasm -f elf64 snake.asm -o snake.o
ld snake.o -o snake
´´´

## Notice
This game works for now **only** on Linux.
