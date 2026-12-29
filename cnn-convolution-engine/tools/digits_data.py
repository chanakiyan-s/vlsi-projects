"""The 8x8 handwritten digits that come with scikit-learn (UCI data set)."""
import numpy as np
from sklearn.datasets import load_digits


def load():
    x, y = load_digits(return_X_y=True)
    x = np.minimum(x.reshape(-1, 8, 8).astype(np.int64) * 16 - 128, 127)    # 0..16 -> -128..127
    order = np.random.default_rng(0).permutation(len(x))
    tr, te = order[:-400], order[-400:]
    return x[tr], y[tr], x[te], y[te]
