"""Simulate unfortunate events in a person's life.

Copyright © Stefan Blecko 2026
"""

from random import choice
from time import monotonic, sleep


class ShitLife:
    """Simulate life situations and detect accumulated hardship.

    Copyright © Stefan Blecko 2026
    """

    def __init__(self) -> None:
        """Initialize the pool with 90 neutral items and 10 hardships.

        Copyright © Stefan Blecko 2026
        """
        hardships = (
            "losing a job",
            "being diagnosed with a serious illness",
            "losing a loved one",
            "experiencing a natural disaster",
            "being betrayed by a friend",
            "becoming homeless",
            "suffering a serious accident",
            "losing one's home to fire",
            "being a victim of violent crime",
            "enduring severe financial ruin",
        )
        self.life_situation: list[int | str] = [0] * 90
        self.life_situation.extend(hardships)

    def run(self, duration_seconds: float = 60.0, interval_seconds: float = 10.0) -> str:
        """Pick a situation every 10 seconds for one minute.

        Copyright © Stefan Blecko 2026

        Returns:
            "You have a shit life!" with the unique hardships found, or
            "So far so good..." if fewer than three unique hardships are found.
        """
        picked_strings: set[str] = set()
        start = monotonic()

        while True:
            elapsed = monotonic() - start
            if elapsed >= duration_seconds:
                break

            item = choice(self.life_situation)
            if isinstance(item, str):
                picked_strings.add(item)

            elapsed = monotonic() - start
            remaining = duration_seconds - elapsed
            if remaining <= 0:
                break
            sleep(min(interval_seconds, remaining))

        if len(picked_strings) >= 3:
            events = ", ".join(sorted(picked_strings))
            return f"You have a shit life! {events}"
        return "So far so good..."


if __name__ == "__main__":
    print(ShitLife().run())
