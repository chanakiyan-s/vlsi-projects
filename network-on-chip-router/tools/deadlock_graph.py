#!/usr/bin/env python3
"""Can the routing deadlock? The Dally and Seitz test, without simulation.

Every (link, VC class) is a node of a graph. There is an arrow a -> b if some
packet can hold a while it waits for b, that is, if some route uses b directly
after a. No cycle in the graph -> no deadlock is possible. The routes are walked
hop by hop for every source, destination and routing order.
"""
import sys

def next_hop(x, y, dx, dy, yx):
    sx, sy = (dx > x) - (dx < x), (dy > y) - (dy < y)
    if yx:
        return (x, y + sy) if sy else (x + sx, y)
    return (x + sx, y) if sx else (x, y + sy)

def graph(n, orders, split):
    g = {}
    for yx in orders:
        cls = yx if split else 0
        for s in range(n * n):
            for d in range(n * n):
                x, y, prev = s % n, s // n, None
                while (x, y) != (d % n, d // n):
                    nx, ny = next_hop(x, y, d % n, d // n, yx)
                    link = (x, y, nx, ny, cls)
                    g.setdefault(link, set())
                    if prev:
                        g[prev].add(link)
                    prev, x, y = link, nx, ny
    return g

def find_cycle(g):
    state, path = {}, []
    sys.setrecursionlimit(100000)
    def visit(v):
        state[v] = 1; path.append(v)
        for w in sorted(g[v]):
            if state.get(w) == 1:
                return path[path.index(w):]
            if w not in state:
                c = visit(w)
                if c: return c
        state[v] = 2; path.pop()
        return None
    for v in sorted(g):
        if v not in state:
            c = visit(v)
            if c: return c
    return None

def shortest_cycle(g):
    best = None
    for s in sorted(g):                     # breadth-first search back to s
        prev, todo = {s: None}, [s]
        for v in todo:
            if s in g[v]:
                p = []
                while v: p.append(v); v = prev[v]
                if best is None or len(p) < len(best): best = p[::-1]
                break
            for w in sorted(g[v]):
                if w not in prev: prev[w] = v; todo.append(w)
    return best

bad = 0
for name, orders, split, want in (("XY only", (0,), 0, False), ("YX only", (1,), 0, False),
                                  ("XY and YX mixed, shared VCs", (0, 1), 0, True),
                                  ("XY and YX mixed, separate VCs (O1TURN)", (0, 1), 1, False)):
    g = graph(8, orders, split)
    c = find_cycle(g)
    print(f"{name:40s} {len(g):4d} channels, {sum(map(len, g.values())):4d} dependencies: ", end="")
    if c:
        c = shortest_cycle(g)
        print("CYCLE, e.g. " + " > ".join(f"({a[0]},{a[1]})" for a in c + c[:1]))
    else:
        print("no cycle, cannot deadlock")
    bad |= (c is not None) != want
sys.exit(bad)
