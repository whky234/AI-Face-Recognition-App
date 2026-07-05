"""Serialize and deserialize face encodings."""

from __future__ import annotations

import pickle

import numpy as np
from numpy.typing import NDArray


def encoding_to_bytes(encoding: NDArray[np.float64]) -> bytes:
    return pickle.dumps(encoding.astype(np.float64), protocol=pickle.HIGHEST_PROTOCOL)


def bytes_to_encoding(data: bytes) -> NDArray[np.float64]:
    return np.asarray(pickle.loads(data), dtype=np.float64)


def average_encodings(encodings: list[NDArray[np.float64]]) -> NDArray[np.float64]:
    if not encodings:
        raise ValueError("No encodings to average")
    return np.mean(np.stack(encodings), axis=0)
