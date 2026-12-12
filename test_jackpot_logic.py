"""Tests for the Keno draw logic."""

import unittest

from jackpot_logic import BOARD_NUMBERS, DEFAULT_PICK_COUNT, pick_random_num


class PickRandomNumTests(unittest.TestCase):
    def test_draw_returns_unique_sorted_numbers_within_board(self) -> None:
        numbers = pick_random_num(DEFAULT_PICK_COUNT)

        self.assertEqual(len(numbers), DEFAULT_PICK_COUNT)
        self.assertEqual(numbers, sorted(numbers))
        self.assertEqual(len(numbers), len(set(numbers)))
        self.assertTrue(all(number in BOARD_NUMBERS for number in numbers))

    def test_zero_and_full_board_draws(self) -> None:
        self.assertEqual(pick_random_num(0), [])
        self.assertEqual(pick_random_num(len(BOARD_NUMBERS)), list(BOARD_NUMBERS))

    def test_rejects_non_integer_counts(self) -> None:
        for count in (True, 1.5, "2"):
            with self.subTest(count=count):
                with self.assertRaises(TypeError):
                    pick_random_num(count)

    def test_rejects_counts_outside_board(self) -> None:
        for count in (-1, len(BOARD_NUMBERS) + 1):
            with self.subTest(count=count):
                with self.assertRaises(ValueError):
                    pick_random_num(count)


if __name__ == "__main__":
    unittest.main()
