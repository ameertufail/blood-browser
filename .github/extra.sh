#!/bin/bash
# The room that main asks for under the compiler's limit of visited types.
python3 tools/type_graph_room.py --minimum-only && echo "ok type room" || { echo "FAIL type room"; exit 1; }
