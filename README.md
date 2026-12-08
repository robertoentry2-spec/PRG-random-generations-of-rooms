
Copyright (c) 2026 SRDORITOMAN

All rights reserved.

This repository is publicly available for viewing and downloading.

No permission is granted to redistribute, republish, sublicense, or distribute modified versions of this software without prior written permission from the copyright holder.

A procedural room generation system developed in Lua for Roblox.


This program generates random room layouts using predefined room models stored inside Workspace > Rooms

Instead of manually placing every room, the system automatically selects rooms and connects them to create a procedurally generated environment.


  Procedural Generation: Automatically generates room layouts using existing room models.
  Random Connections: Randomly selects available connection points to connect rooms.
  Automatic Alignment: Aligns room connection points to create connected layouts.
  Seed System: Supports numerical seeds to reproduce generation results.
  Maximum Seed Length: Seeds can contain up to 12 characters.
  Reproducibility: Using the same numerical seed allows the same generation sequence to be reproduced.



The system expects the following structure:

Workspace
└── Rooms
    ├── Room1
    │   ├── DoorConnection
    │   └── DoorConnection
    ├── Room2
    │   ├── DoorConnection
    │   └── DoorConnection
    └── Room3
        ├── DoorConnection
        └── DoorConnection

Each room model must contain two connection Parts.


The generator uses numerical seeds to control procedural generation.

 Maximum length: 12 characters.
 Numerical seeds determine the generation sequence.
 Text characters are treated as 0.
 Unsupported ASCII characters trigger a warning.


The main goal of this project is to simplify the creation of dynamic environments in Roblox, allowing developers to generate different room layouts without manually building each configuration.



**Developer:** SRDORITOMAN  
**Language:** Lua  
**Platform:** Roblox
