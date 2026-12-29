"""Functional coverage: named bins, hit counts, and a JSON file so runs can be merged."""
import json
from itertools import product


class Coverage:
    def __init__(self):
        self.points = {}

    def point(self, name, bins):
        self.points[name] = {str(b): 0 for b in bins}

    def cross(self, name, *bin_lists, ignore=()):
        self.point(name, ["/".join(map(str, c)) for c in product(*bin_lists) if c not in ignore])

    def hit(self, name, *value):
        """A value with no bin is an error, like an illegal bin: the plan missed a case."""
        key = "/".join(map(str, value))
        assert key in self.points[name], f"coverage {name}: no bin for {key}"
        self.points[name][key] += 1

    def merge(self, other):
        for name, bins in other.items():
            mine = self.points.setdefault(name, {})
            for b, n in bins.items():
                mine[b] = mine.get(b, 0) + n

    def summary(self):
        lines, total, hit = [], 0, 0
        for name, bins in self.points.items():
            h = sum(n > 0 for n in bins.values())
            total, hit = total + len(bins), hit + h
            missing = [b for b, n in bins.items() if not n]
            lines.append(f"  {name:<22} {h:>3}/{len(bins):<3}" + (f"  MISSING {missing}" if missing else ""))
        return lines, hit, total

    def save(self, path):
        with open(path, "w") as f:
            json.dump(self.points, f)
