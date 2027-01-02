#!/bin/bash
if python3 tools/type_graph_room.py --minimum-only; then echo "ok type graph room"; else echo "FAIL type graph room"; exit 1; fi
