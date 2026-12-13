# CRV17 item 4: missiles.gd Shader cache — NO SEPARATE PATCH (same fix as F6). Fiction: a video game.
`fps/v66/vehsweep/missiles.gd` on 8d973774 still makes two `Shader.new()` per launch (flame shader at :50, puff shader at :93), the exact two lines FIX_PLAN F6 names ("missiles.gd:50,:93 new Shader per launch -> static cache").
The job says the PC already has F6 and not to redo it, and item 4 says "one fix only, coordinate with F6". So item 4 = F6: no second patch from Claude2 (two caches on the same lines would conflict).
If F6 on the PC covers only one of the two shaders, say which and Claude2 can send the other as a switched patch.
