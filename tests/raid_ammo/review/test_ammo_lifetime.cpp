#include "AmmoLifetimePolicy.h"
#include <cstdlib>
#include <iostream>
using namespace CS01AmmoLifetimeReview;
int main()
{
    unsigned checks = 0, retained = 0;
    auto check = [&](bool ok) { ++checks; if (!ok) std::abort(); };
    for (auto group : {0ull, 44ull})
    for (auto map : {0u, 1u, 409u, 249u})
    for (auto ammo : {11284u, 11285u, 999u})
    for (unsigned flags = 0; flags < 256; ++flags)
    for (unsigned mismatch = 0; mismatch < 9; ++mismatch)
    {
        Binding old{11, 22, 33, group, map, 55, ammo, 66};
        Observation o{old, bool(flags&1), bool(flags&2), bool(flags&4), bool(flags&8),
            bool(flags&16), bool(flags&32), bool(flags&64), bool(flags&128)};
        switch (mismatch)
        {
            case 1: ++o.current.owner; break;
            case 2: ++o.current.bot; break;
            case 3: ++o.current.weapon; break;
            case 4: ++o.current.group; break;
            case 5: ++o.current.map; break;
            case 6: ++o.current.instance; break;
            case 7: ++o.current.standardId; break;
            case 8: ++o.current.generation; break;
        }
        bool const ok = flags == 255 && mismatch == 0 && ammo != 999;
        auto const result = CheckLifetime(old, o);
        check((result == Decision::Retain) == ok);
        if (result == Decision::Retain) ++retained;
    }
    Binding b{11,22,33,0,409,55,11285,66};
    Observation o{b,true,true,true,true,true,true,true,true};
    check(CheckLifetime(b,o) == Decision::Retain);
    // Returning to identical GUIDs after a logout/leave event cannot reuse an old generation.
    ++o.current.generation;
    check(CheckLifetime(b,o) == Decision::Revoke);
    o.current = b; o.continuityKnown = false;
    check(CheckLifetime(b,o) == Decision::Revoke);
    o.continuityKnown = true;
    for (unsigned bad = 0; bad < 5; ++bad)
    {
        Binding invalid = b;
        switch (bad) {
            case 0: invalid.owner = 0; break;
            case 1: invalid.bot = 0; break;
            case 2: invalid.weapon = 0; break;
            case 3: invalid.generation = 0; break;
            case 4: invalid.bot = invalid.owner; break;
        }
        o.current = invalid;
        check(CheckLifetime(invalid,o) == Decision::Revoke);
    }
    std::cout << checks << " checks; " << retained << " retained matrix cases\n";
}
