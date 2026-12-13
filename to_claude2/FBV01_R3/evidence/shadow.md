# Shadow check on the two indoor desks

Matched native frames with the terminal mesh casters on and off, taken a few frames apart in the same held world. Both versions retain the room lights, ceiling, shadow proxy, label sizes and every visible mesh. Draws are all passes. The error is the mean absolute difference per RGB channel in 8-bit display steps. The fraction shows pixels with any channel changing by more than three. Time-varying effects can contribute.

|View|Mesh instances tested|Casters on → off|Recovered|Error|Pixels over 3|Peak|
|---|---:|---:|---:|---:|---:|---:|
|[trio_noon_wide](../stills/trio_noon_wide.png)|30|908 → 877|31|0.0008|0.0001%|200|
|[air_noon_door](../stills/air_noon_door.png)|30|284 → 254|30|0.0000|0.0000%|0|
|[air_noon_20](../stills/air_noon_20.png)|30|315 → 285|30|0.0000|0.0000%|0|
|[air_noon_desk](../stills/air_noon_desk.png)|30|278 → 248|30|0.0000|0.0000%|0|
|[air_noon_entry](../stills/air_noon_entry.png)|30|256 → 226|30|0.0000|0.0000%|0|
|[air_noon_prompt](../stills/air_noon_prompt.png)|30|287 → 257|30|0.0000|0.0000%|0|
|[depot_noon_door](../stills/depot_noon_door.png)|30|1040 → 995|45|0.0000|0.0000%|0|
|[depot_noon_20](../stills/depot_noon_20.png)|30|302 → 272|30|0.0000|0.0000%|0|
|[depot_noon_desk](../stills/depot_noon_desk.png)|30|1079 → 1034|45|0.0000|0.0000%|0|
|[depot_noon_entry](../stills/depot_noon_entry.png)|30|1039 → 994|45|0.0000|0.0000%|0|

![Matched shadow trials](shadow.png)

gpt-6.3-astra | Reasoning: high
