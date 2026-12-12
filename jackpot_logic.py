"""Keno number-drawing logic, independent of the graphical interface.

Copyright Stefan Blecko 2026
"""

import random


BOARD_NUMBERS = range(1, 71)
DEFAULT_PICK_COUNT = 11


def pick_random_num(num: int) -> list[int]:
    """Return ``num`` unique, sorted picks from the 70-number Keno board.

    Args:
        num: How many numbers to draw, from 0 through 70 inclusive.

    Raises:
        TypeError: If ``num`` is not an integer.
        ValueError: If ``num`` is outside the available board size.
    """
    if isinstance(num, bool) or not isinstance(num, int):
        raise TypeError("The number of picks must be an integer.")
    if not 0 <= num <= len(BOARD_NUMBERS):
        raise ValueError("The number of picks must be between 0 and 70.")

    return sorted(random.sample(BOARD_NUMBERS, num))
