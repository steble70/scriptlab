"""Keno number picker with a small desktop GUI.

The window and event loop use plain Tkinter (``tk``), which provides the
application-level connection to the Tk windowing system. The visible controls
use Tk themed widgets (``ttk``), Tkinter's themed widget set, for a consistent
native look. Both are part of Python's standard ``tkinter`` package and work
together in the same window.
"""

import random
import tkinter as tk
from tkinter import messagebox, ttk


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


class KenoApp:
    """Build and manage the Tkinter interface for drawing Keno numbers."""

    def __init__(self, root: tk.Tk) -> None:
        """Create the widgets and connect them to the supplied Tk window."""
        self.root = root
        self.root.title("Keno - Jackpot GUI")
        self.root.minsize(360, 220)

        self.pick_count = tk.StringVar(value=str(DEFAULT_PICK_COUNT))
        self.result = tk.StringVar(value="Tryck på knappen för att dra nummer.")

        # ttk controls are themed Tkinter widgets; tk.Tk above creates their
        # parent window and supplies the event loop they run in.
        main_frame = ttk.Frame(root, padding=20)
        main_frame.grid(row=0, column=0, sticky="nsew")
        root.columnconfigure(0, weight=1)
        root.rowconfigure(0, weight=1)
        main_frame.columnconfigure(1, weight=1)

        heading = ttk.Label(
            main_frame,
            text="Keno - slumpa vinstnummer",
            font=("TkDefaultFont", 14, "bold"),
        )
        heading.grid(row=0, column=0, columnspan=2, sticky="w", pady=(0, 14))

        ttk.Label(main_frame, text="Antal nummer (1-70):").grid(
            row=1, column=0, sticky="w", padx=(0, 10), pady=4
        )
        count_input = ttk.Spinbox(
            main_frame,
            from_=1,
            to=len(BOARD_NUMBERS),
            textvariable=self.pick_count,
            width=6,
        )
        count_input.grid(row=1, column=1, sticky="w", pady=4)

        draw_button = ttk.Button(
            main_frame, text="Dra nummer", command=self.draw_numbers
        )
        draw_button.grid(row=2, column=0, columnspan=2, sticky="ew", pady=(10, 14))

        result_label = ttk.Label(
            main_frame,
            textvariable=self.result,
            wraplength=320,
            justify="left",
        )
        result_label.grid(row=3, column=0, columnspan=2, sticky="w")

    def draw_numbers(self) -> None:
        """Validate the selected count and display a fresh random draw."""
        try:
            count = int(self.pick_count.get())
            numbers = pick_random_num(count)
        except (TypeError, ValueError) as error:
            messagebox.showerror("Ogiltigt antal", str(error), parent=self.root)
            return

        self.result.set(f"Mina vinstnummer: {' '.join(map(str, numbers))}")


def main() -> None:
    """Create the application window and start Tkinter's event loop."""
    root = tk.Tk()
    KenoApp(root)
    root.mainloop()


if __name__ == "__main__":
    main()
