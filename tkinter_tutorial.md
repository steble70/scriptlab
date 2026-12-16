# Build a Tkinter GUI in Python 3.15

This beginner tutorial explains how to build a desktop GUI with Tkinter using
the two example files in this repository:

- [`jackpot_logic.py`](./jackpot_logic.py) contains the program's calculation
  and validation rules.
- [`jackpot_gui.py`](./jackpot_gui.py) contains the window, controls, and
  user interaction.

The application draws a set of unique Keno numbers. The tutorial focuses on
the important ideas behind the code, not only on making the program run.

## Before you start

You need:

- Python 3.15
- A desktop environment that can display a window
- A terminal or code editor
- Basic knowledge of Python variables, functions, and exceptions

Tkinter is part of the standard Python library. Run the example from the
repository root:

```console
python jackpot_gui.py
```

If Tkinter is unavailable on Linux, install your operating system's Tkinter
package for the same Python installation, then try again.

## Step 1: Separate the logic from the interface

A GUI often becomes difficult to maintain when calculation, validation, and
window code are mixed together. A better structure is:

```text
jackpot_logic.py   -> rules and calculations
jackpot_gui.py     -> window and user interaction
```

In `jackpot_logic.py`, the board and default selection are constants:

```python
BOARD_NUMBERS = range(1, 71)
DEFAULT_PICK_COUNT = 11
```

The function `pick_random_num` performs the actual work:

```python
def pick_random_num(num: int) -> list[int]:
    if isinstance(num, bool) or not isinstance(num, int):
        raise TypeError("The number of picks must be an integer.")
    if not 0 <= num <= len(BOARD_NUMBERS):
        raise ValueError("The number of picks must be between 0 and 70.")

    return sorted(random.sample(BOARD_NUMBERS, num))
```

This function is independent of Tkinter, so it can be tested without creating a
window. It also makes the rules explicit:

- `num` must be an integer.
- `bool` is rejected even though it is a subclass of `int`.
- The number of picks must be between 0 and 70.
- Every selected number is unique because `random.sample` does not repeat
  values.
- The result is sorted before it is returned.

> **Beginner tip:** Put reusable rules in normal Python functions first. Add a
> GUI only after the logic is understandable.

## Step 2: Import Tkinter and the application logic

The GUI module begins with these imports:

```python
import tkinter as tk
from tkinter import messagebox, ttk

from jackpot_logic import BOARD_NUMBERS, DEFAULT_PICK_COUNT, pick_random_num
```

The imports have different purposes:

- `tkinter as tk` provides the basic Tkinter API.
- `messagebox` displays a dialog for an error.
- `ttk` provides themed widgets such as frames, labels, buttons, and spinboxes.
- `jackpot_logic` supplies the application's rules without duplicating them in
  the GUI.

Tkinter is the Python interface to Tk. `ttk` widgets generally provide a more
modern, native-looking appearance than older `tk` widgets.

## Step 3: Create the application class

The example uses a class to keep the window's state and behavior together:

```python
class KenoApp:
    def __init__(self, root: tk.Tk) -> None:
        self.root = root
```

`root` is the main Tk window. The class stores it in `self.root` so that later
methods can use it, for example when a dialog needs to be attached to the
application window.

The constructor also sets the title and minimum size:

```python
self.root.title("Keno - Jackpot GUI")
self.root.minsize(360, 220)
```

The constructor should create the interface and connect controls to behavior.
It should not start the event loop; that belongs in `main`.

## Step 4: Store values with Tkinter variables

Tkinter variables let widgets and Python code share values. The application
uses two:

```python
self.pick_count = tk.StringVar(value=str(DEFAULT_PICK_COUNT))
self.result = tk.StringVar(value="Tryck på knappen för att dra nummer.")
```

`StringVar` stores text. The input begins with the default number `11`, while
the result label begins with instructions. Tkinter updates a widget
automatically when its linked variable changes.

You can read the current input with:

```python
self.pick_count.get()
```

You can update the result with:

```python
self.result.set("Mina vinstnummer: 3 8 12")
```

Use a regular Python variable when you only need a local value. Use a Tkinter
variable when a widget must observe the value.

## Step 5: Build the layout with a frame

The main frame is a container for the controls:

```python
main_frame = ttk.Frame(root, padding=20)
main_frame.grid(row=0, column=0, sticky="nsew")
```

The `grid` geometry manager places widgets in rows and columns. The
`sticky="nsew"` value makes the frame expand in every direction.

The application also allows the window and frame to grow:

```python
root.columnconfigure(0, weight=1)
root.rowconfigure(0, weight=1)
main_frame.columnconfigure(1, weight=1)
```

Here, `weight=1` gives extra space to the relevant row or column. This keeps
the interface usable when the user resizes the window.

## Step 6: Add labels, input, and a button

The heading is a themed label:

```python
heading = ttk.Label(
    main_frame,
    text="Keno - slumpa vinstnummer",
    font=("TkDefaultFont", 14, "bold"),
)
heading.grid(row=0, column=0, columnspan=2, sticky="w", pady=(0, 14))
```

The spinbox lets the user choose a number from 1 through 70:

```python
count_input = ttk.Spinbox(
    main_frame,
    from_=1,
    to=len(BOARD_NUMBERS),
    textvariable=self.pick_count,
    width=6,
)
count_input.grid(row=1, column=1, sticky="w", pady=4)
```

The button is connected to a method:

```python
draw_button = ttk.Button(
    main_frame,
    text="Dra nummer",
    command=self.draw_numbers,
)
```

Notice that `command` receives `self.draw_numbers` without parentheses. The
parentheses would call the method immediately while the interface is being
built. Without parentheses, Tkinter calls it later when the button is pressed.

## Step 7: Handle an event

An event is an action such as a button press. The `draw_numbers` method handles
the button's event:

```python
def draw_numbers(self) -> None:
    try:
        count = int(self.pick_count.get())
        numbers = pick_random_num(count)
    except (TypeError, ValueError) as error:
        messagebox.showerror(
            "Ogiltigt antal",
            str(error),
            parent=self.root,
        )
        return

    self.result.set(f"Mina vinstnummer: {' '.join(map(str, numbers))}")
```

The method performs four tasks:

1. Converts the text from the spinbox to an integer.
2. Calls the logic function to create the draw.
3. Displays a clear error dialog if the input is invalid.
4. Updates the result variable when the draw succeeds.

The `try` block keeps expected input errors from crashing the application.
The GUI handles the error, while `jackpot_logic.py` remains responsible for
the validation rule.

## Step 8: Display the result

The result label is linked to `self.result`:

```python
result_label = ttk.Label(
    main_frame,
    textvariable=self.result,
    wraplength=320,
    justify="left",
)
result_label.grid(row=3, column=0, columnspan=2, sticky="w")
```

`wraplength=320` allows long result text to wrap. `justify="left"` controls the
alignment of wrapped lines. When `draw_numbers` calls `self.result.set(...)`,
the label updates automatically.

## Step 9: Start the Tkinter event loop

The application entry point creates the root window and starts Tkinter:

```python
def main() -> None:
    root = tk.Tk()
    KenoApp(root)
    root.mainloop()


if __name__ == "__main__":
    main()
```

The `mainloop()` call waits for user actions and dispatches events to callbacks
such as `draw_numbers`. The application remains active until the window is
closed.

The `if __name__ == "__main__"` guard means `main()` runs when the file is
executed directly, but not merely when another module imports it. This makes
the file easier to reuse and test.

## Step 10: Run and test the application

Run:

```console
python jackpot_gui.py
```

Try these cases:

| Input | Expected result |
| --- | --- |
| `11` | Eleven unique, sorted numbers |
| `1` | One number |
| `70` | All numbers from 1 through 70 |
| `0` | An empty draw in the current logic |
| `71` | An error message |
| `abc` | An error message |

The GUI advertises a range of 1 through 70, while `pick_random_num` currently
allows 0 as a valid value. This difference is a useful reminder to keep the
interface and the logic consistent. In a finished application, choose one rule
and apply it in both places.

The logic can also be tested without opening a window:

```python
from jackpot_logic import pick_random_num

numbers = pick_random_num(11)
print(numbers)
print(len(numbers), len(set(numbers)))
```

The second line should print `11 11`, proving that all eleven values are
unique.

## A simple development checklist

When creating your own Tkinter application:

1. Define the program's rules as normal Python functions.
2. Add tests for valid and invalid inputs.
3. Create one root window.
4. Use a class to organize the window's state and callbacks.
5. Add widgets with `grid`, `pack`, or `place`; prefer one geometry manager per
   container.
6. Connect buttons to methods without adding parentheses to the callback.
7. Use `StringVar`, `IntVar`, or `BooleanVar` when widgets share state.
8. Catch expected errors and show a useful message.
9. Start the event loop once with `mainloop()`.
10. Test both the logic and the user interface.

## Common beginner mistakes

- **Calling the callback too early:** Use `command=self.draw_numbers`, not
  `command=self.draw_numbers()`.
- **Starting two event loops:** Call `mainloop()` once in `main`.
- **Mixing geometry managers in the same container:** Do not combine `grid`
  and `pack` for widgets that share a parent.
- **Using a Tkinter variable as a normal Python value:** Call `.get()` and
  `.set()` when reading or changing it.
- **Ignoring invalid input:** Convert and validate input inside a `try` block,
  then show an error to the user.
- **Putting all code in the GUI:** Keep reusable rules in a separate module so
  they can be tested independently.

## Next steps

After understanding this example, try one small change at a time:

- Add a "Clear" button that resets the result.
- Disable the draw button while an operation is running.
- Add automated tests for `pick_random_num`.
- Add keyboard shortcuts.
- Replace the result label with a list or a table.

Keep the logic separate from the interface as the application grows. This
pattern makes changes easier to understand, test, and maintain.
