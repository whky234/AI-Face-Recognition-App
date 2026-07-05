import numpy as np

from app.utils.image_utils import is_blurry, laplacian_variance


def test_laplacian_variance_on_sharp_pattern() -> None:
    x = np.tile(np.linspace(0, 255, 64, dtype=np.uint8), (64, 1))
    img = np.stack([x, x, x], axis=-1)
    assert laplacian_variance(img) > 100


def test_is_blurry_lenient_threshold() -> None:
    smooth = np.full((120, 120, 3), 128, dtype=np.uint8)
    assert is_blurry(smooth, threshold=40.0)
